--stg_playvox_deel__evaluations.sql

{{ config(
    materialized = 'view',
    schema = 'playvox',
    tags = ['playvox'],
    unique_key = 'distinct_key_column',
    enabled = false
) }}

select
    --Primary Key
    distinct_key_column,

    -- IDs
    evaluation_id,
    zendesk_ticket_id,
    jira_issue_key_id,
    workload_id,
    monitor_id,
    agent_id,
    team_leader_id,
    site_id,
    team_id,
    scorecard_id,
    interaction_id,

    -- Strings
    event_subtype,
    status,
    schedule_date,
    regexp_replace(regexp_replace(regexp_replace(feedback, '<[^>]*>', ''), '&nbsp;', ''), '&#39;', '´') as feedback,
    event_type,
    type,
    agent_agree,
    reference,
    platform,

    -- Numerics
    score_avg,
    total_errors,
    score,
    sequence,

    -- Booleans
    migrated,
    passed,

    -- Dates
    -- Timestamps
    date_created,
    evaluation_time,
    created_at,
    updated_at,
    db_updated_at,

    -- Semi-structured data
    calibration_id,
    collaborator_ids,
    subscriber_ids,
    rules_applied,
    attachments,
    sections,
    comments

from
    {{ ref('playvox_api__evaluations') }}
