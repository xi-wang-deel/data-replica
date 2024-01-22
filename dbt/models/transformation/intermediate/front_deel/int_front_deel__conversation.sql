-- int_front_deel__conversation.sql

{{ config(
    materialized = 'table',
    schema = 'front',
    tags = ['front']
) }}

with conversations as (
    select *
    from {{ ref('stg_front_deel__conversation') }}
),

conversations_inbox as (
    select *
    from {{ ref('stg_front_deel__conversation_inbox') }}
),

inbox as (
    select *
    from {{ ref('stg_front_deel__inbox') }}
),

inbox_channel as (
    select *
    from {{ ref('stg_front_deel__inbox_channel') }}
),

channel as (
    select *
    from {{ ref('stg_front_deel__channel') }}
),

messages as (
    select
        conversation_id,
        max(message_type) as message_type,
        count(*) as total_messages_received
    from {{ ref('stg_front_deel__message') }}
    group by 1
),

final as (
    select
        c.conversation_id,
        c.conversation_recipient,
        c.conversation_created_at,
        i.inbox_name,
        i.inbox_sender_account,
        ch.channel_type,
        m.message_type,
        m.total_messages_received

    from
        conversations as c
        left join messages as m
            on c.conversation_id = m.conversation_id
        left join conversations_inbox as ci
            on c.conversation_id = ci.conversation_id
        left join inbox as i
            on ci.inbox_id = i.inbox_id
        left join inbox_channel as ic
            on i.inbox_id = ic.inbox_id
        left join channel as ch
            on ic.channel_id = ch.channel_id
)

select *
from final
