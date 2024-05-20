--zendesk_support_deel__organizations.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

select

    -- IDs
    organization_id,
    external_id,
    group_id,

    -- Strings
    details,
    name,
    notes,
    url,

    -- Numerics


    -- Booleans
    is_shared_comments,
    is_shared_tickets,

    -- Dates


    -- Timestamps
    created_at,
    updated_at

    -- Semi-structured data


from
    {{ ref('stg_zendesk_support_deel__organizations') }}
