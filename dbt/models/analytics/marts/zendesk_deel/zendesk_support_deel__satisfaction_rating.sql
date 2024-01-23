--zendesk_support_deel__satisfaction_rating.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

select

    -- IDs
    assignee_id,
    requester_id,
    ticket_id,

    -- Strings
    agent_scored,
    comment,

    -- Numerics
    score,

    -- Booleans


    -- Dates


    -- Timestamps
    created_at

    -- Semi-structured data


from
    {{ ref('int_zendesk_support_deel__satisfaction_rating') }}
