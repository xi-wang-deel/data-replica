-- cs_leaderboard_id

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
    cs_leaderboard_id,
    organization_id,
    vitally_object_id,
    category_id,

    -- Strings
    assignee_name,
    assignee_email,
    obm_manager_email,

    category_name,
    type,
    vitally_link,
    title,
    description,
    project_name,
    stage,
    false_handoff_reason,
    onboarding_status,
    handoff_tier,
    cs_customer_tier,
    leaderboard_type,

    -- Numerics
    number_of_eors,
    health_score,
    initial_mrr,

    -- Booleans
    has_csm_sent_in_last_30d,
    has_csm_received_in_last_30d,
    is_qbr_declined,
    is_organization_churned_vitally,
    is_current_assignment,
    is_onboarding_abandoned,
    is_onboarding_abandonment_addressable,

    -- Dates
    offboarding_date,
    due_date,
    completed_date,
    obm_assigned_date,
    onboarding_complete_date,
    onboarding_abandonment_date,


    -- Timestamps
    onboarding_check_list_completed_at,
    last_csm_message_sent_at,
    last_csm_message_received_at,
    created_at,

    -- JSON
    tags
from {{ ref('int_cs_leaderboard') }}
