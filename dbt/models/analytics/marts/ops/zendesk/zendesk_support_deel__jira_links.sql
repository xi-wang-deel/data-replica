--zendesk_support_deel__jira_links.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

select

    -- IDs
    link_id,
    ticket_id,
    jira_issue_id,

    -- Strings
    jira_issue_key,
    status_category,
    team_owning_the_request,

    -- Numerics


    -- Booleans
    was_incorrectly_escalated,

    -- Dates


    -- Timestamps
    jira_link_created_at,
    jira_link_updated_at

    -- Semi-structured data


from
    {{ ref('int_zendesk_support_deel__jira_links') }}
