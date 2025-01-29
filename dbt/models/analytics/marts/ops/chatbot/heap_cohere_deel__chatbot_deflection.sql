-- heap_cohere_deel__chatbot_deflection.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    tags = ["daily"],
) }}

with importing_cte_filtered as (
    select *
    from {{ ref('int_heap_cohere_deel__chatbot_deflection_events') }}
)

select
    -- IDs
    df._session_id,
    df.zendesk_ticket_id,

    -- Strings
    df.enduser_profile_type,
    df.workflow_name as last_workflow_name,
    df.final_root_cause as last_root_cause_in_workflow,
    t.custom_root_cause_support as zd_ticket_root_cause,
    coalesce(df.final_root_cause, t.custom_root_cause_support) as root_cause_merged,
    df.agent_email,
    u.pod_affiliation as agent_pod,
    df.user_email,
    t.custom_domain as domain,

    -- Numerics


    -- Booleans
    df.is_deflected, --cohere logic
    df.is_session_included, --cohere logic
    df.session_category, --deel logic

    -- Dates


    -- Timestamps
    df.created_at

from
    importing_cte_filtered as df
    left join {{ ref('zendesk_support_deel__tickets') }} as t
        on df.zendesk_ticket_id = t.ticket_id
    left join {{ ref('zendesk_support_deel__users') }} as u
        on df.agent_email = u.email
where
    df.is_session_included = true
    and df.workflow_name != 'Divert to chat from webform'
