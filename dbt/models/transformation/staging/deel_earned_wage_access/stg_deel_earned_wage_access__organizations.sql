-- stg_deel_earned_wage_access__organizations.sql

{{ config(
    materialized = 'view',
    schema = 'deel_earned_wage_access',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        id as ewa_organizations_id,
        -- Strings
        status,
        tos_version,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        accepted_tos_at,
        created_at,
        updated_at
        -- Semi-structured data

    from {{ source('deel_earned_wage_access', 'organizations') }}
    where _fivetran_deleted = false
)

select *
from final
