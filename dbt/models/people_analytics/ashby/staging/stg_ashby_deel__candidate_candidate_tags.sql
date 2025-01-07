-- stg_ashby_deel__candidate_candidate_tags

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
        tag_id,
        candidate_id,
        organization_id

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other

    from {{ source('shares', 'candidate_candidate_tags') }}
)

select
    {{ dbt_utils.generate_surrogate_key(['tag_id','candidate_id'] ) }} as unique_key,
    *
from final
