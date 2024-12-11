-- stg_deel_earned_wage_access__withdrawal_requests.sql

{{ config(
    materialized = 'view',
    schema = 'deel_earned_wage_access',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        id as ewa_withdrawal_requests_id,
        organization_id,
        withdrawal_id,
        reviewer_profile_id,
        -- Strings
        status,
        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        deleted_at,
        reviewed_at
        -- Semi-structured data
    from {{ source('deel_earned_wage_access', 'withdrawal_requests') }}
    where _fivetran_deleted = false
)

select *
from final
