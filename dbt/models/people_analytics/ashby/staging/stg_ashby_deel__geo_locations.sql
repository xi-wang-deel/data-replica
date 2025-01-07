-- stg_ashby_deel__geo_locations.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'ashby_deel',
    tags = ['people','ashby']
  )
}}


with final as (
    select
        -- IDs
        organization_id,
        geo_location_id,
        parent_location_id,
        provider_location_id,

        -- Strings
        geo_location_type,
        geo_location_name,
        code,
        provider,
        label,
        path,
        timezone,

        -- Numbers
        latitude,
        longitude,

        -- Timestamps
        geo_location_created_at,
        geo_location_updated_at

    from
        {{ source('shares', 'geo_location') }}
)

select *
from final
