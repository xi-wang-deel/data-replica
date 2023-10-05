-- stg_roots_engage__company.sql

{{
  config(
    materialized = 'view',
    schema = 'roots_engage',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        uuid as company_id,
        deel_organization_id,
        slack_team_id,

        -- Strings
        name as company_name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        users_last_updated as users_last_updated_at

        -- Semi-structured data

    from {{ source('engage_engage', 'roots_company') }}
    where _fivetran_deleted = false
)

select *
from final


