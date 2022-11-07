{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

with first_date_for_organization_profiles_input as ( -- noqa: PRS
    select
        bt.organization_id,
        min(bp.created_at) as first_profile_date
    from
        {{ ref('base_team') }} bt
        join {{ active_snapshot('team_profile_snapshot') }} ptp
            on ptp.team_id = bt.team_id
        join {{ ref('base_profile') }} bp
            on bp.profile_id = ptp.profile_id
    where
        bp.created_at is not null
    group by 1
),

first_date_for_organization_contracts_input as (
    select
        bt.organization_id,
        min(pc.created_at) as first_contract_date
    from
        {{ ref('base_team') }} bt
        join {{ active_snapshot('contract_snapshot') }} pc
            on pc.team_id = bt.team_id
    where
        pc.created_at is not null
    group by 1
),

first_date_for_organization_invoices_input as (
    select
        bt.organization_id,
        min(bi.created_at) as first_invoice_date
    from
        {{ ref('base_team') }} bt
        join {{ ref('base_invoices') }} bi
            on bi.team_id = bt.team_id
    where
        bi.created_at is not null
    group by 1
),

first_date_for_organization as (
    select
        bt.organization_id,
        min(
        least(
            coalesce(bt.created_at, '2999-12-31'),
            coalesce(pi.first_profile_date, '2999-12-31'),
            coalesce(ci.first_contract_date, '2999-12-31'),
            coalesce(ii.first_invoice_date, '2999-12-31')
            )) as first_org_date
    from
        {{ ref('base_team') }} bt
        left join first_date_for_organization_profiles_input pi
            on pi.organization_id = bt.organization_id
        left join first_date_for_organization_contracts_input ci
            on ci.organization_id = bt.organization_id
        left join first_date_for_organization_invoices_input ii
            on ii.organization_id = bt.organization_id
    group by 1
    order by 1 desc
),

legal_entities_active_contracts as (
    select
        t.debuglegalentityid as legal_entity_id, -- revisit: this is pointing directly at source rather than adding this to base_team
        count(distinct cs.contract_id) as active_contracts
    from {{ active_snapshot('contract_snapshot') }} as cs
        join {{ source('deel_public', 'teams') }} as t
            on cs.team_id = t.id
    where
        cs.team_id is not null
        and greatest(cs.client_signed_at, cs.contractor_signed_at) <= current_date
        and t.debuglegalentityid is not null
        and (cs.client_signed_at is not null and cs.contractor_signed_at is not null) -- contract started
        and cs.contract_id > 0
        and (
            (cs.status in
             ('in_progress', 'processing_payment', 'waiting_for_client_payment') -- finished or still 'in_progress'
                and cs.completed_at is null)
            or (cs.status in ('completed', 'cancelled', 'user_cancelled')
            and cs.completed_at >= current_date)
        )
    group by 1
    order by 2 desc
),

organization_country_from_legal_entity_temp1 as (
    select
        le.organization_id,
        le.country_code,
        le.province,
        le.city,
        count(*) as cnt,
        ifnull(sum(leac.active_contracts),0) as active_contracts
    from {{ ref('dim_legal_entity') }} as le
        left join legal_entities_active_contracts leac
            on le.legal_entity_id = leac.legal_entity_id
    where le.country_code is not null
    group by 1, 2, 3, 4
),

organization_country_from_legal_entity_temp2 as (
    select *
    from
        organization_country_from_legal_entity_temp1
    qualify rank() over (partition by organization_id order by active_contracts desc, country_code asc) = 1
),

organization_country_from_legal_entity as (
     select
        organization_id,
        country_code,
        province,
        city
    from
        organization_country_from_legal_entity_temp2
    qualify row_number() over (partition by organization_id order by cnt desc, country_code asc) = 1
),

--fake: revenue generated only in one month, lower than $10, from domains listed by Shuo
fake_org_definition as (
    select
        re.organization_id,
        count(distinct to_char(re.revenue_date, 'YYYY-MM')) as unique_revenue_months,
        sum(re.revenue_in_usd) as revenue_in_usd
    from {{ ref('fact_revenues_base') }} re
        left join {{ ref('dim_profile') }} cn
            on cn.profile_id = re.profile_id
            and cn.domain in ('gmail', 'hotmail', 'me', 'yahoo', 'qq', 'outlook', 'live')
    where
        cn.profile_id is not null
    group by 1
    having
        sum(re.revenue_in_usd) < 10
        and count(distinct to_char(re.revenue_date, 'YYYY-MM')) = 1
),

first_and_last_paid_invoice_per_org as (
    select
        dt.organization_id,
        min(iff(ins.is_paid = true and ins.type in ('EOR_DEPOSIT', 'SHIELD_DEPOSIT', 'GP_DEPOSIT_STATEMENT'), ins.paid_at, null))::date as first_deposit_date,
        min(iff(ins.is_paid = true and ins.type = 'PAYMENT', ins.paid_at, null))::date as first_payment_date,
        max(iff(ins.is_paid = true and ins.type = 'PAYMENT', ins.paid_at, null))::date as last_payment_date,
        min(ins.first_due_date) as first_due_date
    from {{ ref('base_invoices') }} ins
        join {{ ref('dim_team') }} dt
            on dt.team_id = ins.team_id
    group by 1
),

churn_input as (
    select
        fr.organization_id,
        max(fr.sales_revenue_date) as last_saas_revenue_date
    from
        {{ ref('fact_revenues_base') }} fr
        join {{ ref('dim_revenue_stream') }} rs
            on rs.revenue_stream_id = fr.revenue_stream_id
    where
        rs.is_saas = true
        and fr.revenue_in_usd > 0
    group by 1
),

contracts_input as (
    select
        fc.organization_id,
        count_if(fc.contract_type = 'eor' and fc.status in ('in_progress', 'processing_payment')) as eor_contracts_count,
        count_if(fc.contract_type = 'eor' and fec.was_healthcare_ever_offered = true) as eor_contracts_healthcare_offered_count,
        count_if(fc.contract_type not in ('eor', 'employee') and fc.status in ('in_progress', 'processing_payment')) as noneor_contracts_count,
        count_if(fc.contract_type = 'eor') as total_eor_contracts_ever,
        count(*) as total_contracts_ever
    from
        {{ ref('fact_contracts') }} fc
    left join {{ ref('fact_eor_contracts') }} as fec
        on fc.contract_id = fec.contract_id
    group by 1
),

expected_contracts_from_opptys as (
    select
        account_id,
        sum(expected_contractors) as sum_expected_contractors,
        sum(expected_shield) as sum_expected_shield,
        sum(expected_ftes) as sum_expected_ftes
    from {{ ref('active_salesforce_opportunities') }}
    where
        expected_contractors > 0
        or expected_shield > 0
        or expected_ftes > 0
    group by 1
    order by 1
),

latest_new_business_opps as (
    -- returns latest opportunity created per account on salesforce
    -- use this latest opp to count the target active contracts in CTE - pts_opps_fields
    select *
    from
        {{ ref('active_salesforce_opportunities') }}
    where type = 'New Business'
    qualify row_number() over (partition by account_id order by created_date desc) = 1 -- only taking the latest record per account
),

pts_opps_fields as (
    -- pts - performance to schedule - metric around product adoption
    -- this sums the target contracts from the salesforce opportunity (latest records, new business type)
    select
        account_id,
        sum(
            coalesce(eors_first_pay_cycle, 0) +
            coalesce(ics_first_pay_cycle, 0) +
            coalesce(shield_first_pay_cycle, 0)
        )as target_active_contracts
    from latest_new_business_opps
    where
        type = 'New Business'
    group by 1
),

sales_crediting_window_input as ( -- DTSD-282
    select
        fc.organization_id,
        to_date(min(
            case
                when fc.contract_type = 'eor' and fec.first_deposit_paid_at is not null and fc.first_payment_at is not null then
                    least(fec.first_deposit_paid_at,fc.first_payment_at)
                when fc.contract_type = 'eor' and (fec.first_deposit_paid_at is not null or fc.first_payment_at is not null) then coalesce(fec.first_deposit_paid_at, fec.sow_effective_date)
                when fc.contract_type = 'eor' and fec.first_deposit_paid_at is null and fc.first_payment_at is null and fc.contractor_signed_at is not null and fc.client_signed_at is not null then fec.sow_effective_date
                when fc.contract_type != 'eor' then fc.first_payment_at
              end)) as crediting_window_start_dt
    from
        {{ ref('fact_contracts') }} fc
        left outer join {{ ref('fact_eor_contracts') }} as fec
        on fc.contract_id = fec.contract_id
    where
        fc.organization_id is not null
        and fc.contract_type not in ('commission', 'employee', 'unknown', 'global_payroll')
    group by 1
),

active_contract_stats as (
    select
        ca.organization_id,
        sum(ca.count_total_contracts_active) as count_total_contracts_active,
        sum(ca.count_eor_contracts_active) as count_eor_contracts_active,
        sum(ca.count_milestone_contracts_active) as count_milestone_contracts_active,
        sum(ca.count_fixed_contracts_active) as count_fixed_contracts_active,
        sum(ca.count_payg_contracts_active) as count_payg_contracts_active,
        sum(ca.count_active_shielded_contracts) as count_shielded_contracts_active
    from {{ ref('fact_client_activity') }} ca
    where
        to_char(ca.day, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM')
        and ca.is_month_last_day_or_now = 1
    group by 1
),

active_gp_contract_stats as (
    select
        gp.organization_id,
        count(distinct gp.contract_id) as count_gp_contracts_active
    from {{ ref('fact_gp_activity') }} gp
    where
        to_char(gp.date, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM')
        and gp.is_month_last_day_or_now = 1
    group by 1
),

mrr as (
    select
        organization_id,
        round(sum(mrr)) as sum_mrr,
        sum(iff(pricing_group = 'eor', mrr, 0)) as sum_eor_mrr,
        sum(iff(pricing_group = 'milestone', mrr, 0)) as sum_milestone_mrr,
        sum(iff(pricing_group = 'fixed', mrr, 0)) as sum_fixed_mrr,
        sum(iff(pricing_group = 'payg', mrr, 0)) as sum_payg_mrr,
        sum(iff(pricing_group = 'shield', mrr, 0)) as sum_shield_mrr,
        sum(iff(pricing_group = 'gp', mrr, 0)) as sum_gp_mrr
    from {{ ref('fact_mrr') }}
    where month = date_trunc(month, current_date)
    group by 1
)


select distinct
    bo.organization_id,
    coalesce(fdfo.first_org_date, bo.created_at) as created_date,
    iff(falpipo.first_deposit_date is null or falpipo.first_payment_date is null, coalesce(falpipo.first_deposit_date, falpipo.first_payment_date), least(falpipo.first_deposit_date, falpipo.first_payment_date)) as first_payment_date_including_deposits,
    falpipo.first_due_date,
    falpipo.first_deposit_date,
    falpipo.first_payment_date,
    falpipo.last_payment_date,
    datediff('months', first_payment_date_including_deposits, current_date()) as org_age_in_months,
    iff(fod.organization_id is not null, true, false) as is_fake_org,
    ssa.account_id,
    ssa.account_type,
    bo.name,
    bo.legal_company_name,
    bo.legal_company_name_clean,
    bo.domain,
    ssa.website,
    bo.type,
    bo.has_early_invoice_processing,
    ssa.account_name,
    ssa.billing_country_code,
    coalesce(ocfle.country_code, 'Unknown') as legal_entity_country_code,
    coalesce(ocfle.province, 'Unknown') as legal_entity_province,
    coalesce(ocfle.city, 'Unknown') as legal_entity_city,
    ssa.source,
    coalesce(ssa.company_size_segment, 'No SF Data') as company_size_segment,
    ssa.company_segment,
    ssa.industry as industry,
    ssa.owner_id,
    ssu_ao.user_name as account_owner,
    ssu_ao.user_email as account_owner_email,
    ssu_all.user_name as alliance_manager,
    ssa_all.account_name as alliance_account_name,
    ssa.csm_id,
    ssa.sf_onboarding_manager_id, -- OBM field CS
    ssa.sf_onboarding_status,
    ssa.sf_stage,
    ssu_obm.user_name as sf_onboarding_manager_name,
    ssa.target_first_payment_date as pts_target_first_payment_date,
    case when ssa.target_first_payment_date is not null then pof.target_active_contracts end as pts_target_active_contracts,
    ssu_csm.user_name as csm,
    ssu_csm.user_email as csm_email,
    ssa.cs_customer_tier,
    ssa.main_poc_territory,
    chi.last_saas_revenue_date,
    case
        when chi.last_saas_revenue_date is null then null
        when date_trunc('month', chi.last_saas_revenue_date) < date_trunc('month', current_timestamp() - interval '2 months') then true
        else false
    end as is_churn,
    ci.eor_contracts_count,
    ci.noneor_contracts_count,
    ci.total_contracts_ever,
    ci.total_eor_contracts_ever,
    iff(ci.eor_contracts_healthcare_offered_count > 0, true, false) as was_eor_healthcare_ever_offered,
    ecfo.sum_expected_contractors,
    ecfo.sum_expected_shield,
    ecfo.sum_expected_ftes,
    scw.crediting_window_start_dt,

    -- Active contracts info
    acs.count_total_contracts_active,
    acs.count_eor_contracts_active,
    acs.count_milestone_contracts_active,
    acs.count_fixed_contracts_active,
    acs.count_payg_contracts_active,
    acs.count_shielded_contracts_active,
    gpc.count_gp_contracts_active,

    -- Current MRR
    mrr.sum_mrr,
    mrr.sum_eor_mrr,
    mrr.sum_milestone_mrr,
    mrr.sum_fixed_mrr,
    mrr.sum_payg_mrr,
    mrr.sum_shield_mrr,
    -- mrr.gp_mrr -- TODO to be added later once invoices for GP are there, or after revising MRR

    -- TODO: Remove window functions
    coalesce(first_value(fil.channel_first_touch) over(partition by bo.organization_id order by fil.created_date desc),
        first_value(fol.channel_first_touch) over(partition by bo.organization_id order by fol.created_date desc)) as marketing_channel_first,
    coalesce(first_value(fil.channel_last_touch) over(partition by bo.organization_id order by fil.created_date desc),
        first_value(fol.channel_last_touch) over(partition by bo.organization_id order by fol.created_date desc)) as marketing_channel_last,
    coalesce(first_value(fil.campaign_first_touch) over(partition by bo.organization_id order by fil.created_date desc),
        first_value(fol.campaign_first_touch) over(partition by bo.organization_id order by fol.created_date desc)) as marketing_campaign_first,
    coalesce(first_value(fil.campaign_last_touch) over(partition by bo.organization_id order by fil.created_date desc),
        first_value(fol.campaign_last_touch) over(partition by bo.organization_id order by fol.created_date desc)) as marketing_campaign_last,
    coalesce(first_value(fil.ad_first_touch) over(partition by bo.organization_id order by fil.created_date desc),
        first_value(fol.ad_first_touch) over(partition by bo.organization_id order by fol.created_date desc)) as marketing_ad_first,
    coalesce(first_value(fil.ad_last_touch) over(partition by bo.organization_id order by fil.created_date desc),
        first_value(fol.ad_last_touch) over(partition by bo.organization_id order by fol.created_date desc)) as marketing_ad_last,
    first_value(sso.shared_partner_ref_code) ignore nulls over(partition by bo.organization_id order by sso.opportunity_created_date asc) as partner_ref_code
from {{ ref('base_organization') }} bo
    left join {{ active_snapshot('salesforce_accounts_snapshot') }} psa
        on psa.organization_id = bo.organization_id
    left join {{ ref('active_salesforce_accounts') }} ssa
        on ssa.account_id = psa.sf_account_id
    left join {{ ref('active_salesforce_users') }} ssu_all
        on ssu_all.user_id = ssa.alliance_manager_id
    left join {{ ref('active_salesforce_accounts') }} ssa_all
        on ssa.alliance_source_account_id = ssa_all.account_id
    left join {{ ref('active_salesforce_users') }} ssu_ao
        on ssu_ao.user_id = ssa.owner_id
    left join {{ ref('active_salesforce_users') }} ssu_csm
        on ssu_csm.user_id = ssa.csm_id
    left join {{ ref('active_salesforce_users') }} ssu_obm
        on ssu_obm.user_id = ssa.sf_onboarding_manager_id
    left join {{ ref('salesforce_model') }} sso
        on sso.account_id = ssa.account_id
    left join {{ ref('fact_inbound_leads') }} fil
        on fil.opportunity_id = sso.opportunity_id
    left join {{ ref('fact_outbound_leads') }} fol
        on fol.opportunity_id = sso.opportunity_id
    left join first_date_for_organization fdfo
        on fdfo.organization_id = bo.organization_id
        and fdfo.first_org_date is not null
    left join organization_country_from_legal_entity ocfle
        on bo.organization_id = ocfle.organization_id
    left join fake_org_definition fod
        on fod.organization_id = bo.organization_id
    left join first_and_last_paid_invoice_per_org falpipo
        on falpipo.organization_id = bo.organization_id
    left join churn_input chi
        on chi.organization_id = bo.organization_id
    left join contracts_input ci
        on bo.organization_id = ci.organization_id
    left join expected_contracts_from_opptys ecfo
        on ecfo.account_id = ssa.account_id
    left join pts_opps_fields pof
        on pof.account_id = ssa.account_id
    left join sales_crediting_window_input scw
        on scw.organization_id = bo.organization_id
    left join active_contract_stats acs
        on acs.organization_id = bo.organization_id
    left join active_gp_contract_stats gpc
        on gpc.organization_id = bo.organization_id
    left join mrr
        on mrr.organization_id = bo.organization_id