-- fact_payroll_data_sync_hub

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        unique_key,
        sync_entity_id,
        contract_oid,
        sync_run_id,
        sync_error_id,

        -- Strings
        entity_sync_status,
        error_message,
        error_type,

        -- Numerics

        -- Booleans
        is_error_resolved,

        -- Timestamps
        entity_sync_created_at,
        entity_sync_updated_at,
        issue_resolved_at

    from {{ ref('int_deel_payroll_data_sync_hub_details') }}
)

select *
from final
