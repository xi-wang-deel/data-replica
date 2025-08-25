-- stg_deel_admin__assignments

{{
  config(
    materialized = 'view',
    schema = 'deel_admin',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        id as assignment_id,
        entity_id,
        assignee_id,

        -- Strings
        entity_type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _record_merged_at::timestamp_tz as _fivetran_synced,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_admin_stream', 'assignments') }}
    where "_meta/op" != 'd'
)

select *
from final
