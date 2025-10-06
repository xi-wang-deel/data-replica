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
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,
        created_at::timestamp_tz as created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_cdd_stream', 'cdd_rejection_reasons') }}
    where
        "_meta/op" != 'd'
        and
        deleted_at is null
)

select *
from final
