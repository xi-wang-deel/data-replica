-- dim_signup_and_onboarding_organization_steps.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    tags = ['hourly', 'product', 'onboarding']
) }}

with final as (

    select
        onboarding_step_id,
        organization_id,
        current_step,
        previous_step,
        is_dismissible,
        checklist_type,
        profile_type,
        organization_created_at,
        previous_step_completed_at,
        current_step_completed_at,
        minutes_spent_since_org_creation,
        seconds_spent_at_each_step,
        minutes_spent_at_each_step,
        total_time_spent_on_all_steps
    from {{ ref('int_organization_onboarding_steps') }}

)

select * from final
