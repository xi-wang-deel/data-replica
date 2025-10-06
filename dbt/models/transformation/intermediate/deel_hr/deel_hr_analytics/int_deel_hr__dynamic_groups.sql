-- int_deel_hr__dynamic_groups.sql

{{ config(
    materialized = 'table',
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
        coalesce(
            row_number() over (partition by organization_id order by created_at, dynamic_group_id) = 1,
            false
        ) as is_first_organization_dynamic_group,
        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ ref('stg_deel_hr__dynamic_groups') }}
)

select *
from final
