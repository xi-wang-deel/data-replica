-- stg_deel_payroll_data_sync_hub__synced_entities.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_data_sync_hub',
    unique_key = 'synced_entity_id',
    tags = ['hourly','test-tag']
) }}


with final as (
    select

        -- IDs
        id as synced_entity_id,
        legal_entity_id::string as legal_entity_id,
        entity_id,
        case when entity_type = 'CONTRACT' then entity_id end as contract_oid,
        icp_id::string as icp_id,

        -- Strings
        lower(entity_type) as entity_type,
        lower(vendor) as vendor,
        country,

        -- Numerics
        -- Booleans
        -- Timestamps
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at

        -- Semi-structured data

    from {{ source('deel_payroll_data_sync_hub_stream', 'synced_entities') }}
    where "_meta/op" != 'd'
)

select *
from final
