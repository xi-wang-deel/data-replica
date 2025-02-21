-- fact_ops_support_cases.sql

{{
  config(
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
  )
}}

with int_zendesk_support_cases as (
    select *
    from {{ ref('int_zendesk_support_deel__support_cases') }}
),

int_deel_ai_conversations as (
    select *
    from {{ ref('int_deel_ai_chat_support_conversations') }}
),

joined as (
    select
        root_ticket_id,
        deel_ai_conversation_id,
        iff(was_started_in_ai, 'ai', 'agent') as support_case_initiated_with,
        'agent' as support_case_closed_by,
        created_at,
        solved_at as closed_at,
        movements,
        escalations,
        distinct_tickets_involved as distinct_zd_tickets,
        distinct_issues_involved as distinct_jira_issues,
        last_movement_linked_id as final_linked_id,
        last_movement_to_tool as final_tool,
        last_movement_to_group as final_escalation_group,
        last_group_category as final_group_category,
        ticket_ids,
        issue_keys,
        groups_list as escalated_groups_list,
        via_channel as channel,
        root_cause_support as support_root_cause,
        product_team,
        domain,
        product_vertical,
        profile_type,
        worker_type,
        csats_submitted,
        negative_csats_submitted,
        csat_total_score,
        trt_total_business_seconds,
        trt_total_calendar_seconds,
        trt_instances,
        tpt_total_business_seconds,
        tpt_total_calendar_seconds,
        tpt_instances,
        frt_business_seconds,
        frt_calendar_seconds,
        frt_instances,
        distinct_agents,
        support_case_status

    from
        int_zendesk_support_cases

    union all

    select
        null as root_ticket_id,
        conversation_id as deel_ai_conversation_id,
        'ai' as support_case_initiated_with,
        'ai' as support_case_closed_by,
        conversation_initiated_at as created_at,
        last_message_at as closed_at,
        0 as movements,
        0 as escalations,
        0 as distinct_zd_tickets,
        0 as distinct_jira_issues,
        null as final_linked_id,
        null as final_tool,
        null as final_escalation_group,
        null as final_group_category,
        array_construct() as ticket_ids,
        array_construct() as issue_keys,
        null as escalated_groups_list,
        channel,
        reason_for_chat as support_root_cause,
        null as product_team, --when root cause for Ai chat is added, this will be filled
        null as domain, --when root cause for Ai chat is added, this will be filled
        null as product_vertical, --when root cause for Ai chat is added, this will be filled
        profile_type,
        worker_type,
        feedbacks_submitted as csats_submitted,
        negative_feedbacks_submitted as negative_csats_submitted,
        feedback_total_score as csat_total_score,
        null as trt_total_business_seconds,
        null as trt_total_calendar_seconds,
        0 as trt_instances,
        null as tpt_total_business_seconds,
        null as tpt_total_calendar_seconds,
        0 as tpt_instances,
        null as frt_business_seconds,
        null as frt_calendar_seconds,
        0 as frt_instances,
        0 as distinct_agents,
        case
            when chat_support_conversation_status = 'escalated' then 'escalated_no_zd_ticket'
            when chat_support_conversation_status = 'resolved' then 'closed_by_ai'
            when chat_support_conversation_status = 'abandoned' then 'abandoned_ai_chat'
            else chat_support_conversation_status
        end as support_case_status

    from
        int_deel_ai_conversations

    where count_zd_tickets = 0

),

final as (
    select
        -- Primary key
        {{ dbt_utils.generate_surrogate_key([
            'coalesce(joined.root_ticket_id::string, joined.deel_ai_conversation_id::string)',
            'joined.created_at'
        ]) }} as support_case_id,

        -- IDs
        joined.root_ticket_id,
        joined.deel_ai_conversation_id,

        -- Strings
        joined.support_case_initiated_with,
        joined.support_case_closed_by,
        joined.final_linked_id,
        joined.final_tool,
        joined.final_escalation_group,
        joined.final_group_category,
        joined.escalated_groups_list,
        joined.channel,
        joined.support_root_cause,
        joined.product_team,
        joined.product_vertical,
        joined.domain,
        coalesce(joined.profile_type, deel_ai.profile_type) as profile_type,
        coalesce(joined.worker_type, deel_ai.worker_type) as worker_type,
        joined.support_case_status,

        -- Numerics
        joined.movements,
        joined.escalations,
        joined.distinct_zd_tickets,
        joined.distinct_jira_issues,
        joined.csats_submitted,
        joined.negative_csats_submitted,
        joined.csat_total_score,
        joined.trt_total_business_seconds,
        joined.trt_total_calendar_seconds,
        joined.trt_instances,
        joined.tpt_total_business_seconds,
        joined.tpt_total_calendar_seconds,
        joined.tpt_instances,
        joined.frt_business_seconds,
        joined.frt_calendar_seconds,
        joined.frt_instances,
        joined.distinct_agents,
        datediff(second, joined.created_at, joined.closed_at) as time_to_close_calendar_seconds,
        {{ datediff_seconds_excluding_weekends('joined.created_at', 'joined.closed_at') }} as time_to_close_business_seconds,

        -- Timestamps
        joined.created_at,
        joined.closed_at,

        -- Semi-structured data
        joined.ticket_ids,
        joined.issue_keys

    from joined

    left join int_deel_ai_conversations as deel_ai
        on joined.root_ticket_id = deel_ai.first_ticket_id
)

select *
from final