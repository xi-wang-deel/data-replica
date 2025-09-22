-- int_jtbd_amplitude.sql

{{ config(
    materialized = 'incremental',
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['core', 'jobs_to_be_done'],
    incremental_strategy='delete+insert',
    on_schema_change = 'fail',
    transient = false,
    cluster_by=['reporting_date'],
) }}


with spine as (
    select *
    from {{ ref('stg_amplitude__events') }}
    where
        date_trunc(day, event_at) between '2025-01-01' and current_date
    {% if is_incremental() %} --noqa
        and date_trunc(day, event_at) >= (select coalesce(max(reporting_date), '2025-01-01') from {{ this }}) --noqa
    {% endif %} --noqa
),

seed_file as (
    select *
    from {{ ref('stg_data_team__jobs_to_be_done_attributes') }}
),

events as (
    select
        s.event_at as event_timestamp,
        s.user_uuid,
        s.organization_id,
        s.device_id,
        s.country,
        s.session_id,
        s.event_type,
        seed.job_name,
        case
            when s.event_type = seed.start_event then 'start'
            when s.event_type = seed.end_event then 'end'
        end as event_role,
        seed.time_limit_minutes
    from spine as s
        inner join seed_file as seed
            on s.event_type in (seed.start_event, seed.end_event)
    where
        s.event_at >= '2025-01-01'
        and s.is_deel_internal = false
        and s.user_uuid is not null
        -- Apply separate filters for start and end events.
        and (
            -- Logic for START events
            (s.event_type = seed.start_event and (
                seed.start_event_property_name is null
                or array_contains(
                    s.event_properties[seed.start_event_property_name]::string::variant,
                    -- Changed split() to parse_json() to handle the new format
                    parse_json(seed.start_event_property_values)
                )
            ))
            or
            -- Logic for END events
            (s.event_type = seed.end_event and (
                seed.end_event_property_name is null
                or array_contains(
                    s.event_properties[seed.end_event_property_name]::string::variant,
                    -- Changed split() to parse_json() to handle the new format
                    parse_json(seed.end_event_property_values)
                )
            ))
        )
),


ordered_events as (
    select
        user_uuid,
        event_timestamp,
        session_id,
        organization_id,
        device_id,
        country,
        event_type,
        event_role,
        job_name,
        time_limit_minutes,
        lag(event_timestamp) over (partition by user_uuid, job_name order by event_timestamp) as prev_date,
        lag(event_role) over (partition by user_uuid, job_name order by event_timestamp) as prev_role
    from events
),

valid_starts as (
    select distinct
        user_uuid,
        organization_id,
        device_id,
        country,
        event_type,
        event_role,
        event_timestamp as start_time,
        job_name,
        time_limit_minutes,
        row_number() over (partition by user_uuid, job_name order by event_timestamp) as start_id
    from ordered_events
    where
        event_role = 'start'
        and (
            prev_date is null -- valid start if there is no previous event
            or datediff(minute, prev_date, event_timestamp) > time_limit_minutes  -- valid start if time since previous event (start) is higher than defined time limit
            or prev_role = 'end' -- valid start if previous event was ending one
        )

),

matched_sessions as (
    select
        s.user_uuid,
        s.start_id,
        s.organization_id,
        s.device_id,
        s.country,
        s.event_type,
        s.event_role,
        s.job_name,
        s.start_time,
        min(e.event_timestamp) as end_time
    from valid_starts as s
        left join events as e
            on
                s.user_uuid = e.user_uuid
                and e.event_role = 'end'
                and s.job_name = e.job_name
                and e.event_timestamp between s.start_time and dateadd(minute, s.time_limit_minutes, s.start_time)
    where e.event_timestamp is not null or datediff(minute, s.start_time, current_timestamp) > s.time_limit_minutes
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9
),

final_job_sessions as (
    select
        {{ dbt_utils.generate_surrogate_key(['user_uuid', 'job_name', 'start_time', 'start_id']) }} as unique_key,
        user_uuid,
        job_name,
        start_time,
        date_trunc(day, start_time) as reporting_date,
        end_time,
        datediff(second, start_time, end_time) as time_seconds_to_completion,
        round(time_seconds_to_completion / 60, 2) as time_minutes_to_completion,
        coalesce(end_time is not null, false) as is_completed
    from matched_sessions
)

select
    unique_key,
    user_uuid,
    job_name,
    reporting_date,
    start_time,
    end_time,
    time_seconds_to_completion,
    time_minutes_to_completion,
    is_completed
from final_job_sessions
