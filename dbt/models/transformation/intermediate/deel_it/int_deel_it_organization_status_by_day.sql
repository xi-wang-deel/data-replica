-- int_deel_it_organization_status_by_day

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with days as (
    select distinct
        date_day,
        dateadd(day, 1, date_day) as date_day_plus_1_day
    from {{ ref('int_deel_it_calender') }}
    where date_day <= current_date()
),

events as (
    select
        created_at,
        organization_id,
        status
    from {{ ref('int_deel_it_organization_log_events') }}
    where
        created_at is not null
        and organization_id is not null
),

-- Get the date range each organization has been active based on log events
org_activity_periods_base as (
    select
        organization_id,
        min(cast(created_at as date)) as first_activity_date,
        max(cast(created_at as date)) as last_activity_date
    from events
    group by organization_id
),

-- Get the last status for each organization
org_last_status as (
    select
        organization_id,
        status as last_status
    from events
    qualify row_number() over (partition by organization_id order by created_at desc) = 1
),

-- Combine activity periods with last status
org_activity_periods as (
    select
        oab.organization_id,
        oab.first_activity_date,
        case
            when ols.last_status = 'active' then current_date()  -- If currently active, include today
            else oab.last_activity_date  -- If currently inactive, stop at last activity date
        end as last_activity_date
    from org_activity_periods_base as oab
        left join org_last_status as ols
            on oab.organization_id = ols.organization_id
),

spine as (
    -- Only create date-org combinations where the org had log activity
    -- This avoids creating unnecessary records for inactive periods
    select
        days.date_day,
        days.date_day_plus_1_day,
        org_activity_periods.organization_id
    from days
        inner join org_activity_periods
            on
                days.date_day >= org_activity_periods.first_activity_date
                and days.date_day <= org_activity_periods.last_activity_date
),

spine_events as (
    select distinct
        spine.date_day,
        spine.organization_id,
        -- Get first status recorded on this specific day
        first_value(events.status) over (
            partition by spine.organization_id, spine.date_day
            order by events.created_at
            rows between unbounded preceding and unbounded following
        ) as first_status_of_day,
        -- Get last status recorded on this specific day
        last_value(events.status) over (
            partition by spine.organization_id, spine.date_day
            order by events.created_at
            rows between unbounded preceding and unbounded following
        ) as last_status_of_day
    from spine
        left join events
            on
                spine.organization_id = events.organization_id
                and spine.date_day <= events.created_at
                and spine.date_day_plus_1_day > events.created_at
),

windowed_values as (
    select
        date_day,
        organization_id,
        first_status_of_day,
        last_status_of_day,
        -- Forward-fill: carry forward the last known status from previous days
        last_value(last_status_of_day ignore nulls) over (
            partition by organization_id
            order by date_day
            rows unbounded preceding
        ) as prior_non_null_status
    from spine_events
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['date_day', 'organization_id']) }} as unique_key,
        date_day,
        organization_id,
        -- Use today's status if available, otherwise fall back to previous status
        coalesce(
            last_status_of_day,
            prior_non_null_status
        ) as status
    from windowed_values
)

select * from final
