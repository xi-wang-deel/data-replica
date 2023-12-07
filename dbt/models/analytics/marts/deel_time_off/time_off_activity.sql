-- time_off_activity.sql

{{
  config(
    materialized = 'table',
    unique_key = 'time_off_activity_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_time_off',
    tags = ['hourly']
  )
}}

with recursive date_spine as (
    -- start from '2023-01-01'
    select '2023-01-01'::date as spine_date
    union all
    select dateadd(day, 1, spine_date)
    from date_spine
    -- continue until the current date
    where spine_date < current_date
),

base_organization as (
    select
        organization_id,
        max_churn_month as org_churn_month
    from {{ ref('base_organization') }}
    -- excluding time off requests from organizations with active time off integrations, subject to future change
    where organization_id not in (select organization_id from {{ ref('int_integrations_activity') }} where is_time_off_plugin_enabled = true)
),

cross_join as (
    select
        date_spine.spine_date,
        base_organization.organization_id,
        base_organization.org_churn_month
    from date_spine
        cross join base_organization
),

joined_cte as (
    select
        {{ dbt_utils.generate_surrogate_key(['cross_join.spine_date', 'cross_join.organization_id', 'time_offs.time_off_id']) }}
            as time_off_activity_id,
        cross_join.spine_date,
        cross_join.organization_id,
        cross_join.org_churn_month,
        time_off_profiles.id,
        time_offs.time_off_id,
        time_offs.requested_at,
        coalesce(time_offs.requested_at::date = cross_join.spine_date, false) as active_on_day
        -- coalesce(cross_join.spine_date between time_offs.requested_at::date and time_offs.requested_at::date + interval '90 days', false) as active_on_90_following_days
    from cross_join
        left join {{ ref('stg_deel_time_off__profiles') }} as time_off_profiles
            on cross_join.organization_id = time_off_profiles.organization_id
        left join {{ ref('stg_deel_time_off__time_offs') }} as time_offs
            on time_off_profiles.id = time_offs.requester_profile_id
    -- keeping only time off requests that were requested after '2023-01-01'
    where time_offs.requested_at is not null and time_offs.requested_at >= '2023-01-01'
),

reset_point as (
    select
        *,
        iff(active_on_day = true, requested_at, null) as reset_point
    from joined_cte
),

extended_reset_point as (
    select
        *,
        max(reset_point)
            over (partition by organization_id, time_off_id order by spine_date rows between unbounded preceding and current row)
            as latest_reset_point
    from reset_point
),

active_next_90_days as (
    select
        *,
        -- checking if spine_date is within 90 days of the latest reset point for each organization_id and time_off_id
        iff(spine_date between latest_reset_point and dateadd('day', 90, latest_reset_point), true, false) as active_on_90_following_days
    from extended_reset_point
)

select * exclude (reset_point, latest_reset_point)
from active_next_90_days
