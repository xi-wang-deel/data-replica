-- int_accounting_integration_churn_activities.sql

{{
  config(
    materialized = 'table',
    schema = 'connectivity',
    tags = ['bi_daily']
  )
}}

with accounting_integrations as (

    select *
    from {{ ref('int_integration_activities_stitched') }}
    where
        integration_category = 'accounting'
        and integration_built_by = 'deel'

),

inactivity_streaks as (

    select
        *,
        -- increment when integration becomes active, to define reset periods
        sum(case when is_active then 1 else 0 end)
            over (partition by integration_id order by activity_month) as active_reset_id
    from accounting_integrations

),

activity_with_churn_window as (

    select
        *,
        -- ensure a full 4-month rolling window
        count(*) over (
            partition by integration_id, active_reset_id
            order by activity_month
            rows between 3 preceding and current row
        ) as rolling_window_size,

        -- count how many of those 4 months are inactive
        count_if(is_active = false) over (
            partition by integration_id, active_reset_id
            order by activity_month
            rows between 3 preceding and current row
        ) as inactive_rolling_count
    from inactivity_streaks

),

flagged_churns as (

    select
        *,
        -- flag only the 4th inactive month in a streak
        is_active = false
        and inactive_rolling_count = 4
        and rolling_window_size = 4
        and lag(inactive_rolling_count) over (
            partition by integration_id, active_reset_id
            order by activity_month
        ) < 4 as is_accounting_integration_churned
    from activity_with_churn_window

),

churn_events as (

    select
        *,
        case when is_accounting_integration_churned then activity_month end as churned_month,
        -- forward fill churned_month to later rows for reactivation tracking
        max(case when is_accounting_integration_churned then activity_month end)
            over (
                partition by integration_id order by activity_month
                rows between unbounded preceding and current row
            ) as latest_churned_month,
        -- increment churn group each time a churn is flagged
        sum(case when is_accounting_integration_churned then 1 else 0 end)
            over (partition by integration_id order by activity_month) as churn_event_id
    from flagged_churns

),

final as (

    select
        pk as unique_key,
        activity_month,
        integration_id,
        organization_id,
        integration_name,
        is_active,
        first_active_month,
        last_active_month,
        deleted_month,
        churned_month as accounting_integration_churned_month,
        is_accounting_integration_churned,

        -- reactivated if integration becomes active after churn
        coalesce(
            is_active = true
            and activity_month > latest_churned_month
            and row_number() over (
                partition by integration_id, churn_event_id
                order by case when is_active = true and activity_month > latest_churned_month then activity_month end
            ) = 1, false
        ) as is_accounting_integration_reactivated

    from churn_events

)

select *
from final
