{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

with remove_duplicates as (
    select
        distinct -- get unique rows and types for each Profile_id. There are many IDs in the original table for the same profile and step.
        pe.profile_id,
        pe.type,
        pe.payload,
        trim(pe.payload['current'], '"') as current_step,
        pe.created_at as current_step_completed_datetime
    from {{ active_snapshot('profile_events_snapshot') }} pe
    where
        type = 'onboarding.step_completed'
        and pe.created_at > '2022-07-07 06:00:00.000000000' -- datetime of implementing the onboarding steps
    qualify row_number() over (partition by pe.profile_id, current_step order by current_step_completed_datetime asc) = 1 -- clean rows with the same current_step but different event_created_at. We are getting the first event
)

select
    dp.profile_id,
    dp.profile_type,  -- will add all profile types incrementally
    rd.type,
    rd.current_step,
    lag(rd.current_step) over (partition by rd.profile_id order by rd.current_step_completed_datetime asc) as previous_step,
    current_step_completed_datetime,
    lag(rd.current_step_completed_datetime) over (partition by rd.profile_id order by rd.current_step_completed_datetime asc) as previous_step_completed_datetime,
    datediff(second, previous_step_completed_datetime, current_step_completed_datetime) as seconds_spent_at_each_step
from {{ active_snapshot('profile_snapshot') }} dp
left join remove_duplicates rd on rd.profile_id = dp.profile_id
where dp.created_at > '2022-07-07 06:00:00.000000000'
