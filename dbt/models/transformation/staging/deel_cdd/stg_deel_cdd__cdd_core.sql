-- stg_deel_cdd__cdd_core

{{
  config(
    materialized = 'view',
    schema = 'deel_cdd',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as cdd_core_id,

        -- IDs
        organization_id,
        legal_entity_id,
        contractor_id,

        -- Strings
        type,
        status,

        -- Numerics

        -- Booleans
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,
        created_at::timestamp_tz as created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_cdd_stream', 'cdd_core') }}
    where
        "_meta/op" != 'd'
        and
        deleted_at is null
)

select *
from final
