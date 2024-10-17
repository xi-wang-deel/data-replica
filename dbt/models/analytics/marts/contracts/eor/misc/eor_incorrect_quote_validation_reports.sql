-- eor_incorrect_quote_validation_reports.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly']
) }}

with final as (

    select

    -- IDs
        quote_validation_report_id,
        reporter_user_id,
        eor_contract_id_first_created_after_report,
        contract_id_first_created_after_report,
        contract_oid_first_created_after_report,

        -- Strings
        job_scope,
        job_title,
        additional_info,

        -- Numerics
        time_from_report_to_first_contract_creation_minutes,

        -- Booleans
        incorrect_job_title_result,
        incorrect_job_scope_result,
        was_contract_creation_completed,

        -- Timestamps
        created_at,
        updated_at,
        contract_first_created_after_report_at

    from {{ ref('int_eor_incorrect_quote_validation_reports') }}

)

select *
from final
