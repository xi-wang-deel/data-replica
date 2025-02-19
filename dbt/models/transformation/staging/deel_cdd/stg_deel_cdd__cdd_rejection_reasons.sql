-- stg_deel_cdd__cdd_rejection_reasons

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
        id as cdd_rejection_reason_id,

        -- IDs
        cdd_core_id,
        organization_id,
        rejection_reason_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at,
        _fivetran_synced,
        created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_cdd', 'cdd_rejection_reasons') }}
    where
        _fivetran_deleted = false
        and
        deleted_at is null
)

select *
from final
