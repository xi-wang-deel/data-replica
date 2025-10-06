-- stg_deel_hr__modification_reasons

{{
  config(
    materialized = 'view',
    schema = 'deel_hr',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as modification_reason_id,

        -- IDs
        oid as modification_reason_oid,
        organization_id,

        -- Strings
        description as modification_reason_description,
        reason as modification_reason,

        -- Numerics
        modified_by,

        -- Booleans

        -- Dates

        -- Timestamps
        modified_at::timestamp_tz as modified_at,
        deleted_at::timestamp_tz as deleted_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_public_stream', 'modification_reasons') }}
    where "_meta/op" != 'd'
)

select *
from final
