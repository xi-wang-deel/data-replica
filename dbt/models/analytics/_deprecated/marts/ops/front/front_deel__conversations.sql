-- front_deel__conversations.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    tags = ['front'],
    enabled = false
) }}

with conversations as (
    select *
    from {{ ref('int_front_deel__conversation') }}
),

messages as (
    select *
    from {{ ref('int_front_deel__messages') }}
),

conversation_tag_history as (
    select *
    from {{ ref('int_front_deel__conversation_tag_history') }}

),

sla_tags as (
    select
        conversation_id,
        min(case when tag_name = 'SLA Breach' and tag_event_type = 'tag' then tag_updated_at end) as first_sla_breach_tag_at,
        min(case when tag_name = 'SLA Warning' and tag_event_type = 'tag' then tag_updated_at end) as first_sla_warning_tag_at,
        count(case when tag_name = 'SLA Warning' and tag_event_type = 'tag' then tag_id end) as sla_warning_tag_count_,
        count(case when tag_name = 'SLA Breach' and tag_event_type = 'tag' then tag_id end) as sla_breach_tag_count_,
        count(case when tag_name = 'SLA Applies' and tag_event_type = 'tag' then tag_id end) as sla_applies_tag_count_

    from
        conversation_tag_history

    group by
        conversation_id
),

conversation_messages as (
    select distinct
        conversation_id,
        first_value(message_direction) over (partition by conversation_id order by message_created_at) as first_message_direction,
        first_value(message_direction) over (partition by conversation_id order by message_created_at desc) as last_message_direction,
        count(distinct iff(message_direction = 'inbound', message_id, null)) over (partition by conversation_id) as inbound_message_count,
        count(distinct iff(message_direction = 'outbound', message_id, null)) over (partition by conversation_id) as outbound_message_count,
        max(message_type) over (partition by conversation_id) as message_type,
        max(message_created_at) over (partition by conversation_id) as last_message_created_at,
        listagg(distinct onboarding_case_visa_type, ', ') within group (order by onboarding_case_visa_type)
            over (partition by conversation_id)
            as visa_types

    from
        messages
),

conversation_authors as (
    select
        conversation_id,
        author_id,
        count(distinct message_id) as messages_per_author_count,
        row_number() over (partition by conversation_id order by messages_per_author_count desc) as author_rank

    from
        messages

    group by
        conversation_id, author_id
),

final as (
    select
        -- IDs
        c.conversation_id,
        c.teammate_id,
        a.author_id as most_frequent_message_author_id,

        -- Strings
        c.conversation_recipient,
        c.conversation_status,
        c.conversation_subject,
        c.conversation_subject_type,
        nullif(c.conversation_inbox_names, '') as conversation_inbox_names,
        nullif(c.conversation_inbox_sender_accounts, '') as conversation_inbox_sender_accounts,
        nullif(c.conversation_tag_names, '') as conversation_tag_names,
        nullif(cm.visa_types, '') as visa_types,
        c.inbox_type,
        cm.first_message_direction as conversation_initiation_direction,
        cm.last_message_direction,
        cm.message_type,

        -- Numerics
        cm.inbound_message_count,
        cm.outbound_message_count,
        coalesce(st.sla_warning_tag_count_, 0) as sla_warning_tag_count,
        coalesce(st.sla_breach_tag_count_, 0) as sla_breach_tag_count,
        coalesce(st.sla_applies_tag_count_, 0) as sla_applies_tag_count,

        -- Booleans
        iff(sla_breach_tag_count > 0, true, false) as has_sla_breach_tag,
        iff(sla_warning_tag_count > 0, true, false) as has_sla_warning_tag,
        iff(sla_applies_tag_count > 0, true, false) as has_sla_applies_tag,

        -- Dates
        -- Timestamps
        c.conversation_created_at,
        cm.last_message_created_at as last_message_in_conversation_created_at,
        st.first_sla_breach_tag_at,
        st.first_sla_warning_tag_at

        -- Semi-structured data

    from
        conversations as c
        left join conversation_messages as cm
            on c.conversation_id = cm.conversation_id
        left join sla_tags as st
            on c.conversation_id = st.conversation_id
        left join conversation_authors as a
            on
                c.conversation_id = a.conversation_id
                and a.author_rank = 1

)

select *
from final
