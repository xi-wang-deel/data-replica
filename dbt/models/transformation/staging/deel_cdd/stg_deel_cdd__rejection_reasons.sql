-- stg_deel_cdd__rejection_reasons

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
        id as rejection_reason_id,

        -- IDs

        -- Strings
        description,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced,
        updated_at,
        created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_cdd', 'rejection_reasons') }}
    where
        _fivetran_deleted = false
        and
        deleted_at is null
)

select *
from final
