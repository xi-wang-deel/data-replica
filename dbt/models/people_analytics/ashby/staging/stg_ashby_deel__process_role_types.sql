-- stg_ashby_deel__process_role_types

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
        imported_id,
        organization_id,
        process_role_type_id,

        -- Strings
        process_role_type_title,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        process_role_type_created_at,
        process_role_type_updated_at

        -- Semi-structured data

        -- Other

    from {{ source('shares', 'process_role_type') }}
)

select *
from final
