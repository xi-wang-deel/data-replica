-- int_gs_company_history.sql

{{ config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['daily'],
) }}

with onboarding_dates as ( -- First onboarding_completion_date record per org
    select
        organization_id_2_gc as organization_id,
        min(onboarding_completed_at_gc) as onboarding_completed_at
    from {{ ref('stg_gainsight_deel__company_history') }}
    where
        onboarding_completed_at_gc is not null
    group by 1
),

final as (
    select
        -- pk
        {{ dbt_utils.generate_surrogate_key(['organization_id_2_gc', 'partition_date']) }} as unique_key,
        -- ids
        ch.sfdc_account_id as account_id,
        ch.organization_id_2_gc as organization_id,
        ch.slack_channel_id_gc as slack_channel_id,
        -- timestamps
        ch.partition_date,
        ch.max_churn_month_gc as last_churn_month,
        onboarding_dates.onboarding_completed_at,
        -- strings
        lower(ch.status) as status,
        ch.slack_channel_name_gc as slack_channel_name,
        lower(ch.csm_journey_gc) as csm_journey,
        lower(ch.csm_client_segment_gc) as csm_segment,
        lower(ch.hris_gc) as hris_provider_main,
        lower(ch.hris_other_gc) as hris_provider_other,
        lower(ch.contractor_eor_provider_gc) as contractor_eor_provider,
        lower(ch.global_payroll_gc) as global_payroll_provider_main,
        lower(ch.global_payroll_other_gc) as global_payroll_provider_other,
        lower(ch.domestic_payroll_gc) as domestic_payroll_provider_main,
        lower(ch.domestic_payroll_other_gc) as domestic_payroll_provider_other,
        lower(ch.applicant_tracking_software_gc) as applicant_tracking_provider,
        lower(ch.churn_main_reason_gc) as churned_reason,
        lower(ch.churn_subreason_gc) as churned_sub_reason,
        ch.churn_subreason_addressable_gc as churned_addressable,
        -- numerics
        ch.last_month_saas_revenue_gc as last_month_saas_revenue
        -- booleans
    from {{ ref('stg_gainsight_deel__company_history') }} as ch
        left join onboarding_dates
            on ch.organization_id_2_gc = onboarding_dates.organization_id
)

select *
from final
