-- fact_payroll_entry_sync_results.sql

{{ config(
    materialized = 'view',
    unique_key = 'payroll_entry_sync_result_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        payroll_entry_sync_result_id,
        payroll_entry_id,
        payroll_component_id,
        payroll_event_id,
        organization_id,
        request_id,
        legal_entity_id,

        -- Strings
        -- Numerics
        -- Booleans
        is_success,

        -- Timestamps
        created_at,
        updated_at
    from {{ ref('stg_deel_payroll_data_sync_hub__payroll_entry_sync_results') }}
)

select *
from final
