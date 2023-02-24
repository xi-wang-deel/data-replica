{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "cohere",
    tags = ["hourly"],
) }}


select
    -- IDs
    df._session_id,
    df.zendesk_ticket_id,

    -- Strings
    df.enduser_profile_type,
    df.workflow_name,
    coalesce(df.final_root_cause, t.custom_root_cause_support) as root_cause,
    df.agent_email,
    u.pod_affiliation as agent_pod,
    coalesce(df.domain, t.custom_domain) as domain,

    -- Numerics


    -- Booleans
    df.is_deflected,

    -- Dates


    -- Timestamps
    df.created_at

from
    {{ ref('int_heap_cohere_deel__chatbot_deflection_events') }} as df
left join {{ ref('zendesk_support_deel__tickets') }} as t
    on t.ticket_id = df.zendesk_ticket_id
left join {{ ref('zendesk_support_deel__users') }} as u
    on u.email = df.agent_email






