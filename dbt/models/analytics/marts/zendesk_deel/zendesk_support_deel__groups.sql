--zendesk_support_deel__groups.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

select

    -- IDs
    group_id,

    -- Strings
    name,
    url,
    group_category,
    group_subcategory,

    -- Numerics


    -- Booleans


    -- Dates


    -- Timestamps
    created_at,
    updated_at

    -- Semi-structured data


from
    {{ ref('stg_zendesk_support_deel__groups') }}
