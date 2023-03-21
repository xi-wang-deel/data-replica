{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "cohere",
    tags = ["hourly"],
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
    df.workflow_name,
    coalesce(df.final_root_cause, t.custom_root_cause_support) as root_cause,
    df.agent_email,
    u.pod_affiliation as agent_pod,
    df.user_email,
    coalesce(df.domain, t.custom_domain) as domain,

    -- Numerics


    -- Booleans
    df.is_deflected,
    df.is_session_included,
    df.is_deel_custom_self_served,
    df.is_deel_custom_neglected,
    df.is_deel_custom_not_started,
    df.is_deel_custom_unmatched,
    df.is_deel_custom_contact_an_agent,

    -- Dates


    -- Timestamps
    df.created_at

from
    importing_cte_filtered as df
left join {{ ref('zendesk_support_deel__tickets') }} as t
    on t.ticket_id = df.zendesk_ticket_id
left join {{ ref('zendesk_support_deel__users') }} as u
    on u.email = df.agent_email







