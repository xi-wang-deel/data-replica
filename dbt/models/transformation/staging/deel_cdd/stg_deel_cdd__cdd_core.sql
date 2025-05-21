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
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        updated_at,
        _fivetran_synced,
        created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_cdd', 'cdd_core') }}
    where
        _fivetran_deleted = false
        and
        deleted_at is null
)

select *
from final
