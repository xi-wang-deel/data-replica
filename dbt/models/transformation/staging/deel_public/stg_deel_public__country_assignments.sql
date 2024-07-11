-- stg_deel_public__country_assignments.sql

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
        id as country_assignment_id,
        assignment_id,
        admin_profile_id,

        -- Strings
        country as country_code,

        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        created_at,
        updated_at
        -- Semi-structured data

    from {{ source('deel_public', 'country_assignments') }}
    where _fivetran_deleted = false
)

select *
from final
