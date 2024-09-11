-- fact_churn_and_retention.sql

{{
  config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['hourly']
  )
}}

with churn_and_retention as (
    select *
    from {{ ref('int_churn_and_retention') }}
),

contracts as (
    select *
    from {{ ref('stg_deel_public__contract') }}
),

vitally_churn_reasons as (
    select *
    from {{ ref('int_churn_reasons') }}
),

contract_terminations as (
    select
        *,
        case
            when termination_type = 'contractor' then 'ic resignation'
            when termination_type = 'client' then 'ic termination'
            when termination_type = 'both' then 'ic termination'
            else 'ic termination'
        end as termination_type_main
    from {{ ref('int_contract_terminations') }}
    where contract_type_main = 'ic'
),

jira_escalation_activity as ( -- grab the organization and month that a escalation ticket was create in jira
    select
        opsf_org_id as organization_id,
        date_trunc(month, created_at) as activity_month
    from {{ ref('int_jira_deel__issues') }}
    where issue_type in ('Scale Client Escalations', 'Client Escalation')
    group by 1, 2
),

test_contract_add_on_base as (
    select
        date_trunc('month', reporting_date) as activity_month,
        contract_id,
        coalesce(count_if(product_type = 'benefits') > 0, false) as has_benefits,
        coalesce(count_if(product_type = 'shield') > 0, false) as has_shield,
        coalesce(count_if(product_type = 'hofy') > 0, false) as has_hofy,
        coalesce(count_if(product_type = 'coworking_accesses') > 0, false) as has_we_work,
        coalesce(count_if(product_type = 'nda') > 0, false) as has_nda,
        coalesce(count_if(product_type = 'background_check') > 0, false) as has_background_check
    from {{ ref('int_contract_addon_daily') }}
    where product_type is not null
    group by 1, 2
),

integrations_activity as (
    select
        date_trunc('month', activity_month) as activity_month,
        organization_id,
        listagg(distinct integration_name, ', ') as org_integration_types
    from {{ ref('fact_integration_monthly_activity') }}
    where is_active = true
    group by 1, 2
),

-- Todo: refactor
wework_activity as (
    select
        date_trunc('month', date) as activity_month,
        organization_id
    from {{ ref('int_coworking_activity') }}
    where is_month_last_day_or_now = true
    group by 1, 2
),

-- Todo: refactor
equipment_activity as (
    select
        date_trunc('month', date) as activity_month,
        hofy_organization_id,
        provided_equipment_organization_id
    from {{ ref('int_equipment_activity') }}
    where is_month_last_day_or_now = true
    group by 1, 2, 3
),

nda_activity as (
    select
        date_trunc('month', date) as activity_month,
        organization_id
    from {{ ref('int_nda_activity') }}
    where is_month_last_day_or_now = true
    group by 1, 2
),

dpa_agreement_activity as (
    select
        date_trunc('month', date) as activity_month,
        organization_id
    from {{ ref('int_dpa_agreement_activity') }}
    where is_month_last_day_or_now = true
    group by 1, 2
),

shield_activity as (
    select
        date_trunc('month', date) as activity_month,
        organization_id
    from {{ ref('int_shield_activity') }}
    where is_month_last_day_or_now = true
    group by 1, 2
),

travel_insurance_activity as (
    select
        date_trunc('month', date) as activity_month,
        organization_id
    from {{ ref('travel_insurance_activity') }}
    where is_month_last_day_or_now = true
    group by 1, 2
),
-------------

onboarding_assignments as ( -- Todo: remove this section once the sf historical assignment is built
-- purpose of this CTE is to list organization and "csm" assignment where the user has sub_department as 'Onboarding'
    select
        va.organization_id,
        va.sf_csm_id as onboarding_assignment_id
    from {{ ref('stg_vitally_deel__accounts') }} as va
        inner join {{ ref('stg_salesforce_deel__users') }} as su
            on
                va.sf_csm_id = su.user_id
                and su.sub_department = 'Onboarding'
),

--------------

stg_deel_public__eor_contracts as (
    select
        ec.contract_id,
        ec.has_work_visa,
        ec.was_migrated_to_gp
    from {{ ref('stg_deel_public__eor_contracts') }} as ec
),

