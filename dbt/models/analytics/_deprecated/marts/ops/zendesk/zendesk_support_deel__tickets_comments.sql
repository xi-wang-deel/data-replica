--zendesk_support_deel__tickets_comments.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk_support',
    tags = ['zendesk_support'],
    enabled = false
) }}

select

    -- IDs
    tc.comment_id,
    tc.ticket_id,
    tc.user_id,

    -- Strings
    tc.body,
    tc.via_channel,
    tc.comment_author_role,

    -- Numerics


    -- Booleans
    tc.is_facebook_comment,
    tc.is_public,
    tc.is_tweet,
    tc.is_voice_comment,
    tc.is_deel_agent,
    tc.is_employee_experience,
    tc.is_customer_support,
    tc.is_payroll,

    -- Dates


    -- Timestamps
    tc.created

    -- Semi-structured data


from
    {{ ref('int_zendesk_support_deel__tickets_comments') }} as tc
