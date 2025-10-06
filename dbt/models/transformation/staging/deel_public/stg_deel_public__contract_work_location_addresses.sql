-- stg_deel_public__contract_work_location_addresses

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as contract_work_location_address_id,

        -- IDs
        contract_id,
        organization_id,
        remote_address_id,
        entity_address_id,

        -- Strings
        type as work_location_address_type,

        -- Numerics

        -- Booleans
        is_active,

        -- Dates
        end_date,
        effective_date,

        -- Timestamps
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at,

        -- Semi-structured data

        -- Other

    from {{ source('deel_public_stream', 'contract_work_location_addresses') }}
    where "_meta/op" != 'd'
)

select *
from final
