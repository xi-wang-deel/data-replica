-- stg_deel_payroll_data_sync_hub__sync_entities

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_data_sync_hub',
    unique_key = 'sync_entity_id',
    tags = ['hourly']
) }}

with final as (
    select

        -- IDs
        id::string as sync_entity_id,
        entity_oid::string as contract_oid,
        sync_run_id::string as sync_run_id,

        -- Strings
        status::string as status,

        -- Numerics
        -- Booleans
        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('deel_payroll_data_sync_hub_stream', 'sync_entities') }}
    where "_meta/op" != 'd'
)

select *
from final
