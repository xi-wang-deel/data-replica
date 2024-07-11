-- stg_deel_public__admin_team_assignments_definitions.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as assignment_id,
        admin_team_id,

        -- Strings
        name as assignment_name,

        -- Numerics
        -- Booleans
        is_required,
        -- Dates
        -- Timestamps
        created_at,
        updated_at
        -- Semi-structured data

    from {{ source('deel_public', 'admin_team_assignment_definitions') }}
    where _fivetran_deleted = false
)

select *
from final
