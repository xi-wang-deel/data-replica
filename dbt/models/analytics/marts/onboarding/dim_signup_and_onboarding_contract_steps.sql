-- dim_signup_and_onboarding_contract_steps.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    tags = ['hourly', 'product', 'onboarding']
) }}

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    tags = ['hourly', 'product']
) }}

with final as (

    select
        onboarding_step_id,
        profile_type,
        contract_oid,
        current_step,
        current_step_completed_at,
        is_dismissible,
        checklist_type,
        contract_created_at,
        previous_step,
        previous_step_completed_at,
        seconds_spent_at_each_step,
        minutes_spent_at_each_step,
        total_time_spent_on_all_steps
    from {{ ref('int_contract_checklist_onboarding_steps') }}

)

select * from final
