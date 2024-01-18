--zendesk_support_deel__tickets_escalations.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

select

    -- IDs
    e.ticket_id,

    -- Strings


    -- Numerics


    -- Booleans


    -- Dates


    -- Timestamps
    e.escalated_to_ex_at,
    e.first_ex_comment_created,
    e.first_ex_comment_body,
    e.first_ex_comment_signature,
    e.first_ex_comment_email,
    e.count_comments_from_ex,
    e.last_comment_created

    -- Semi-structured data


from
    {{ ref('int_zendesk_support_deel__tickets_escalations') }} as e
