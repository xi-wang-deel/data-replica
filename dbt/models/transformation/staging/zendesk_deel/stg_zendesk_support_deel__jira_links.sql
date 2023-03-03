{{ config(
    materialized = "view",
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}


select

    -- IDs
    link_id,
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


from
    {{ ref('zd_jira_links_snapshot') }}
where dbt_valid_to is null

