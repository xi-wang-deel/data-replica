-- dim_signup_and_onboarding_profile_steps 

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    unique_key = ['profile_step_id'],
    tags = ['hourly', 'product']
) }}

with final as (
    select
        *,
        lag(current_step) over (partition by profile_id order by current_step_completed_at) as previous_step,
        lag(current_step_completed_at) over (partition by profile_id order by current_step_completed_at) as previous_step_completed_at,
        round(datediff(minute, previous_step_completed_at, current_step_completed_at) / 60, 2) as minutes_spent_at_each_step
    from {{ ref('int_signup_and_onboarding') }}
)

select * from final
