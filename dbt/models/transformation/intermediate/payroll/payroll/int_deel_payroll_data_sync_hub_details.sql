-- int_deel_payroll_data_sync_hub_details

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with sync_entities as (
    select *
    from {{ ref('stg_deel_payroll_data_sync_hub__sync_entities') }}
),

sync_errors as (
    select *
    from {{ ref('stg_deel_payroll_data_sync_hub__sync_errors') }}
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['entities.sync_entity_id', 'errors.sync_error_id']) }} as unique_key,
        entities.sync_entity_id,
        entities.contract_oid,
        entities.sync_run_id,
        errors.sync_error_id,

        -- Strings
        entities.status as entity_sync_status,
        errors.error_message,
        errors.error_type,

        -- Numerics

        -- Booleans
        errors.is_error_resolved,

        -- Timestamps
        entities.created_at as entity_sync_created_at,
        entities.updated_at as entity_sync_updated_at,
        errors.issue_resolved_at

    from sync_entities as entities
        left join sync_errors as errors
            on entities.sync_entity_id = errors.sync_entity_id
)

select *
from final
