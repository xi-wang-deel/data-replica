-- stg_ashby_deel__org_locations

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
        org_location_id,
        parent_location_hierarchy_id,
        organization_id,
        imported_id,

        -- Strings
        label,
        org_location_name,
        org_location_type,
        path,

        -- Numerics

        -- Booleans
        is_remote,
        is_archived,

        -- Dates

        -- Timestamps
        org_location_updated_at,
        org_location_created_at,

        -- Semi-structured data
        org_location_address

        -- Other

    from {{ source('shares', 'org_location') }}
)

select *
from final
