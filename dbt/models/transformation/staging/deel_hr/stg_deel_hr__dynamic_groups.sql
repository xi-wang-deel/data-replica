-- stg_deel_hr__dynamic_groups

{{
  config(
    materialized = 'view',
    schema = 'deel_hr',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as dynamic_group_id,

        -- IDs
        organization_id,
        dql_id as dql_query_id,

        -- Strings
        description,
        name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_public', 'dynamic_groups') }}
    where _fivetran_deleted = false
)

select *
from final
