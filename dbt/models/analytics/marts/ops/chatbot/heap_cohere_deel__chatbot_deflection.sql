-- heap_cohere_deel__chatbot_deflection.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "cohere",
    tags = ["daily"],
) }}

with importing_cte_filtered as (
    select *
    from {{ ref('int_heap_cohere_deel__chatbot_deflection_events') }}
),

rc_domain_mapping as (
    select distinct
        last_chat_load_root_cause,
        case
            when
                last_chat_load_root_cause in (
                    'eor__managing_existing_contract__payroll__payroll_adjustment__product_guidance__change_existing_adjustment_items',
                    'eor__managing_existing_contract__payroll__payroll_adjustment__status_submitted_items'
                )
                then 'Payroll Adjustments'
            when last_chat_load_root_cause = 'eor__before_the_setup__general_country_information__employee_visa_requirements' then 'EOR Mobility'
            else root_cause_domain_mapping
        end as root_cause_domain_mapping
    from
        {{ ref('int_zendesk_support_deel__root_cause_mapping') }}
    where domain_product_team_mapping is not null
    qualify row_number() over (partition by last_chat_load_root_cause order by last_root_cause_date asc) = 1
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
    coalesce(t.custom_domain, rc.root_cause_domain_mapping) as domain,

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
    left join rc_domain_mapping as rc
        on df.final_root_cause = rc.last_chat_load_root_cause
    left join {{ ref('zendesk_support_deel__users') }} as u
        on df.agent_email = u.email
where
    df.is_session_included = true
    and df.workflow_name != 'Divert to chat from webform'
