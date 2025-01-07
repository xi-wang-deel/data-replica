-- stg_ashby_deel__candidates_tag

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
        organization_id,
        candidate_tag_id,
        candidate_tag_updated_at,
        imported_id,
        candidate_tag_created_at,
        candidate_tag_title,

        -- Strings

        -- Numerics

        -- Booleans
        is_archived

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other

    from {{ source('shares', 'candidate_tag') }}
)

select *
from final
