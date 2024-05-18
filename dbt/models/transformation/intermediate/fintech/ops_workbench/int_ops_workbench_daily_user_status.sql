-- int_ops_workbench_daily_user_status.sql

{{
  config(
    materialized = 'table',
    schema = 'deel_ops_workbench',
    tags = ['hourly']
) }}

with

dim_date as (
    select
        date,
        date_time as date_start_at,
        to_timestamp(dateadd(day, 1, date)) as date_end_at
    from {{ ref('dim_date') }}
    where
        date >= '2024-03-21' -- when activity logs table was started
        and date <= current_date()
),

user_status_change_events as (
    select
        affected_entity_id as ops_users_id,
        case
            when new_values = 'true' then 'online'
            when new_values = 'false' then 'offline'
        end as status,
        created_at as status_at
    from {{ ref('stg_deel_ops_workbench__activity_logs') }}
    where activity_log_type = 'USER_STATUS_CHANGED'
),

user_status_change_segments as (
    select
        ops_users_id,
        status,
        status_at as status_start_at,
        coalesce(lead(status_at) over (partition by ops_users_id order by status_at asc), current_timestamp()) as status_end_at
    from user_status_change_events
),

-- join status segments with date dimension,
-- and account for status segments that overlap day boundaries
daily_segments as (
    select
        d.date,
        s.ops_users_id,
        s.status,
        greatest(d.date_start_at, s.status_start_at) as segment_start_at,
        least(d.date_end_at, s.status_end_at) as segment_end_at,
        datediff('second', segment_start_at, segment_end_at) as segment_duration_s
    from dim_date as d
        left join user_status_change_segments as s
            on
                d.date >= to_date(s.status_start_at)
                and d.date <= to_date(s.status_end_at)
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['ops_users_id' , 'date']) }} as unique_key,
        ops_users_id,

        -- Strings
        -- Numerics
        sum(iff(status = 'online', segment_duration_s, 0)) as online_duration_seconds,
        online_duration_seconds / 60.0 as online_duration_minutes,
        online_duration_seconds / 3600.0 as online_duration_hours,
        sum(iff(status = 'offline', segment_duration_s, 0)) as offline_duration_seconds,
        offline_duration_seconds / 60.0 as offline_duration_minutes,
        offline_duration_seconds / 3600.0 as offline_duration_hours,
        online_duration_seconds + offline_duration_seconds as total_duration_seconds,

        -- Booleans
        -- Dates
        date

        -- Timestamps
        -- Semi-structured data
    from daily_segments
    group by all
)

select *
from final
