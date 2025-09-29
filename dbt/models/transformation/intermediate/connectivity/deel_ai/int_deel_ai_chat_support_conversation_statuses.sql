-- int_deel_ai_chat_support_conversation_statuses.sql

{{
  config(
    materialized = 'table',
    schema = 'connectivity',
    tags = ['hourly']
  )
}}

with
zendesk_tickets as (  /* Zendesk tickets per conversation */

    select
        deel_ai_conversation_id,
        min(created_at) as first_ticket_created_at,
        min_by(ticket_id, created_at) as first_ticket_id,
        array_agg(ticket_id) within group (order by created_at) as ticket_ids,
        count(ticket_id) as count_of_zendesk_tickets
    from {{ ref('int_zendesk_support_deel__tickets') }}
    where
        deel_ai_conversation_id is not null
        and created_at >= '2024-08-23'  /* minumum available date */
    group by 1

),

chat_support_conversations as (

    select
        c.conversation_pk_id,
        c.conversation_content_id,
        c.conversation_id,
        c.organization_id,
        c.sunshine_conversation_id,
        c.user_category,
        c.user_email,
        c.channel,
        c.reason_for_chat,
        c.question,
        c.answer,
        c.message_type,
        c.answer_type,
        c.profile_type,
        c.worker_type,
        c.feedback_score,
        c.feedback_group,
        c.is_negative_feedback,
        c.conversation_content_rank,
        c.cost_per_query,
        c.message_created_at,
        c.conversation_initiated_at
    from {{ ref('int_deel_ai_conversation_messages') }} as c
        left join zendesk_tickets as t
            on c.conversation_id = t.deel_ai_conversation_id
    where
        c.user_type in ('SUPPORT_USER', 'DEEL_EVERYWHERE')
        or c.sunshine_conversation_id is not null
        or t.count_of_zendesk_tickets > 0 -- occasionaly the sunshine_conversation_id is not populated. In these cases we check if there are any ZD tickets linked to this conversation
),

deel_ai_root_causes as (
    select
        deel_ai_conversation_id,
        root_cause
    from {{ ref('stg_data_science_deel__deel_ai_root_cause') }}
),

root_cause_categories as (

    select
        conversation_id,
        ai_root_cause_category,
        ai_root_cause_subcategory
    from {{ ref('stg_data_science_deel__deel_ai_tagging_contextual_root_cause_ai') }}

),

ai_conversation_summary as (

    select
        conversation_id,
        issue_summary,
        issue_itemised
    from {{ ref('stg_data_science_deel__deel_ai_conversation_summary') }}

),

final as (

    select
        cs.*,
        rc.root_cause as zd_mapped_root_cause,
        root_cause_categories.ai_root_cause_category,
        root_cause_categories.ai_root_cause_subcategory,
        ai_conversation_summary.issue_summary,
        ai_conversation_summary.issue_itemised,
        tickets.ticket_ids,
        tickets.count_of_zendesk_tickets,
        tickets.first_ticket_created_at,
        tickets.first_ticket_id,

        case
        -- escalated: sunshine_conversation_id or Zendesk ticket exists, or any answer type is 'support_request_agent'
            when
                cs.sunshine_conversation_id is not null
                or tickets.count_of_zendesk_tickets > 0
                or max(case when cs.answer_type = 'support_request_agent' then 1 else 0 end) over (partition by cs.conversation_id) = 1
                then 'escalated'
            -- abandoned: last answer type is 'support_clarification'
            when
                last_value(cs.answer_type ignore nulls) over (partition by cs.conversation_id order by cs.message_created_at)
                = 'support_clarification'
                then 'abandoned'
            -- resolved: for conversations before '2024-08-23', no escalation or abandonment
            when
                cs.conversation_initiated_at::date < '2024-08-23'
                and max(case when cs.answer_type = 'support_request_agent' then 1 else 0 end) over (partition by cs.conversation_id) = 0
                and last_value(cs.answer_type ignore nulls) over (partition by cs.conversation_id order by cs.message_created_at)
                != 'support_clarification'
                then 'resolved'
            -- resolved: for conversations on or after '2024-08-23', no escalation, abandonment, and no ticket
            when
                cs.conversation_initiated_at::date >= '2024-08-23'
                and max(case when cs.answer_type = 'support_request_agent' then 1 else 0 end) over (partition by cs.conversation_id) = 0
                and last_value(cs.answer_type ignore nulls) over (partition by cs.conversation_id order by cs.message_created_at)
                != 'support_clarification'
                and tickets.deel_ai_conversation_id is null then 'resolved'
            else 'unknown'
        end as chat_support_conversation_status,

        -- conversation is escalated but no ticket is created
        coalesce(
            (
                cs.sunshine_conversation_id is not null
                or max(case when cs.answer_type = 'support_request_agent' then 1 else 0 end) over (partition by cs.conversation_id) = 1
            )
            and tickets.deel_ai_conversation_id is null
            and cs.conversation_initiated_at::date >= '2024-08-23', false
        ) as is_escalated_without_ticket,

        -- true if the first or second message is from support_request_agent
        coalesce(
            (
                first_value(cs.answer_type ignore nulls) over (partition by cs.conversation_id order by cs.message_created_at)
                = 'support_request_agent'
                or
                nth_value(cs.answer_type, 2) ignore nulls over (partition by cs.conversation_id order by cs.message_created_at)
                = 'support_request_agent'
            )
            and first_value(cs.conversation_content_rank in (1, 2) ignore nulls) over (partition by cs.conversation_id order by cs.message_created_at)
            = true, false
        ) as is_escalated_immediately,

        -- the user is directly asking for an agent (excludes AI filters)
        -- the reason for filtering by length is to avoid matching actual 
        -- questions with one of the keywords
        coalesce(
            rlike(
                last_value(cs.question ignore nulls) over (partition by cs.conversation_id order by cs.message_created_at),
                '.*(asap|age[nm]t|assistant|call|connect|contact|customer service|forward|live|human|"
                r"immediate|opera[dt]or|person|phone|rep|reach out|talk|help|speak|support|transfer|urgent|"
                r"asesor|soporte|hablar).*',
                'i'
            )
            and len(last_value(cs.question ignore nulls) over (partition by cs.conversation_id order by cs.message_created_at))
            <= 50, false
        ) as is_user_requested_agent_directly,

        coalesce(
            max(case when cs.answer_type = 'support_suggest_agent' then 1 else 0 end) over (partition by cs.conversation_id) = 1,
            false
        ) as is_support_suggested_by_ai,

        is_support_suggested_by_ai = 1
        and chat_support_conversation_status = 'escalated' as is_support_suggestion_accepted

    from chat_support_conversations as cs
        left join zendesk_tickets as tickets
            on cs.conversation_id = tickets.deel_ai_conversation_id
        left join deel_ai_root_causes as rc
            on cs.conversation_id = rc.deel_ai_conversation_id
        left join root_cause_categories
            on cs.conversation_id = root_cause_categories.conversation_id
        left join ai_conversation_summary
            on cs.conversation_id = ai_conversation_summary.conversation_id

)

select *
from final
