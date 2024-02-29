--zendesk_support_deel__tickets_status_duration.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

select

    -- IDs
    ticket_id,

    -- Strings


    -- Numerics
    -- general metrics
    closed_status_duration_hours,
    solved_status_duration_hours,
    hold_status_duration_hours,
    open_status_duration_hours,
    pending_status_duration_hours,
    new_status_duration_hours,
    partial_inbetween_solved_status_duration_hours,
    open_status_duration_hours_before_first_escalation,
    -- metrics only for EX team
    ex_closed_status_duration_hours,
    ex_solved_status_duration_hours,
    ex_hold_status_duration_hours,
    ex_open_status_duration_hours,
    ex_pending_status_duration_hours,
    ex_new_status_duration_hours

    -- Booleans


    -- Dates


    -- Timestamps


    -- Semi-structured data


from
    {{ ref('int_zendesk_support_deel__tickets_status_duration') }}
