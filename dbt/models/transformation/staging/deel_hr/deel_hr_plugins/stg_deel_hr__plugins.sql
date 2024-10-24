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
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_engage', 'plugins') }}
    where _fivetran_deleted = false
)

select *
from final
