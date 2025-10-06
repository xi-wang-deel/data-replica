-- stg_ashby_deel__candidates_location.sql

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
        candidate_location_id,
        organization_id,
        candidate_id,
        geo_location_id,

        -- Strings
        source,
        location_text,

        -- Booleans
        is_primary,


        -- Timestamps
        candidate_location_created_at,
        candidate_location_updated_at

    from
        {{ source('shares', 'candidate_location') }}
)

select *
from final
