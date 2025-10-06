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
        accepted_tos_at::timestamp_tz as accepted_tos_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at
        -- Semi-structured data

    from {{ source('deel_earned_wage_access_stream', 'organizations') }}
    where "_meta/op" != 'd'
)

select *
from final
