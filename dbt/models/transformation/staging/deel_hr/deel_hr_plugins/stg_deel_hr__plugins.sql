-- stg_deel_hr__plugins

{{
  config(
    materialized = 'view',
    schema = 'deel_hr',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as plugin_id,
        app_id,

        -- Strings
        app_name,
        short_description,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_engage_stream', 'plugins') }}
    where "_meta/op" != 'd'
)

select *
from final
