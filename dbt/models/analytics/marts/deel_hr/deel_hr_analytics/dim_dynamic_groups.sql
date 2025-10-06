-- dim_dynamic_groups.sql

{{ config(
    materialized = 'view',
    unique_key = 'dynamic_group_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['hourly']
) }}


with final as (
    select
        -- Primary Key
        dynamic_group_id,

        -- IDs
        organization_id,
        dql_query_id,

        -- Strings
        description,
        name,

        -- Numerics

        -- Booleans
        is_first_organization_dynamic_group,
        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ ref('int_deel_hr__dynamic_groups') }}
)

select *
from final
