--zendesk_support_deel__calls_metrics.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

select

    -- IDs
    c.call_metric_id,
    c.ticket_id,
    c.agent_id,

    -- Strings
    c.direction,
    c.completion_status,
    c.call_recording_consent,
    c.agent_name,
    c.agent_support_team_lead,
    c.agent_pod_affiliation,
    c.call_category_type,

    -- Numerics
    c.duration,
    c.wait_time,
    c.hold_time,
    c.talk_time,
    c.time_to_answer,
    c.wrap_up_time,
    c.consultation_time,
    c.phone_number,
    c.agent_age,

    -- Booleans


    -- Dates


    -- Timestamps
    c.created_at,
    c.updated_at

    -- Semi-structured data


from
    {{ ref('int_zendesk_support_deel__calls_metrics') }} as c
