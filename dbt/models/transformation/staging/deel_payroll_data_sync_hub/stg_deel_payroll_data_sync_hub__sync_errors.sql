-- stg_deel_payroll_data_sync_hub__sync_errors

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_data_sync_hub',
    unique_key = 'sync_error_id',
    tags = ['hourly']
) }}

with final as (
    select

        -- IDs
        id as sync_error_id,
        sync_entity_id,

        -- Strings
        error_message,
        error_type,

        -- Numerics

        -- Booleans
        resolved as is_error_resolved,

        -- Timestamps
        resolved_at as issue_resolved_at

        -- Semi-structured data

    from {{ source('deel_payroll_data_sync_hub_stream', 'sync_errors') }}
    where "_meta/op" != 'd'
)

select *
from final
