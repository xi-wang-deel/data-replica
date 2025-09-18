-- int_heap_cohere_deel__chatbot_deflection_events.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['daily'],
    enabled = false
) }}

with chatbot_events as (
    select *
    from {{ ref('stg_heap_cohere_deel__chatbot_events') }}
    where try_cast(_user_id as int) is not null -- HOTFIX: On 2023-09-07 (YYYY-DD-MM), a user value led to a pipeline error : user_id = 'ssa9LnArfxRW9n8unw-uz'
),

events as (
    select
        _session_id as _session_id,
        listagg(distinct event_action, ',, ') within group (order by event_action) as session_events,
        listagg(distinct workflow_name, ',, ') within group (order by workflow_name) as distinct_workflow_name_events,
        listagg(workflow_name, ',, ') within group (order by created_at asc) as workflow_name_events,
        listagg(root_cause, ',, ') within group (order by created_at asc) as root_cause_events,
        listagg(iff(regexp_replace(workflow_name, '__', '**') ilike '%**%', regexp_replace(workflow_name, '__', '**'), null), ',, ') within group (
            order by created_at asc
        ) as workflow_with_root_cause_name_events,
        listagg(agent_email, ',, ') within group (order by created_at asc) as agent_email_events,
        max(enduser_profile_type) as enduser_profile_type,
        max(_user_id) as _user_id

    from
        chatbot_events
    where channel = 'Chat'
    group by 1
),

aggregated_events as (
    select
        b._session_id,
        b.session_events,
        b.distinct_workflow_name_events,
        b.workflow_name_events,
        b.enduser_profile_type,
        b._user_id,
        iff(b.session_events ilike '%Handover%' or b.session_events ilike '%Survey%' or b.workflow_name_events ilike '%Contact Agent%', false, true)
            as is_deflected,
        iff(split_part(b.workflow_name_events, ',, ', -1) = '', null, split_part(b.workflow_name_events, ',, ', -1)) as workflow_name,
        iff(split_part(b.root_cause_events, ',, ', -1) = '', null, split_part(b.root_cause_events, ',, ', -1)) as root_cause,
        iff(split_part(b.workflow_with_root_cause_name_events, ',, ', -1) = '', null, split_part(b.workflow_with_root_cause_name_events, ',, ', -1))
            as root_cause_in_workflow,
        iff(split_part(b.agent_email_events, ',, ', -1) = '', null, split_part(b.agent_email_events, ',, ', -1)) as agent_email,
        min(e.created_at) as created_at,
        min(e.zendesk_ticket_id) as zendesk_ticket_id

    from
        events as b
        left join chatbot_events as e
            on b._session_id = e._session_id
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11
),

cte_to_include_deel_custom_logic_in_all_events as (
    select
        _session_id,
        session_events,
        enduser_profile_type,
        _user_id,
        is_deflected,
        workflow_name,
        replace(coalesce(root_cause, root_cause_in_workflow), '**', '__') as merged_root_cause,
        agent_email,
        created_at,
        zendesk_ticket_id,
        regexp_replace(workflow_name, '__', '**') as workflow_name_2,
        case
            when
                is_deflected = true and (workflow_name_2 in ('Positive review', 'SVB', 'Visit help center') or workflow_name_2 ilike '%**%')
                then 'Self-Served'
            when
                workflow_name_2 not ilike '%**%'
                and workflow_name_2 not in (
                    'Greeting',
                    'Salutations',
                    'KB Lookup',
                    'Need detail',
                    'Unknown Question',
                    'Contact Agent',
                    'Phone Support',
                    'Positive review',
                    'SVB',
                    'Visit help center',
                    'Negative review',
                    'Empty',
                    'CSAT Test (CX)'
                )
                then 'Neglected'
            when workflow_name_2 in ('Greeting', 'Salutations') then 'Not Started'
            when
                workflow_name_2 in ('KB Lookup', 'Need detail', 'Unknown Question')
                or (workflow_name_2 = 'Contact Agent' and merged_root_cause is null)
                then 'Unmatched'
            when
                (workflow_name_2 in ('Contact Agent', 'Phone Support') and merged_root_cause is not null or (workflow_name_2 = 'Negative review'))
                then 'Contact an Agent'
            when workflow_name_2 = 'Empty' then 'Empty'
            when workflow_name_2 = 'CSAT Test (CX)' then 'Test'
            else 'Undefined - Other'
        end as session_category
    from
        aggregated_events
),

filter_to_exclude_sessions_cohere_logic as (
    select
        _session_id,
        lead(created_at) over (partition by _user_id order by created_at asc) as following_user_session_created_at,
        lead(is_deflected) over (partition by _user_id order by created_at asc) as following_user_session_is_deflected,
        datediff('minute', created_at, following_user_session_created_at) as time_between_sessions,
        rank() over (partition by _user_id order by created_at asc) as rank,
        iff(time_between_sessions < 60 and following_user_session_is_deflected = false and is_deflected = true, false, true) as is_session_included
    from
        aggregated_events
    where distinct_workflow_name_events != 'Greeting'
),

root_cause_filtering as (
    select
        de._session_id,
        de.enduser_profile_type,
        de._user_id,
        iff(de.is_deflected = true and de.zendesk_ticket_id is null, true, false) as is_deflected,
        de.workflow_name,
        iff(regexp_replace(de.merged_root_cause, '__', '*') like '%*%', de.merged_root_cause, null) as final_root_cause,
        de.agent_email,
        de.created_at,
        de.zendesk_ticket_id,
        de.session_category,
        co.following_user_session_created_at,
        co.following_user_session_is_deflected,
        co.time_between_sessions,
        co.rank,
        coalesce(co.is_session_included, iff(lower(de.session_events) not like '%query%' and de.workflow_name = 'Greeting', false, true), true)
            as is_session_included

    from cte_to_include_deel_custom_logic_in_all_events as de
        left join filter_to_exclude_sessions_cohere_logic as co
            on de._session_id = co._session_id
    where de._session_id is not null
)

select
    -- IDs
    r._session_id,
    r.zendesk_ticket_id,
    r._user_id,

    -- Strings
    r.enduser_profile_type,
    r.workflow_name,
    r.final_root_cause,
    r.session_category, ---deel custom logic
    r.agent_email,
    p.email as user_email,

    -- Numerics


    -- Booleans
    r.is_deflected, --cohere logic
    r.following_user_session_created_at,
    r.following_user_session_is_deflected,
    r.time_between_sessions,
    r.rank,
    r.is_session_included, --cohere logic

    -- Dates


    -- Timestamps
    r.created_at

from
    root_cause_filtering as r
    left join {{ ref('dim_profile') }} as p
        on r._user_id = p.profile_id
