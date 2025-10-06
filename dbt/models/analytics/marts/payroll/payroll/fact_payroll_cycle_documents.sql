-- fact_payroll_cycle_documents.sql

{{ config(
    materialized = 'view',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        unique_key,
        payroll_event_external_id,
        data_source_document_id,
        uploader_id,

        -- Strings
        data_source,
        document_type,
        file_name,
        uploader_email,

        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        created_at
    from {{ ref('int_payroll_cycle_documents') }}
)

select *
from final
