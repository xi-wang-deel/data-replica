-- dim_signup_and_onboarding_organization_steps.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'onboarding_step_id',
    schema = 'onboarding',
    tags = ['hourly', 'product', 'onboarding']
) }}

with step_durations as (
    select
        onboarding_step_id,
        organization_id,
        current_step,
        is_dismissible,
        checklist_type,
        current_step_completed_at,
        organization_created_at,
        'organization' as profile_type,
        lag(current_step) over (partition by organization_id, checklist_type order by current_step_completed_at asc) as previous_step,
        lag(current_step_completed_at)
            over (partition by organization_id, checklist_type order by current_step_completed_at asc)
            as previous_step_completed_at,
        datediff(
            second,
            lag(current_step_completed_at) over (partition by organization_id, checklist_type order by current_step_completed_at asc),
            current_step_completed_at
        ) as seconds_spent_at_each_step
    from {{ ref('int_organization_onboarding_steps') }}
),

final as (
    select
        onboarding_step_id,
        organization_id,
        current_step,
        is_dismissible,
        checklist_type,
        current_step_completed_at,
        organization_created_at,
        datediff(minute, organization_created_at, current_step_completed_at) as minutes_spent_since_org_creation,
        profile_type,
        previous_step,
        previous_step_completed_at,
        seconds_spent_at_each_step,
        seconds_spent_at_each_step / 60 as minutes_spent_at_each_step,
        sum(coalesce(seconds_spent_at_each_step / 60, 0))
            over (partition by organization_id order by current_step_completed_at asc)
            as total_time_spent_on_all_steps
    from
        step_durations
)

select * from final
