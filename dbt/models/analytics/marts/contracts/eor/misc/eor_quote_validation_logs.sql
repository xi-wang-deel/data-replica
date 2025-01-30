-- eor_quote_validation_logs.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor']
) }}

with final as (

    select

        -- IDs
        eor_quote_validation_log_id,
        client_profile_id,
        client_organization_id,
        eor_contract_id,

        -- Strings
        job_scope,
        job_title,
        client_legal_entity_name,
        client_organization_name,
        employee_name,
        eor_name,
        source,

        -- Booleans
        is_validation_passed,
        is_static_validation_task_title_contains_employee_name_passed,
        is_static_validation_task_scope_too_short_passed,
        is_static_validation_task_scope_contains_names_passed,
        is_ai_validation_task_1_passed,
        is_ai_validation_task_2_passed,
        is_ai_validation_task_3_passed,
        is_ai_validation_task_4_passed,
        is_ai_validation_task_5_passed,
        is_ai_validation_task_38_passed,
        is_expired,

        -- Timestamps
        expires_at,
        created_at,
        updated_at,

        -- Semi-Structured Data
        logs

    from {{ ref('int_eor_quote_validation_logs') }}

)

select *
from final
