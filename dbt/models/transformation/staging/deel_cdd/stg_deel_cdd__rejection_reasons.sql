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
        _record_merged_at::timestamp_tz as _fivetran_synced,
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_cdd_stream', 'rejection_reasons') }}
    where
        "_meta/op" != 'd'
        and
        deleted_at is null
)

select *
from final
