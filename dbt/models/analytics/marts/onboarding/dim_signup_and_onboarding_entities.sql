-- dim_signup_and_onboarding_entities.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    unique_key = 'legal_entity_id',
    tags = ['hourly', 'product', 'onboarding']
) }}

with final as (
    select
        dso.legal_entity_id,
        dso.profile_type,

        -- timestamps
        dso.legal_entity_created_at,
        dso.activate_global_payroll_step_at,
        dso.add_your_people_step_at,
        dso.earliest_global_payroll_step_completed_at,
        dso.first_payroll_cycle_step_at,
        dso.global_payroll_completed_at,
        dso.parallel_run_step_at,
        dso.pay_deposit_step_at,
        dso.upload_registration_documents_step_at,

        -- booleans
        dso.is_new_gp_onboarding,
        dso.is_activate_global_payroll_step_completed,
        dso.is_add_your_people_step_completed,
        dso.is_first_payroll_cycle_step_completed,
        dso.is_global_payroll_completed,
        dso.is_parallel_run_step_completed,
        dso.is_pay_deposit_step_completed,
        dso.is_upload_registration_documents_step_completed,

        dso.is_activate_global_payroll_step_visible,
        dso.is_add_your_people_step_visible,
        dso.is_first_payroll_cycle_step_visible,
        dso.is_parallel_run_step_visible,
        dso.is_pay_deposit_step_visible,
        dso.is_upload_registration_documents_step_visible,
        datediff(minute, dso.earliest_global_payroll_step_completed_at, dso.global_payroll_completed_at) as minutes_in_global_payroll
    from {{ ref('int_entity_onboarding_pivoted') }} as dso
)

select * from final
