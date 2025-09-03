-- stg_deel_payroll_data_sync_hub__sync_runs.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_data_sync_hub',
    unique_key = 'sync_run_id',
    tags = ['hourly','test-tag']
) }}

with final as (
    select

        -- IDs
        id::string as sync_run_id,
        legal_entity_id::string as legal_entity_id,

        -- Strings
        trigger_type::string as trigger_type,
        status::string as status,

        -- Numerics
        number_of_syncs,

        -- Booleans
        is_full_sync,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('deel_payroll_data_sync_hub_stream', 'sync_runs') }}
    where "_meta/op" != 'd'
)

select *
from final
