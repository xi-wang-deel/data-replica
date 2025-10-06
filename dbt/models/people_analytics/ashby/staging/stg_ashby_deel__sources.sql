-- stg_ashby_deel__sources.sql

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
        source_id,
        organization_id,
        source_type_id,
        built_in_id,
        imported_id,
        integration_partner_id,

        -- Strings

        source_title,

        -- Booleans
        is_archived,

        -- Timestamps
        source_created_at,
        source_updated_at

    from
        {{ source('shares', 'source') }}
)

select *
from final
