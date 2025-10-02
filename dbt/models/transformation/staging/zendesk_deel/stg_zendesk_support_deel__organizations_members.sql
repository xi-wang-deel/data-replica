-- stg_zendesk_support_deel__organizations_members.sql

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with final as (
    select

        -- IDs

        -- Strings
        id as organization_member_id,
        user_id,
        organization_id

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

    from {{ source('zendesk_support', 'organization_member') }}
)

select *
from final
