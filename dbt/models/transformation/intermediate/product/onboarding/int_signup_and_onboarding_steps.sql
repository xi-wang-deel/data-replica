-- int_signup_and_onboarding_steps

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    unique_key = ['profile_id'],
    tags = ["hourly", "product"]
) }}

-- returning every unique onboarding step
{% set signup_and_onboarding_steps = dbt_utils.get_column_values(
        table=ref('stg_deel_public__profile_events'),
        where="type = 'onboarding.step_completed'",
        column='payload:current::varchar',
) %}

with extracting_current_step as (
    -- getting unique rows and types for each profile_id - there are profile_id's in the original table for the same profile and step
    select distinct
        profile_events.profile_id,
        profile_events.payload:current::varchar as current_step,
        profile_events.created_at as current_step_completed_datetime
    from {{ ref('stg_deel_public__profile_events') }} as profile_events
    where
        profile_events.type = 'onboarding.step_completed'
        -- filtering out datetimes before onboarding steps were implemented - they didn't exist before this
        and profile_events.created_at > '2022-07-07 06:00:00.000000000'
    -- filtering out rows with the same current_step but different event_created_at - getting the first event
    qualify row_number() over (partition by profile_events.profile_id, current_step order by current_step_completed_datetime asc) = 1
),

pivoting_table as (
    select
        profile_id,
        {% for step in signup_and_onboarding_steps %} --noqa: LT02
            max(case when current_step = '{{ step }}' then current_step_completed_datetime end) as "{{ step }}" --noqa: LT02
            {% if not loop.last %}, {% endif %} --noqa: LT02
        {% endfor %} --noqa: LT02
    from extracting_current_step
    group by profile_id
),

calculating_times as (
    select
        *,
        -- calculating the time spent between the first and last step
        datediff(days, user_registered, onboarding_completed) as days_start_to_finish
    from pivoting_table
    -- filtering out accounts that don't follow the correct pattern (about 590 profiles as of 2023-10)
    where datediff(days, user_registered, onboarding_completed) > 0
)

select * from calculating_times
