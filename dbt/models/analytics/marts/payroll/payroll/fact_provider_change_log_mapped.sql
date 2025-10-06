-- fact_provider_change_log_mapped.sql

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
        payroll_data_sync_hub_id,
        payroll_run_id,
        entity_id,
        provider_legal_entity_id,
        deel_legal_entity_id,
        provider_employee_id,

        -- strings
        entity_name,
        provider,
        source,
        update_type,
        provider_legal_entity_name,
        provider_employee_number,

        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        created_at,
        provider_timestamp
    from {{ ref('int_provider_change_log_mapped') }}
)

select *
from final
