-- dim_gp_client_input_files.sql

{{ config(
    materialized = 'table',
    unique_key = 'client_payroll_input_file_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'global_payroll',
    tags = ['hourly'],
    persist_docs = {'relation': true, 'columns': true}
) }}

with final as (
    select
        -- IDs
        client_payroll_input_file_id,
        public_id,
        uploader_id,
        legal_entity_id,
        payroll_event_external_id,
        payroll_automation_external_id,

        -- strings
        file_name,
        file_description,
        file_status,
        file_type,
        automation_result,

        -- numerics
        -- booleans
        -- dates
        -- timestamps
        created_at,
        updated_at,
        deleted_at

        -- Semi-structured data

    from {{ ref('stg_deel_public__client_payroll_input_file') }}
    where legal_entity_id != '68285' or file_name ilike '%test%' -- removing test from database

)

select *
from final
