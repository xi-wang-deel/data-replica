--zendesk_support_deel__groups_members.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

select

    -- IDs
    group_member_id,
    group_id,
    user_id,

    -- Strings


    -- Numerics


    -- Booleans
    is_support_agent

    -- Dates


    -- Timestamps


    -- Semi-structured data


from
    {{ ref('stg_zendesk_support_deel__groups_members') }}
where _fivetran_deleted = false
