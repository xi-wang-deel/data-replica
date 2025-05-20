-- int_gs_company_history.sql

{{ config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['daily'],
) }}

with onboarding_dates as ( -- First onboarding_completion_date record per org
    select
        organization_id,
        min(onboarding_completed_at) as onboarding_completed_at
    from {{ ref('stg_gainsight_deel__company_history') }}
    where
        onboarding_completed_at is not null
    group by 1
),

final as (
    select
        -- pk
        ch.unique_key,
        -- ids
        ch.account_id,
        ch.organization_id,
        ch.slack_channel_id,
        -- timestamps
        ch.partition_date,
        ch.last_churn_month,
        onboarding_dates.onboarding_completed_at,
        -- strings
        ch.status,
        ch.slack_channel_name,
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
        ch.churned_reason,
        ch.churned_sub_reason,
        ch.churned_addressable,
        -- numerics
        ch.last_month_saas_revenue
        -- booleans
    from {{ ref('stg_gainsight_deel__company_history') }} as ch
    left join onboarding_dates
        on ch.organization_id = onboarding_dates.organization_id
)

select *
from final