final as (
    select
        cc.unique_key,
        cc.analysed_month,
        cc.contract_id,
        c.contract_oid,
        cc.contract_activity_type,
        cc.is_contract_churn_final,
        cc.organization_activity_type,
        cc.is_org_churn_final,
        c.contract_type,
        c.contract_type_group,
        c.country as contract_country,
        cc.is_contract_free,
        coalesce(ec.was_migrated_to_gp, false) as was_migrated_to_gp,
        cc.is_discount_end,
        cc.contract_first_month,
        cc.is_contract_first_month,
        iff(date_trunc(month, c.completed_at) <= cc.analysed_month, c.completed_at, null) as contract_completed_at,
        date_trunc(month, c.completed_at) = cc.analysed_month as is_contract_completed_month,
        date_trunc(month, c.completed_at) <= cc.analysed_month as is_contract_completed,
        c.status as contract_status,
        case
            when is_contract_completed = true and c.status in ('user_cancelled', 'cancelled') then 'contract cancelled'
            when is_contract_completed = true and c.status = 'completed' then 'contract completed'
        end as contract_end_type_base,
        lower(iff(is_contract_completed = true, coalesce(ct.termination_type_main, contract_end_type_base), null)) as contract_end_type,
        (iff(is_contract_completed = true, ct.termination_reason, null)) as contract_end_reason,
        cc.is_contract_saved,

        -- Contract Add On Flags
        ec.has_work_visa as has_work_visa_contract,
        cab.has_benefits,
        cab.has_shield,
        cab.has_hofy,
        cab.has_we_work,
        cab.has_nda,
        cab.has_background_check,
        coalesce(
            cab.has_benefits = true
            or cab.has_shield = true
            or cab.has_hofy = true
            or cab.has_we_work = true
            or cab.has_nda = true
            or cab.has_background_check = true,
            false
        ) as has_contract_add_on,
        cc.organization_id,
        ia.organization_id is not null as is_org_integrated,
        ia.org_integration_types,
        jea.organization_id is not null as is_org_jira_client_escalated,
        wa.organization_id is not null as is_org_wework,
        ea.provided_equipment_organization_id is not null as is_org_provided,
        ea2.hofy_organization_id is not null as is_org_hofy,
        na.organization_id is not null as is_org_nda,
        da.organization_id is not null as is_org_dpa,
        sa.organization_id is not null as is_org_shield,
        ti.organization_id is not null as is_org_travel_insurance,
        oa.onboarding_assignment_id is not null as has_onboarding_assignment,
        cc.org_first_month,
        cc.is_org_first_month,
        cc.prev_org_churn_month,
        vc.churned_reason,
        vc.churned_sub_reason,
        vc.churned_addressable,
        cc.revenue_stream,
        cc.local_currency,
        cc.contracts_expected,
        cc.contracts_new,
        cc.contracts_upsell,
        cc.contracts_price_up,
        cc.contracts_flat,
        cc.contracts_price_down,
        cc.contracts_at_risk,
        cc.contracts_no_payment,
        cc.contracts_realized,
        cc.contracts_retained,
        cc.mrr_expected,
        cc.mrr_new,
        cc.mrr_upsell,
        cc.mrr_price_up,
        cc.mrr_flat,
        cc.mrr_price_down,
        cc.mrr_at_risk,
        cc.mrr_no_payment,
        cc.mrr_retained,
        cc.mrr_realized,
        cc.mrr_diff,
        cc.orgs_expected,
        cc.orgs_new,
        cc.orgs_growth,
        cc.orgs_flat,
        cc.orgs_contraction,
        cc.orgs_at_risk,
        cc.orgs_return,
        cc.orgs_churned,
        cc.orgs_retained,
        cc.orgs_active
    from
        churn_and_retention as cc
        left join contracts as c
            on cc.contract_id = c.contract_id
        left join vitally_churn_reasons as vc
            on
                cc.organization_id = vc.organization_id
                and cc.analysed_month = vc.last_churn_month
                and cc.organization_activity_type = 'churn'
        left join contract_terminations as ct
            on cc.contract_id = ct.contract_id
        left join integrations_activity as ia
            on
                cc.organization_id = ia.organization_id
                and cc.analysed_month = dateadd(month, 1, ia.activity_month)
        left join wework_activity as wa
            on
                cc.organization_id = wa.organization_id
                and cc.analysed_month = wa.activity_month
        left join equipment_activity as ea
            on
                cc.organization_id = ea.provided_equipment_organization_id
                and cc.analysed_month = ea.activity_month
        left join equipment_activity as ea2
            on
                cc.organization_id = ea2.hofy_organization_id
                and cc.analysed_month = ea2.activity_month
        left join nda_activity as na
            on
                cc.organization_id = na.organization_id
                and cc.analysed_month = na.activity_month
        left join dpa_agreement_activity as da
            on
                cc.organization_id = da.organization_id
                and cc.analysed_month = da.activity_month
        left join shield_activity as sa
            on
                cc.organization_id = sa.organization_id
                and cc.analysed_month = sa.activity_month
        left join travel_insurance_activity as ti
            on
                cc.organization_id = ti.organization_id
                and cc.analysed_month = ti.activity_month
        left join onboarding_assignments as oa
            on cc.organization_id = oa.organization_id
        left join stg_deel_public__eor_contracts as ec
            on cc.contract_id = ec.contract_id
        left join jira_escalation_activity as jea
            on
                cc.organization_id = jea.organization_id
                and cc.analysed_month = jea.activity_month
        left join test_contract_add_on_base as cab
            on
                cc.analysed_month = cab.activity_month
                and c.contract_id = cab.contract_id
)

select *
from final
