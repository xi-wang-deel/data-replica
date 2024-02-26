-- front_deel__conversations.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'front',
    tags = ['front']
) }}

with conversations as (
    select *
    from {{ ref('int_front_deel__conversation') }}
),

messages as (
    select *
    from {{ ref('int_front_deel__messages') }}
),

conversation_messages as (
    select distinct
        conversation_id,
        first_value(message_direction) over (partition by conversation_id order by message_created_at) as first_message_direction,
        first_value(message_direction) over (partition by conversation_id order by message_created_at desc) as last_message_direction,
        count(distinct iff(message_direction = 'inbound', message_id, null)) over (partition by conversation_id) as inbound_message_count,
        count(distinct iff(message_direction = 'outbound', message_id, null)) over (partition by conversation_id) as outbound_message_count,
        max(message_type) over (partition by conversation_id) as message_type,
        max(message_created_at) over (partition by conversation_id) as last_message_created_at

    from
        messages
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
        c.conversation_inbox_names,
        c.conversation_inbox_sender_accounts,
        c.conversation_tag_names,
        c.inbox_type,
        cm.first_message_direction as conversation_initiation_direction,
        cm.last_message_direction,
        cm.message_type,

        -- Numerics
        cm.inbound_message_count,
        cm.outbound_message_count,
        -- Booleans
        -- Dates
        -- Timestamps
        c.conversation_created_at,
        cm.last_message_created_at as last_message_in_conversation_created_at

        -- Semi-structured data

    from
        conversations as c
        left join conversation_messages as cm
            on c.conversation_id = cm.conversation_id

)

select *
from final
