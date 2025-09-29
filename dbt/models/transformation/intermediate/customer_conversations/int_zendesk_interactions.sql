-- int_zendesk_interactions.sql

{{ config(
    materialized = 'table',
    schema = 'customer_conversations',
    tags = ['daily']
) }}

with zendesk_chats_base as (

    select
        {{ dbt_utils.generate_surrogate_key(['h.chat_id', 'c.ticket_id', "'zendesk'"]) }} as interaction_key,
        c.ticket_id::string as conversation_key,
        'zendesk_chat' as channel,
        t.subject, -- TO-DO: Check if this is correct
        coalesce(t.ticket_linked_organization_id::string, t.deel_organization_id::string) as organization_id,
        'https://letsdeel.zendesk.com/agent/tickets/' || c.ticket_id::string as url,
        c.type,
        null as user_role,
        t.brand_name,
        t.via_channel,
        t.csat_answer1,
        t.csat_answer2,
        t.csat_additional_feedback,
        c.created,
        t.submitter_email,
        t.recipient_email,
        c.user_email,
        c.body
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

zendesk_chats as (

    select
        b.interaction_key,
        b.conversation_key,
        b.channel,
        b.subject,
        b.organization_id,
        b.url,
        b.type,
        b.user_role,
        b.brand_name,
        b.via_channel,
        b.csat_answer1,
        b.csat_answer2,
        b.csat_additional_feedback,
        concat(
            'Submitter Email: ', coalesce(min(b.submitter_email), ''), '\n',
            'Recipient Email: ', coalesce(min(b.recipient_email), ''), '\n',
            'Other: ', coalesce(listagg(distinct b.user_email, ', '), '')
        ) as participants,
        array_distinct(array_flatten([[min(b.submitter_email)], [min(b.recipient_email)], array_agg(distinct b.user_email)])) as participants_array,
        min(b.user_email) as sender_email,
        min_by(epm.profile_id, b.user_email)::string as sender_profile_id,
        to_timestamp_ntz(min(b.created)) as start_at,
        to_timestamp_ntz(max(b.created)) as end_at,
        listagg(b.created || '\n' || b.user_email || ': "' || b.body || '"', '\n\n')
        within group (order by b.created) as interaction
    from zendesk_chats_base as b
        left join {{ ref('int_email_profile_mapping') }} as epm
            on b.user_email = epm.email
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
        array_distinct([t.submitter_email, t.recipient_email, c.user_email]) as participants_array,
        c.user_email as sender_email,
        max_by(epm.profile_id, epm.created_at)::string as sender_profile_id,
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
        left join {{ ref('int_email_profile_mapping') }} as epm
            on c.user_email = epm.email
    -- left join transformation.ops.int_zendesk_support_deel__root_ticket_mapping as r
    --     on c.ticket_id = r.ticket_id
    where
        c.is_public
        and c.type != 'chat'
        and organization_id is not null
        and t.all_tags_aggregated not like '%slack_2way_enabled%'
        and t.all_tags_aggregated not like '%client_node_slack_ticket%'
    group by all

),

main_union as (

    select
        interaction_key,
        conversation_key,
        channel,
        subject,
        organization_id,
        url,
        type,
        user_role,
        brand_name,
        via_channel,
        csat_answer1,
        csat_answer2,
        csat_additional_feedback,
        participants,
        participants_array,
        sender_email,
        sender_profile_id,
        start_at,
        end_at,
        interaction
    from zendesk_chats

    union all

    select
        interaction_key,
        conversation_key,
        channel,
        subject,
        organization_id,
        url,
        type,
        user_role,
        brand_name,
        via_channel,
        csat_answer1,
        csat_answer2,
        csat_additional_feedback,
        participants,
        participants_array,
        sender_email,
        sender_profile_id,
        start_at,
        end_at,
        interaction
    from zendesk_comments

),

final as (

    select
        mu.*,
        summaries.issue_summary as ai_conversation_summary,
        conv_tags.ai_zd_root_cause_category as ai_root_cause_category,
        conv_tags.ai_zd_root_cause_subcategory as ai_root_cause_subcategory,
        conv_tags.ai_zd_root_cause_summary as ai_root_cause_summary,
        conv_tags.ai_zd_root_cause_top_issues as ai_root_cause_top_issues,
        conv_tags.ai_zd_root_cause_subcategory_probability as ai_confidence_score,
        aisat.final_sat_score as aisat_score
    from main_union as mu
        left join {{ ref('stg_data_science_deel__zendesk_ticket_summary') }} as summaries
            on mu.conversation_key::string = summaries.ticket_id::string
        left join {{ ref('stg_data_science_deel__deel_ai_tagging_contextual_root_cause_agent') }} as conv_tags
            on mu.conversation_key::string = conv_tags.ticket_id::string
        left join {{ ref('stg_data_science_deel__ai_sat_score') }} as aisat
            on mu.conversation_key::string = aisat.ticket_id::string

)

select *
from final
