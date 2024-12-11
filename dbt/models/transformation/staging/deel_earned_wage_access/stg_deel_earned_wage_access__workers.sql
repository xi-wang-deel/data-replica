-- stg_deel_earned_wage_access__workers.sql

{{ config(
    materialized = 'view',
    schema = 'deel_earned_wage_access',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        id as ewa_workers_id,
        organization_id,
        profile_id,
        granted_access_by_profile_id,
        -- Strings
        status,
        tos_version,
        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        accepted_tos_at
        -- Semi-structured data
    from {{ source('deel_earned_wage_access', 'workers') }}
    where _fivetran_deleted = false
)

select *
from final
