-- int_deel_ai_chat_support_conversations.sql

{{
  config(
    materialized = 'table',
    schema = 'connectivity',
    tags = ['hourly']
  )
}}

with chat_support_conversations_statuses as (
    select *
    from {{ ref('int_deel_ai_chat_support_conversation_statuses') }}
),

root_cause_mapping as (
    select *
    from {{ ref('stg_zendesk_support_deel__root_causes_custom_object_mapping_legacy') }}
),

stg_deel_ai_aisats as (
    select *
    from {{ ref('stg_data_science_deel__ai_sat_score_deel_ai') }}
),

field_option as ( -- TODO: remove this mapping from here and create an int model instead
    select fo.*
    from {{ ref('stg_zendesk_support_deel__tickets_field_option') }} as fo
    where
        fo.value like '%_product_team'
        or fo.value like '%_domain'
),

domain_product_team_matching as (
    select
        rc.root_cause_raw_name,
        rc.root_cause_display_name,
        domain.name as domain_label,
        product_team.name as product_team_label,
        rc.product_vertical_label

    from
        root_cause_mapping as rc
        left join field_option as domain
            on rc.formatted_domain = lower(domain.name)
        left join field_option as product_team
            on rc.formatted_product_team = lower(product_team.name)
    group by all
),

aggregates as (

    select
        conversation_id,
        sunshine_conversation_id,
        organization_id,
        first_ticket_id,
        chat_support_conversation_status,
        profile_type,
        worker_type,
        user_email,
        channel,
        zd_mapped_root_cause,
        reason_for_chat,
        ai_root_cause_category,
        ai_root_cause_subcategory,
        issue_summary,
        issue_itemised,
        coalesce(count_of_zendesk_tickets, 0) as count_zd_tickets,
        sum(feedback_score) as feedback_total_score,
        count(feedback_group) as feedbacks_submitted,
        count(case when is_negative_feedback then 1 end) as negative_feedbacks_submitted,
        is_escalated_without_ticket,
        is_escalated_immediately,
        is_support_suggested_by_ai,
        is_support_suggestion_accepted,
        first_ticket_created_at,
        conversation_initiated_at,
        max(message_created_at) as last_message_at,
        sum(cost_per_query) as conversation_ai_cost_usd,
        count(distinct conversation_pk_id) as messages,
        ticket_ids,
        datediff('second', conversation_initiated_at, last_message_at) as chat_length_calendar_seconds,
        min_by(question, message_created_at) as first_message,
        length(min_by(question, message_created_at)) as length_first_message

    from chat_support_conversations_statuses

    group by all
),

final as (
    select

        -- IDs
        a.conversation_id,
        a.sunshine_conversation_id,
        a.first_ticket_id,
        a.organization_id,

        -- Strings
        a.chat_support_conversation_status,
        a.profile_type,
        a.worker_type,
        a.user_email,
        a.channel,
        a.reason_for_chat,
        a.zd_mapped_root_cause,
        a.ai_root_cause_category,
        a.ai_root_cause_subcategory,
        a.issue_summary,
        a.issue_itemised,
        rc.domain_label,
        rc.product_team_label,
        rc.product_vertical_label,

        -- Numerics
        a.count_zd_tickets,
        a.feedback_total_score,
        a.feedbacks_submitted,
        a.negative_feedbacks_submitted,
        a.chat_length_calendar_seconds,
        a.conversation_ai_cost_usd,
        a.messages,
        aisat.final_sat_score as aisat_score,
        a.first_message,
        a.length_first_message,

        -- Booleans
        a.is_escalated_without_ticket,
        a.is_escalated_immediately,
        a.is_support_suggested_by_ai,
        a.is_support_suggestion_accepted,

        -- Timestamps
        a.first_ticket_created_at,
        a.conversation_initiated_at,
        a.last_message_at,
        aisat.sat_score_created_at as aisat_created_at,

        -- Semi structured
        a.ticket_ids

    from aggregates as a

        left join domain_product_team_matching as rc
            on a.zd_mapped_root_cause = rc.root_cause_raw_name

        left join stg_deel_ai_aisats as aisat
            on a.conversation_id = aisat.deel_ai_conversation_id
)

select *
from final
