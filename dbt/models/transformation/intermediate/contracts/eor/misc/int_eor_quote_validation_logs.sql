-- int_eor_quote_validation_logs.sql

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly', 'eor']
) }}

with individual_validations as (

    select
        logs.*,
        coalesce(
            'ai_validation_task_' || vals.value:aiValidationTaskId::string,
            'static_validation_task_' || lower(regexp_replace(
                object_keys(vals.value:validationResult)[0]::string,
                '([a-z])([A-Z])', '\\1_\\2'
            ))
        ) as individual_validation_column_name,
        vals.value:isValidationPassed::boolean as is_individual_validation_passed
    from {{ ref('stg_deel_public__eor_quote_validation_logs') }} as logs,
        lateral flatten(input => logs) as vals

),

final as (

    select
        eor_quote_validation_log_id,
        client_profile_id,
        client_organization_id,
        eor_contract_id,
        job_scope,
        job_title,
        client_legal_entity_name,
        client_organization_name,
        employee_name,
        eor_name,
        source,
        is_validation_passed,
        is_expired,
        expires_at,
        created_at,
        updated_at,
        logs,
        min("'static_validation_task_title_contains_employee_name'") as is_static_validation_task_title_contains_employee_name_passed, --noqa
        min("'static_validation_task_scope_too_short'") as is_static_validation_task_scope_too_short_passed, --noqa
        min("'static_validation_task_scope_contains_names'") as is_static_validation_task_scope_contains_names_passed, --noqa
        min("'ai_validation_task_1'") as is_ai_validation_task_1_passed, --noqa
        min("'ai_validation_task_2'") as is_ai_validation_task_2_passed, --noqa
        min("'ai_validation_task_3'") as is_ai_validation_task_3_passed, --noqa
        min("'ai_validation_task_4'") as is_ai_validation_task_4_passed, --noqa
        min("'ai_validation_task_5'") as is_ai_validation_task_5_passed, --noqa
        min("'ai_validation_task_38'") as is_ai_validation_task_38_passed --noqa
    from individual_validations
        pivot (min(is_individual_validation_passed) for individual_validation_column_name in (
            'static_validation_task_title_contains_employee_name',
            'static_validation_task_scope_too_short',
            'static_validation_task_scope_contains_names',
            'ai_validation_task_1',
            'ai_validation_task_2',
            'ai_validation_task_3',
            'ai_validation_task_4',
            'ai_validation_task_5',
            'ai_validation_task_38'
        ))
    group by all

)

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

from final
