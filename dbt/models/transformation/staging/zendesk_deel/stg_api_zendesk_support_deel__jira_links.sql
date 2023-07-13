-- stg_api_zendesk_support_deel__jira_links.sql

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with final as (
    select

        -- IDs
        id as link_id,
        ticket_id,
        issue_id,

        -- Strings
        issue_key,
        url,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('api', 'zd_jira_links') }}
)

select *
from final
