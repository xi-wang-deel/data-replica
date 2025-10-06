-- stg_ashby_deel__source_types.sql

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
        source_type_id,
        organization_id,
        built_in_id,
        imported_id,

        -- Strings

        source_type_title,

        -- Booleans
        is_archived,

        -- Timestamps
        source_type_created_at,
        source_type_updated_at

    from
        {{ source('shares', 'source_type') }}
)

select *
from final
