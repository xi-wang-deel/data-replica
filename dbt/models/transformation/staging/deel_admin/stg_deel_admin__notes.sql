-- stg_deel_admin__notes

{{
  config(
    materialized = 'view',
    schema = 'deel_admin',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as note_id,

        -- IDs
        entity_id,
        user_id,

        -- Strings
        context,
        text,
        entity_type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,
        created_at::timestamp_tz as created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_admin_stream', 'notes') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
