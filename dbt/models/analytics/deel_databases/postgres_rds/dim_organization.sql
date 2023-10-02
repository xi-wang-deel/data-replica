-- dim_organization.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['postgres_rds_dimensions', 'hourly', 'transform']
) }}

with first_date_for_organization_profiles_input as ( -- noqa: PRS
    select
        bt.organization_id,
        min(bp.created_at) as first_profile_date
    from
        {{ ref('base_team') }} bt
        join {{ ref('stg_deel_public__team_profiles') }} ptp
            on ptp.team_id = bt.team_id
        join {{ ref('stg_deel_public__profile') }} bp
            on bp.profile_id = ptp.profile_id
    where
        bp.created_at is not null
    group by 1
),

first_date_for_organization_contracts_input as (
    select
        organization_id,
        min(created_at) as first_contract_date
    from
    {{ ref('fact_contracts') }}
    where
        created_at is not null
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
        t.legal_entity_id, -- revisit: this is pointing directly at source rather than adding this to base_team
        count(distinct cs.contract_id) as active_contracts
    from {{ ref('stg_deel_public__contract') }} as cs
        join {{ ref('stg_deel_public__teams') }} as t
            on cs.team_id = t.team_id
    where
        cs.team_id is not null
        and greatest(cs.client_signed_at, cs.contractor_signed_at) <= current_date
        and t.legal_entity_id is not null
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

-- saas revenue in usd generated in past 6 months requested by Shuo
organization_saas_revenue_latest_6months as (
    select
        frb.organization_id,
        sum(frb.revenue_in_usd) as saas_revenue_latest_6months
    from
        {{ ref('fact_revenues_base') }} frb
        left join {{ ref('dim_revenue_stream') }} drs
            on frb.revenue_stream_id = drs.revenue_stream_id
    where
        drs.is_saas = true
        and frb.revenue_date >= date_trunc(month, current_date) - interval '6 Month'
        and frb.revenue_date < date_trunc(month, current_date)
    group by 1
),

churn_input as (
    select
        fr.organization_id,
        max(fr.revenue_date) as last_saas_revenue_date
    from
        {{ ref('fact_revenues_base') }} fr
        join {{ ref('dim_revenue_stream') }} rs
            on rs.revenue_stream_id = fr.revenue_stream_id
    where
        rs.is_saas = true
        and fr.contract_id is not null
    group by 1
),

contracts_input as (
    select
        fc.organization_id,
        count_if(fc.contract_type = 'eor' and fc.status in ('in_progress', 'processing_payment')) as eor_contracts_count,
        count_if(fc.contract_type = 'eor' and fec.was_healthcare_ever_offered = true) as eor_contracts_healthcare_offered_count,
        count_if(fc.contract_type not in ('eor', 'employee') and fc.status in ('in_progress', 'processing_payment')) as noneor_contracts_count,
        count_if(fc.contract_type = 'eor') as total_eor_contracts_ever,
        count_if(fc.has_work_visa = true) as total_contracts_ever_w_work_visa,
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
        aca.organization_id,
        count(distinct aca.contract_id) as count_total_contracts_active,
        count(distinct case when aca.contract_type_main = 'eor' then aca.contract_oid end) as count_eor_contracts_active,
        count(distinct case when aca.contract_type_group = 'milestone' then aca.contract_oid end) as count_milestone_contracts_active,
        count(distinct case when aca.contract_type_group = 'fixed' then aca.contract_oid end) as count_fixed_contracts_active,
        count(distinct case when aca.contract_type_group = 'payg' then aca.contract_oid end) as count_payg_contracts_active,
        count(distinct case when aca.contract_type_main = 'ic' and aca.is_shielded then aca.contract_oid end) as count_shielded_contracts_active,
        count(distinct case when fc.has_work_visa = true then aca.contract_oid end) as count_total_contracts_active_w_work_visa
    from {{ ref('all_contracts_activity') }} aca
        inner join {{ ref('fact_contracts') }} fc
            on aca.contract_oid = fc.contract_oid
    where
        to_char(aca.date, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM')
        and aca.is_month_last_day_or_now = 1
    group by 1
),

active_gp_contract_stats as (
    select
        organization_id,
        count(distinct contract_id) as count_gp_contracts_active
    from {{ ref('all_contracts_activity') }}
    where
        to_char(date, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM')
        and is_month_last_day_or_now = 1
        and contract_type_main = 'gp'
    group by 1
),

previous_month_mrr as ( -- pull in previous month for comparison revenue values
    select *
    from {{ ref('organization_revenues_monthly') }}
    where month_date = date_trunc(month, current_date) - interval '1 Month'
),

vitally_accounts as (
    select
        a.organization_id,
        a.is_organization_churned_vitally,
        a.poc_profile_id,
        p.first_name as poc_first_name,
        p.last_name as poc_last_name,
        p.email as poc_email,
        p.phone_number as poc_phone_number
    from
        {{ ref('stg_vitally_deel__accounts') }} a
        left join {{ ref('stg_deel_public__profile') }} p
            on p.profile_id = a.poc_profile_id
),

tier_four_release_tag as (
    select distinct a.organization_id
    from
        {{ ref('stg_deel_public__entity_tags') }} a
        join {{ ref('stg_deel_public__tags') }} t
            on a.tag_id = t.id
    where
        t.name = 'Deel HR onboarding - 10% release'
),

connected_integrations as (
    select
        organization_id,
        min(activated_at)::date as min_integration_date,
        count(distinct integration_id) as integrations_count,
        count(distinct iff(activated_at is not null, integration_id, null)) as integrations_activated_count,
        integrations_count > 0 as has_integration,
        integrations_activated_count > 0 as has_active_integration
    from {{ ref('fact_integrations') }}
    group by 1
),

org_ic_discount_end_dates as ( -- latest IC discount end date per org
    select
        organization_id,
        max(trial_end_at)::date as max_discount_ic_end_at
    from {{ ref('fact_saas_fees') }}
    where type = 'per_contract'
    group by 1
),

api_usage as (
    select distinct organization_id
    from {{ ref('int_datadog_external_api_logs') }}
),

roots_engage_status as (
    select      
        engage_company.deel_organization_id as organization_id,
        engage_company_billing.status as engage_billing_status
    from 
        {{ ref('stg_roots_engage__company') }} as engage_company
        left join {{ ref('stg_roots_engage__company_billing_info') }} as engage_company_billing 
            on engage_company.company_id = engage_company_billing.company_id
    -- the qualify clause with the row_number() window function ensures that for each `deel_organization_id`, 
    -- only the most recent record (based on the `users_last_updated_at` column) is included in the result set
    -- this helps in filtering out any duplicate entries for the same organization (currently for 8326, 30918)
    qualify row_number() over (partition by engage_company.deel_organization_id order by engage_company.users_last_updated_at desc) = 1
),

last_churn_month as (
    select
        organization_id,
        max(analysed_month) as max_churn_month
    from {{ ref('int_churn_and_retention') }}
    where
        analysed_month < date_trunc(month, current_date())
        and organization_activity_type = 'churn'
    group by 1
),

org_churn_prediction as (
    select
        organization_id,
        churn_predicted_probability,
        churn_predicted_at
    from {{ ref('stg_machine_learning_deel__org_churn_prediction') }}
    where analysed_month = date_trunc(month, current_date()) - interval '1 month'
),

ticket_sentiment_indicator as (
    select
        organization_id,
        avg(ticket_sentiment) as average_ticket_sentiment
    from {{ ref('int_zd_sentiment') }}
    where created_at >= current_date() - interval '3 months'
    group by 1
)

select distinct
    bo.organization_id,
    coalesce(fdfo.first_org_date, bo.created_at) as created_date,
    bo.first_payment_date_including_deposits,
    bo.first_due_date,
    bo.first_deposit_date,
    bo.first_payment_date,
    bo.last_payment_date,
    bo.deel_hr_enabled,
    bo.deel_hr_access_status_changed_at,
    datediff('months', bo.first_payment_date_including_deposits, current_date()) as org_age_in_months,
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
    bo.is_ea_redlining_allowed,
    bo.ea_redlining_enabled_date,
    bo.is_ea_review_allowed,
    bo.ea_review_default_value,
    bo.organization_admin_emails,
    bo.team_manager_emails,
    bo.msa_client_first_signature_timestamp,
    bo.is_offboarding_fee_waived,
    bo.is_auto_billing_enabled,
    ssa.account_name,
    ssa.billing_country_code,
    coalesce(ocfle.country_code, 'Unknown') as legal_entity_country_code,
    coalesce(ocfle.province, 'Unknown') as legal_entity_province,
    coalesce(ocfle.city, 'Unknown') as legal_entity_city,
    ssa.source,
    coalesce(ssa.company_size_segment, 'No SF Data') as company_size_segment,
    ssa.company_segment,
    ssa.account_csm_segment, -- this is a segmenting specific to cs team
    ssa.industry as industry,
    ssa.owner_id,
    ssu_ao.user_name as account_owner,
    ssu_ao.user_email as account_owner_email,
    ssu_all.user_name as alliance_manager,
    ssa_all.account_name as alliance_account_name,
    ssa.main_poc_id as sf_main_poc_id,
    ssa.csm_id,
    ssa.sf_onboarding_manager_id, -- OBM field CS
    ssa.sf_onboarding_status,
    ssa.sf_stage,
    ssu_obm.user_name as sf_onboarding_manager_name,
    ssa.target_first_payment_date as pts_target_first_payment_date,
    ssu_csm.user_name as csm,
    ssu_csm.user_email as csm_email,
    psa.credit_control_email,
    ssa.cs_customer_tier,
    ssa.main_poc_territory,
    va.poc_profile_id,
    va.poc_first_name,
    va.poc_last_name,
    va.poc_email,
    va.poc_phone_number,
    bo.financial_poc_full_name,
    bo.financial_poc_email,
    oide.max_discount_ic_end_at,
    lcm.max_churn_month,
    chi.last_saas_revenue_date,
    case
        when chi.last_saas_revenue_date is null then null
        when date_trunc('month', chi.last_saas_revenue_date) < date_trunc('month', current_timestamp() - interval '2 months') then true
        else false
    end as is_churn,
    va.is_organization_churned_vitally,
    ci.eor_contracts_count,
    ci.noneor_contracts_count,
    ci.total_contracts_ever,
    ci.total_eor_contracts_ever,
    ci.total_contracts_ever_w_work_visa,
    iff(ci.eor_contracts_healthcare_offered_count > 0, true, false) as was_eor_healthcare_ever_offered,
    ecfo.sum_expected_contractors,
    ecfo.sum_expected_shield,
    ecfo.sum_expected_ftes,
    scw.crediting_window_start_dt,
    iff(tfrt.organization_id is not null, true, false) as is_tfour_release,
    res.engage_billing_status,
    tsi.average_ticket_sentiment,
    ocp.churn_predicted_probability,
    ocp.churn_predicted_at,

    -- Integrations info
    cint.has_integration,
    cint.has_active_integration,
    cint.min_integration_date,

    -- Api info
    au.organization_id is not null as is_using_api,

    -- Net Payment terms
    bo.organization_payment_terms_id,
    bo.netx_description,
    bo.netx_type,
    bo.netx_status,
    bo.netx_days_until_payment_due,

    -- Active contracts info
    acs.count_total_contracts_active,
    acs.count_eor_contracts_active,
    acs.count_milestone_contracts_active,
    acs.count_fixed_contracts_active,
    acs.count_payg_contracts_active,
    acs.count_shielded_contracts_active,
    gpc.count_gp_contracts_active,
    acs.count_total_contracts_active_w_work_visa,

    -- Current MRR
    mrr.mrr_in_usd as sum_mrr,
    mrr.eor_mrr_in_usd as sum_eor_mrr,
    mrr.milestone_mrr_in_usd as sum_milestone_mrr,
    mrr.fixed_mrr_in_usd as sum_fixed_mrr,
    mrr.payg_mrr_in_usd as sum_payg_mrr,
    mrr.shield_mrr_in_usd as sum_shield_mrr,
    mrr.other_mrr_in_usd as sum_other_mrr,
    osr.saas_revenue_latest_6months as saas_revenue_latest_6months,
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
    left join {{ ref('stg_deel_public__salesforce_accounts') }} psa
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
    left join organization_saas_revenue_latest_6months osr
        on osr.organization_id = bo.organization_id
    left join churn_input chi
        on chi.organization_id = bo.organization_id
    left join contracts_input ci
        on bo.organization_id = ci.organization_id
    left join expected_contracts_from_opptys ecfo
        on ecfo.account_id = ssa.account_id
    left join sales_crediting_window_input scw
        on scw.organization_id = bo.organization_id
    left join active_contract_stats acs
        on acs.organization_id = bo.organization_id
    left join active_gp_contract_stats gpc
        on gpc.organization_id = bo.organization_id
    left join previous_month_mrr mrr
        on mrr.organization_id = bo.organization_id
    left join vitally_accounts as va
        on va.organization_id = bo.organization_id
    left join tier_four_release_tag tfrt
        on tfrt.organization_id = bo.organization_id
    left join connected_integrations cint
        on cint.organization_id = bo.organization_id
    left join api_usage au
        on au.organization_id = bo.organization_id
    left join roots_engage_status res
        on res.organization_id = bo.organization_id
    left join org_ic_discount_end_dates as oide
        on oide.organization_id = bo.organization_id
    left join last_churn_month as lcm
        on lcm.organization_id = bo.organization_id
    left join org_churn_prediction as ocp
        on ocp.organization_id = bo.organization_id
    left join ticket_sentiment_indicator as tsi
        on tsi.organization_id = bo.organization_id
