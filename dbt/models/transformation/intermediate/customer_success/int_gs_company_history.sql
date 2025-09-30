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

spine_range as (
    select
        organization_id_2_gc,
        min(partition_date) as start_date,
        max(partition_date) as end_date
    from {{ ref('stg_gainsight_deel__company_history') }}
    group by 1
),

daily_spine as (
    select
        sr.organization_id_2_gc,
        id.date as partition_date
    from spine_range as sr
        left join {{ ref('int_date') }} as id
            on id.date between sr.start_date and sr.end_date
    where id.date <= current_date
),

daily_spine_gs as (
    select
        -- pk
        {{ dbt_utils.generate_surrogate_key(['ds.organization_id_2_gc', 'ds.partition_date']) }} as unique_key,
        -- ids
        ch.sfdc_account_id as account_id,
        ds.organization_id_2_gc as organization_id,
        ch.slack_channel_id_gc as slack_channel_id,
        -- timestamps
        ds.partition_date,
        ch.max_churn_month_gc as last_churn_month,
        ch.last_csm_assignment_date_gc as last_csm_assignment_date,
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
        ch.last_month_saas_revenue_gc as last_month_saas_revenue,
        -- boolean
        slack_channel_id is not null as has_slack_channel
    from daily_spine as ds
        left join {{ ref('stg_gainsight_deel__company_history') }} as ch
            on
                ds.organization_id_2_gc = ch.organization_id_2_gc
                and ds.partition_date = ch.partition_date
        left join onboarding_dates
            on ch.organization_id_2_gc = onboarding_dates.organization_id
),

final as (
    select
        -- pk
        unique_key,
        -- ids
        account_id,
        organization_id,
        -- timestamps
        partition_date,
        last_churn_month,
        last_csm_assignment_date,
        onboarding_completed_at,
        -- strings
        status,
        slack_channel_name,
        hris_provider_main,
        hris_provider_other,
        contractor_eor_provider,
        global_payroll_provider_main,
        global_payroll_provider_other,
        domestic_payroll_provider_main,
        domestic_payroll_provider_other,
        applicant_tracking_provider,
        churned_reason,
        churned_sub_reason,
        churned_addressable,
        -- numerics
        last_month_saas_revenue,
        -- backfilled to get latest non-null value up to current date
        last_value(csm_segment ignore nulls) over (
            partition by organization_id
            order by partition_date
            rows between unbounded preceding and current row
        ) as csm_segment,
        last_value(slack_channel_id ignore nulls) over (
            partition by organization_id
            order by partition_date
            rows between unbounded preceding and current row
        ) as slack_channel_id,
        last_value(csm_journey ignore nulls) over (
            partition by organization_id
            order by partition_date
            rows between unbounded preceding and current row
        ) as csm_journey,
        -- boolean
        coalesce(lower(csm_journey) = 'escalations only', false) as is_escalations_only,
        has_slack_channel
    from daily_spine_gs
)

select *
from final
