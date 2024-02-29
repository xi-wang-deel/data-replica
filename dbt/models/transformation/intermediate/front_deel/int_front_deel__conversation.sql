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

    where
        is_deeler_personal_inbox = false
        and is_legalpad_personal_inbox = false
),

tags as (
    select *
    from {{ ref('stg_front_deel__tag') }}
),

conversation_tags as (
    select *
    from {{ ref('stg_front_deel__conversation_tag') }}
),

final as (
    select
        -- IDs
        c.conversation_id,
        c.teammate_id,

        -- Strings
        c.conversation_recipient,
        c.conversation_status,
        c.conversation_subject,
        listagg(distinct i.inbox_name, ', ') within group (order by i.inbox_name) as conversation_inbox_names,
        listagg(distinct i.inbox_sender_account, ', ') within group (order by i.inbox_sender_account) as conversation_inbox_sender_accounts,
        listagg(distinct t.tag_name, ', ') within group (order by t.tag_name) as conversation_tag_names,
        max(i.inbox_type) as inbox_type,

        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        c.conversation_created_at

        -- Semi-structured data

    from
        conversations as c
        left join conversations_inbox as ci
            on c.conversation_id = ci.conversation_id
        left join inbox as i
            on ci.inbox_id = i.inbox_id
        left join conversation_tags as ct
            on c.conversation_id = ct.conversation_id
        left join tags as t
            on ct.tag_id = t.tag_id


    group by 1, 2, 3, 4, 5, 10
)

select *
from final
