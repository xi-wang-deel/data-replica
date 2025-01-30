-- stg_deel_hr__dql_queries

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
        id as dql_query_id,

        -- IDs
        organization_id,
        profile_id,
        team_id,

        -- Strings
        text_expression,
        dql_expression,
        name,

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        _fivetran_synced,
        created_at,
        updated_at,

        -- Semi-structured data
        structured_query

        -- Other

    from {{ source('deel_reports', 'dql_queries') }}
    where _fivetran_deleted = false
)

select *
from final
