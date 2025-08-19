-- stg_deel_hr__plugin_installations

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
        id as plugin_installation_id,
        plugin_id,
        organization_id,

        -- Strings
        install_status,


        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_engage_stream', 'plugin_installations') }}
    where "_meta/op" != 'd'
)

select *
from final
