--zendesk_support_deel__tickets_tag.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk_support',
    tags = ['zendesk_support'],
    enabled = false
) }}

select

    -- IDs
    tag.ticket_id,

    -- Strings
    tag.tag

    -- Numerics


    -- Booleans


    -- Dates


    -- Timestamps


    -- Semi-structured data


from
    {{ ref('stg_zendesk_support_deel__tickets_tag') }} as tag
