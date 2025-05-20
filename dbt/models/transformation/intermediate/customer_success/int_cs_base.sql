-- int_cs_base.sql

{{ config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['daily'],
) }}

with salesforce_users as (
  select
    user_id,
    name,
    manager_name
  from {{ ref('salesforce_users') }}
),

cs_onboarding as (
    select
        organization_id,
        min(actual_go_live_date_corrected) as go_live_date
    from {{ ref('cs_onboarding') }}
    where organization_id is not null
    group by 1
),

final as (
    select
        -- pk
        isad.account_date_id,
        -- id's
        isad.account_id,
        isad.organization_id,
        isad.account_csm_id as csm_id,
        org.csm_id as csm_id_current,
        ch.slack_channel_id,
        -- date
        isad.partition_date as reporting_date,
        coalesce(cso.go_live_date, ch.onboarding_completed_at) as onboarding_completion_date,
        org.name as organization_name,
        su1.name as csm_name,
        su1.manager_name as csm_manager_name,
        -- string
        ch.csm_journey,
        ch.csm_segment,
        ch.hris_provider_main,
        ch.hris_provider_other,
        ch.contractor_eor_provider,
        ch.global_payroll_provider_main,
        ch.global_payroll_provider_other,
        ch.domestic_payroll_provider_main,
        ch.domestic_payroll_provider_other,
        ch.applicant_tracking_provider,
        coalesce(onboarding_completion_date is not null, false) as is_onboarding_complete,
        coalesce(lower(ch.csm_journey) = 'escalations only', false) as is_escalations_only
    from {{ ref('int_salesforce_accounts_daily') }} as isad
    left join {{ ref('int_gs_company_history') }} ch
        on ch.organization_id = isad.organization_id
        and ch.partition_date = isad.partition_date
    left join {{ ref('base_organization') }} org
        on isad.organization_id = org.organization_id
    left join cs_onboarding cso
        on isad.organization_id = cso.organization_id
    left join salesforce_users su1
        on isad.account_csm_id = su1.user_id
    where isad.partition_date >= '2024-01-01'
)

select *
from final
