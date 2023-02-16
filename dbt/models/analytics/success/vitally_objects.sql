{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    tags = ['hourly']
  )
}}

select
    -- IDs
    vitally_object_id,
    organization_id,
    current_organization_id,
    current_csm_id,
    category_id,
    assignee_id,

    -- Strings
    current_csm_name,
    current_csm_email,
    assignee_name,
    assignee_email,
    category_name,
    type,
    vitally_link,
    title,
    description,
    project_name,
    stage,
    false_handoff_reason,
    onboarding_status,

    -- Numerics
    number_of_eors,
    health_score,
    initial_mrr,

    -- Booleans
    is_contacted_in_last_30d,
    has_responded_in_last_30d,
    has_csm_sent_in_last_30d,
    has_csm_received_in_last_30d,
    is_qbr_declined,
    is_organization_churned_vitally,

    -- Dates
    offboarding_date,
    due_date,
    completed_date,
    obm_assigned_date,
    onboarding_complete_date,

    -- Timestamps
    last_outbound_message_at,
    last_inbound_message_at,
    last_csm_message_sent_at,
    last_csm_message_received_at,
    created_at,

    -- JSON
    tags
from {{ ref('fact_vitally_objects') }}
