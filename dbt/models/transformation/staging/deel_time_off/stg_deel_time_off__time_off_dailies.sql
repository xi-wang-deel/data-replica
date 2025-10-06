-- stg_deel_time_off__time_off_dailies

{{
  config(
    materialized = 'view',
    schema = 'deel_time_off',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id::string as ID,

        -- IDs
        uid::varchar as uid,
        organization_id::string as organization_id,
        time_off_id::string as time_off_id,

        -- Strings
        type,
        description,

        -- Numerics
        amount,

        -- Booleans
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates
        date,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        flow_published_at::timestamp_tz as _fivetran_synced,
        updated_at::timestamp_tz as updated_at,
        deleted_at::timestamp_tz as deleted_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_time_off_stream', 'time_off_dailies') }}
    where "_meta/op" != 'd'
)

select *
from final
