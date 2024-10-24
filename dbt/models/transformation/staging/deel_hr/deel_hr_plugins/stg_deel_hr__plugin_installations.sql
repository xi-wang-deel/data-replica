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
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_engage', 'plugin_installations') }}
    where _fivetran_deleted = false
)

select *
from final
