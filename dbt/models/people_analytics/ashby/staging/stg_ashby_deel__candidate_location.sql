-- stg_ashby_deel__candidate_location

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'ashby_deel',
    tags = ['people', 'ashby']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        candidate_location_updated_at,
        candidate_location_id,
        candidate_location_created_at,
        organization_id,
        candidate_id,
        geo_location_id,

        -- Strings
        location_text,
        source,

        -- Numerics

        -- Booleans
        is_primary

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other

    from {{ source('shares', 'candidate_location') }}
)

select *
from final
