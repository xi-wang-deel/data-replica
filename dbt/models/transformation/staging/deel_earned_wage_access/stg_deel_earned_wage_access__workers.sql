-- stg_deel_earned_wage_access__workers.sql

{{ config(
    materialized = 'view',
    schema = 'deel_earned_wage_access',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        id as ewa_worker_id,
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
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        accepted_tos_at::timestamp_tz as accepted_tos_at
        -- Semi-structured data
    from {{ source('deel_earned_wage_access_stream', 'workers') }}
    where "_meta/op" != 'd'
)

select *
from final
