--zendesk_support_deel__organizations_members.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

select

    -- IDs
    organization_member_id,

    -- Strings
    user_id,
    organization_id

    -- Numerics


    -- Booleans


    -- Dates


    -- Timestamps


    -- Semi-structured data


from
    {{ ref('stg_zendesk_support_deel__organizations_members') }}
