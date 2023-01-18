{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    tags = ['hourly']
  )
}}

select
    vitally_object_id,
    organization_id,
    current_organization_id,
    current_csm_id,
    current_csm_name,
    current_csm_email,
    category_id,
    assignee_id,
    assignee_name,
    assignee_email,
    category_name,
    type,
    vitally_link,
    title,
    description,
    tags,
    project_name,
    stage,
    number_of_eors,
    offboarding_date,
    health_score,
    is_contacted_in_last_30d,
    has_responded_in_last_30d,
    is_qbr_declined,
    is_organization_churned_vitally,
    due_date,
    completed_date,
    last_outbound_message_at,
    last_inbound_message_at,
    created_at
from {{ ref('fact_vitally_objects') }}
