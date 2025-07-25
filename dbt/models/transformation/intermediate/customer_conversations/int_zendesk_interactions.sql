-- int_zendesk_interactions.sql

{{ config(
    materialized = 'table',
    schema = 'customer_conversations',
    tags = ['daily']
) }}

with zendesk_chats as (

    select
        {{ dbt_utils.generate_surrogate_key(['h.chat_id', 'c.ticket_id', "'zendesk'"]) }} as interaction_key,
        c.ticket_id::string as conversation_key,
        'zendesk_chat' as channel,
        t.subject, -- TO-DO: Check if this is correct
        coalesce(t.ticket_linked_organization_id::string, t.deel_organization_id::string) as organization_id,
        concat(
            'Submitter Email: ', coalesce(min(t.submitter_email), ''), '\n',
            'Recipient Email: ', coalesce(min(t.recipient_email), ''), '\n',
            'Other: ', coalesce(listagg(distinct c.user_email, ', '), '')
        ) as participants,
        to_timestamp_ntz(min(c.created)) as start_at,
        to_timestamp_ntz(max(c.created)) as end_at,
        listagg(c.created || '\n' || c.user_email || ': "' || c.body || '"', '\n\n')
        within group (order by c.created) as interaction,
        'https://letsdeel.zendesk.com/agent/tickets/' || c.ticket_id::string as url,
        c.type,
        null as user_role,
        t.brand_name,
        t.via_channel,
        t.csat_answer1,
        t.csat_answer2,
        t.csat_additional_feedback
    from {{ ref('int_zendesk_support_deel__tickets_base_conversation') }} as c
        left join {{ ref('int_zendesk_support_deel__tickets') }} as t
            on c.ticket_id = t.ticket_id
        -- left join transformation.ops.int_zendesk_support_deel__root_ticket_mapping as r
        --     on c.ticket_id = r.ticket_id
        inner join {{ ref('stg_api_zendesk_support_deel__ticket_audit_event_history') }} as h
            on c.message_id = h.audit_history_key
    where
        c.is_public
        and c.type = 'chat'
        and organization_id is not null
    group by all

),

zendesk_comments as (

    select
        {{ dbt_utils.generate_surrogate_key(['c.unique_key', "'zendesk'"]) }} as interaction_key,
        c.ticket_id::string as conversation_key,
        -- r.root_ticket_id::string as conversation_key,
        'zendesk' as channel,
        t.subject,
        coalesce(t.ticket_linked_organization_id::string, t.deel_organization_id::string, t.organization_id::string) as organization_id,
        concat(
            'Submitter Email: ', t.submitter_email, '\n',
            'Recipient Email: ', t.recipient_email, '\n',
            'Other: ', c.user_email
        ) as participants,
        to_timestamp_ntz(c.created) as start_at,
        to_timestamp_ntz(c.created) as end_at,
        c.user_email || ': ' || c.body::string as interaction,
        'https://letsdeel.zendesk.com/agent/tickets/' || c.ticket_id::string as url,
        c.type,
        c.role as user_role,
        t.brand_name,
        t.via_channel,
        t.csat_answer1,
        t.csat_answer2,
        t.csat_additional_feedback
    from {{ ref('int_zendesk_support_deel__tickets_base_conversation') }} as c
        left join {{ ref('int_zendesk_support_deel__tickets') }} as t
            on c.ticket_id = t.ticket_id
    -- left join transformation.ops.int_zendesk_support_deel__root_ticket_mapping as r
    --     on c.ticket_id = r.ticket_id
    where
        c.is_public
        and c.type != 'chat'
        and organization_id is not null

),

main_union as (

    select *
    from zendesk_chats
    union all
    select *
    from zendesk_comments

),

final as (

    select
        mu.*,
        conv_tags.ai_zd_issues_summary as ai_conversation_summary,
        conv_tags.ai_zd_root_cause_category as ai_root_cause_category,
        conv_tags.ai_zd_root_cause_subcategory as ai_root_cause_subcategory,
        conv_tags.ai_zd_root_cause_summary as ai_root_cause_summary,
        conv_tags.ai_zd_root_cause_top_issues as ai_root_cause_top_issues,
        conv_tags.ai_zd_root_cause_subcategory_probability as ai_confidence_score
    from main_union as mu
        left join {{ ref('stg_data_science_deel__deel_ai_tagging_contextual_root_cause_agent') }} as conv_tags
            on mu.conversation_key::string = conv_tags.ticket_id::string

)

select *
from final
