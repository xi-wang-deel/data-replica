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
        zd.root_ticket_id,
        zd.deel_ai_conversation_id,
        zd.organization_id,
        zd.employee_contract_id,
        zd.payroll_event_id,
        -- TODO: fix the below on the connectivity model to capture missing conversation_id in some ZD tickets
        iff(zd.was_started_in_ai, 'AI', 'agent') as support_case_initiated_with, --hotfix to cover missing email cases from the connectivity model where deel_ai_conversation_id is missing in the ZD ticket
        'agent' as support_case_closed_by,
        zd.created_at,
        zd.solved_at as closed_at,
        zd.solved_excl_pf_issues_at as agent_support_closed_at,
        zd.agent_support_started_at,
        zd.ai_support_closed_at,
        zd.ai_support_started_at,
        zd.movements,
        zd.escalations,
        zd.follow_ups,
        zd.follow_ups_by_end_user,
        zd.transfers,
        zd.ih_requests,
        zd.reopenings_by_end_user,
        zd.openings_from_hold,
        zd.distinct_tickets_involved as distinct_zd_tickets,
        zd.distinct_issues_involved as distinct_jira_issues,
        zd.distinct_wb_tasks_involved as distinct_wb_tasks,
        zd.last_movement_linked_id as final_linked_id,
        zd.last_movement_to_tool as final_tool,
        zd.last_movement_to_group as final_escalation_group,
        zd.last_group_category as final_group_category,
        zd.initial_group_category,
        zd.ticket_ids,
        zd.issue_keys,
        zd.groups_list as escalated_groups_list,
        coalesce('deel_ai_' || replace(deel_ai.channel, ' ', '_'), 'zendesk_' || zd.via_channel) as channel,
        'zendesk_' || coalesce(zd.via_channel_category, 'other') as channel_category,
        zd.root_cause_support as support_root_cause,
        zd.product_team,
        zd.domain,
        zd.product_vertical,
        coalesce(zd.profile_type, deel_ai.profile_type) as profile_type,
        coalesce(zd.worker_type, deel_ai.worker_type) as worker_type,
        zd.requester_email,
        zd.csats_submitted as zd_csats_submitted,
        zd.negative_csats_submitted as negative_zd_csats_submitted,
        zd.csat_total_score as zd_csat_total_score,
        zd.agent_aisats_submitted as agent_aisats_submitted,
        zd.negative_agent_aisats_submitted as negative_agent_aisats_submitted,
        zd.agent_aisat_total_score as agent_aisat_total_score,
        zd.ai_aisats_submitted as ai_aisats_submitted,
        zd.negative_ai_aisats_submitted as negative_ai_aisats_submitted,
        zd.ai_aisat_total_score as ai_aisat_total_score,
        zd.aisats_submitted,
        zd.negative_aisats_submitted,
        zd.aisat_total_score,
        deel_ai.feedbacks_submitted as deel_ai_csats_submitted,
        deel_ai.negative_feedbacks_submitted as negative_deel_ai_csats_submitted,
        deel_ai.feedback_total_score as deel_ai_csat_total_score,
        zd.processing_time_business_seconds as tpt_business_seconds,
        zd.processing_time_calendar_seconds as tpt_calendar_seconds,
        zd.first_reply_time_business_seconds as frt_business_seconds,
        zd.first_reply_time_calendar_seconds as frt_calendar_seconds,
        zd.total_next_reply_time_business_seconds as total_nrt_business_seconds,
        zd.total_next_reply_time_calendar_seconds as total_nrt_calendar_seconds,
        zd.pending_calendar_seconds,
        zd.pending_business_seconds,
        zd.next_reply_time_instances as nrt_instances,
        zd.distinct_agents,
        zd.distinct_agents_root_ticket,
        zd.distinct_agents_escalated_tickets,
        zd.support_case_status,
        zd.case_type,
        zd.escalated_to_zd_at,
        zd.conversation_ai_cost_usd,
        zd.is_outbound,
        zd.ai_ticket_issue_summary,
        zd.ai_ticket_issue_itemised,
        -- the below root causes are not currently available for non AI handled chats
        coalesce(deel_ai.ai_root_cause_category, null) as ai_root_cause_category,
        coalesce(deel_ai.ai_root_cause_subcategory, null) as ai_root_cause_subcategory,
        zd.number_of_public_comments as zd_number_of_public_comments,
        zd.number_of_agent_public_comments as zd_number_of_agent_public_comments,
        zd.number_of_requester_public_comments as zd_number_of_requester_public_comments,
        zd.number_of_internal_comments as zd_number_of_internal_comments,
        zd.number_of_agent_internal_comments as zd_number_of_agent_internal_comments,
        zd.number_of_requester_internal_comments as zd_number_of_requester_internal_comments,
        zd.jira_number_of_agent_internal_comments,
        deel_ai.messages as ai_number_of_requestor_public_comments,
        zd.first_ticket_comment as first_requester_public_comment,
        zd.length_first_ticket_comment as length_first_requester_public_comment,
        zd.is_linked_in_deel_inbox,
        zd.requester_profile_type_count,
        zd.requester_profile_type_logic,
        zd.requester_profile_source
    from
        int_zendesk_support_cases as zd

        left join int_deel_ai_conversations as deel_ai
            on zd.root_ticket_id = deel_ai.first_ticket_id

    union all

    select
        null as root_ticket_id,
        conversation_id as deel_ai_conversation_id,
        organization_id,
        null as employee_contract_id,
        null as payroll_event_id,
        'AI' as support_case_initiated_with,
        'AI' as support_case_closed_by,
        conversation_initiated_at as created_at,
        last_message_at as closed_at,
        null as agent_support_closed_at,
        null as agent_support_started_at,
        closed_at as ai_support_closed_at,
        created_at as ai_support_started_at,
        null as movements,
        null as escalations,
        null as follow_ups,
        null as follow_ups_by_end_user,
        null as transfers,
        null as ih_requests,
        null as reopenings_by_end_user,
        null as openings_from_hold,
        null as distinct_zd_tickets,
        null as distinct_jira_issues,
        null as distinct_wb_tasks,
        null as final_linked_id,
        null as final_tool,
        null as final_escalation_group,
        null as final_group_category,
        null as initial_group_category,
        array_construct() as ticket_ids,
        array_construct() as issue_keys,
        null as escalated_groups_list,
        'deel_ai_' || replace(channel, ' ', '_') as channel,
        'deel_ai' as channel_category,
        zd_mapped_root_cause as support_root_cause,
        product_team_label as product_team,
        domain_label as domain, --when root cause for Ai chat is added, this will be filled
        product_vertical_label as product_vertical, --when root cause for Ai chat is added, this will be filled
        profile_type,
        worker_type,
        user_email as requester_email,
        null as zd_csats_submitted,
        null as negative_zd_csats_submitted,
        null as zd_csat_total_score,
        null as agent_aisats_submitted,
        null as negative_agent_aisats_submitted,
        null as agent_aisat_total_score,
        iff(aisat_score is not null, 1, 0) as ai_aisats_submitted,
        iff(aisat_score < 3, 1, 0) as negative_ai_aisats_submitted,
        aisat_score as ai_aisat_total_score,
        ai_aisats_submitted as aisats_submitted,
        negative_ai_aisats_submitted as negative_aisats_submitted,
        aisat_score as aisat_total_score,
        feedbacks_submitted as deel_ai_csats_submitted,
        negative_feedbacks_submitted as negative_deel_ai_csats_submitted,
        feedback_total_score as deel_ai_csat_total_score,
        null as tpt_business_seconds,
        null as tpt_calendar_seconds,
        null as frt_business_seconds,
        null as frt_calendar_seconds,
        null as total_nrt_business_seconds,
        null as total_nrt_calendar_seconds,
        null as pending_calendar_seconds,
        null as pending_business_seconds,
        null as nrt_instances,
        null as distinct_agents,
        null as distinct_agents_root_ticket,
        null as distinct_agents_escalated_tickets,
        case
            when chat_support_conversation_status = 'escalated' then 'escalated_no_zd_ticket'
            when chat_support_conversation_status = 'resolved' then 'closed_by_ai'
            when chat_support_conversation_status = 'abandoned' then 'abandoned_ai_chat'
            else chat_support_conversation_status
        end as support_case_status,
        null as case_type,
        null as escalated_to_zd_at,
        conversation_ai_cost_usd,
        false as is_outbound,
        issue_summary as ai_ticket_issue_summary,
        issue_itemised as ai_ticket_issue_itemised,
        ai_root_cause_category,
        ai_root_cause_subcategory,
        null as zd_number_of_public_comments,
        null as zd_number_of_agent_public_comments,
        null as zd_number_of_requester_public_comments,
        null as zd_number_of_internal_comments,
        null as zd_number_of_agent_internal_comments,
        null as zd_number_of_requester_internal_comments,
        null as jira_number_of_agent_internal_comments,
        messages as ai_number_of_requestor_public_comments,
        first_message as first_requester_public_comment,
        length_first_message as length_first_requester_public_comment,
        true as is_linked_in_deel_inbox,
        1 as requester_profile_type_count,
        'deel_inbox' as requester_profile_type_logic,
        'deel_inbox' as requester_profile_source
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
        cast(joined.deel_ai_conversation_id as integer) as deel_ai_conversation_id,
        cast(joined.organization_id as integer) as organization_id,
        joined.employee_contract_id,
        joined.payroll_event_id,

        -- Strings
        joined.support_case_initiated_with,
        joined.support_case_closed_by,
        joined.final_linked_id,
        joined.final_tool,
        joined.final_escalation_group,
        joined.final_group_category,
        joined.initial_group_category,
        joined.escalated_groups_list,
        joined.channel,
        joined.channel_category,
        joined.support_root_cause,
        joined.product_team,
        joined.product_vertical,
        joined.domain,
        nullif(joined.profile_type, 'unknown') as profile_type,
        nullif(joined.worker_type, 'unknown') as worker_type,
        joined.requester_email,
        joined.support_case_status,
        joined.case_type,
        joined.ai_ticket_issue_summary,
        joined.ai_ticket_issue_itemised,
        joined.ai_root_cause_category,
        joined.ai_root_cause_subcategory,
        joined.requester_profile_source,

        -- Numerics
        joined.movements,
        joined.escalations,
        joined.follow_ups,
        joined.follow_ups_by_end_user,
        joined.transfers,
        joined.ih_requests,
        joined.reopenings_by_end_user,
        joined.openings_from_hold,
        joined.distinct_zd_tickets,
        joined.distinct_jira_issues,
        joined.distinct_wb_tasks,
        joined.zd_csats_submitted,
        joined.negative_zd_csats_submitted,
        joined.zd_csat_total_score,
        joined.agent_aisats_submitted,
        joined.negative_agent_aisats_submitted,
        joined.agent_aisat_total_score,
        joined.ai_aisats_submitted,
        joined.negative_ai_aisats_submitted,
        joined.ai_aisat_total_score,
        joined.aisats_submitted,
        joined.negative_aisats_submitted,
        joined.aisat_total_score,
        coalesce(joined.deel_ai_csats_submitted, 0) as deel_ai_csats_submitted,
        coalesce(joined.negative_deel_ai_csats_submitted, 0) as negative_deel_ai_csats_submitted,
        joined.deel_ai_csat_total_score,
        joined.tpt_business_seconds,
        joined.tpt_calendar_seconds,
        joined.frt_business_seconds,
        joined.frt_calendar_seconds,
        joined.total_nrt_business_seconds,
        joined.total_nrt_calendar_seconds,
        joined.pending_calendar_seconds,
        joined.pending_business_seconds,
        joined.nrt_instances,
        datediff(second, joined.created_at, joined.closed_at) as time_to_close_calendar_seconds,
        {{ datediff_seconds_excluding_weekends('joined.created_at', 'joined.closed_at') }} as time_to_close_business_seconds,
        datediff(second, joined.agent_support_started_at, joined.agent_support_closed_at) as agent_time_to_close_calendar_seconds,
        {{ datediff_seconds_excluding_weekends('joined.agent_support_started_at', 'joined.agent_support_closed_at') }}
            as agent_time_to_close_business_seconds,
        datediff(second, joined.ai_support_started_at, joined.ai_support_closed_at) as ai_time_to_close_calendar_seconds,
        {{ datediff_seconds_excluding_weekends('joined.ai_support_started_at', 'joined.ai_support_closed_at') }}
            as ai_time_to_close_business_seconds,
        joined.distinct_agents,
        joined.distinct_agents_root_ticket,
        joined.distinct_agents_escalated_tickets,
        joined.conversation_ai_cost_usd,
        joined.zd_number_of_public_comments,
        joined.zd_number_of_agent_public_comments,
        joined.zd_number_of_requester_public_comments,
        joined.zd_number_of_internal_comments,
        joined.zd_number_of_agent_internal_comments,
        joined.zd_number_of_requester_internal_comments,
        joined.jira_number_of_agent_internal_comments,
        joined.ai_number_of_requestor_public_comments,
        joined.first_requester_public_comment,
        joined.length_first_requester_public_comment,
        count(*) over (partition by joined.requester_email order by cast(joined.created_at as timestamp_ntz) range between interval '30 days' preceding and current row) as requester_contact_number_rolling_30d,
        joined.requester_profile_type_count,

        -- Timestamps
        joined.created_at,
        joined.closed_at,
        joined.agent_support_started_at,
        joined.agent_support_closed_at,
        joined.ai_support_started_at,
        joined.ai_support_closed_at,
        joined.escalated_to_zd_at as escalated_to_agent_at,
        lag(joined.created_at) over (partition by joined.requester_email order by joined.created_at) as requester_previous_support_case_created_at,

        -- Booleans
        joined.is_outbound,
        joined.is_linked_in_deel_inbox,
        coalesce(datediff(minute, requester_previous_support_case_created_at, joined.created_at) < 1, false) as is_likely_duplicate_case_from_requester,

        -- Semi-structured data
        joined.ticket_ids,
        joined.issue_keys

    from joined
)

select *
from final
