-- front_deel__messages.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'front',
    tags = ['front']
) }}

with messages as (
    select
        *,
        row_number() over (partition by conversation_id order by message_created_at) as message_conversation_index,
        row_number() over (partition by conversation_id, message_direction order by message_created_at) as message_direction_index
    from {{ ref('int_front_deel__messages') }}
),

final as (
    select
        message_id,
        conversation_id,
        author_id,

        -- Strings
        message_type,
        message_blurb,
        message_direction,

        -- Numerics
        attachment_count,

        -- Booleans
        iff(message_conversation_index = 1, true, false) as first_message_in_conversation,
        iff(message_direction_index = 1 and message_direction = 'outbound', true, false) as first_outbound_message_in_conversation,
        iff(message_direction_index = 1 and message_direction = 'inbound', true, false) as first_inbound_message_in_conversation,

        -- Dates

        -- Timestamps
        message_created_at,
        next_replied_at,
        previous_incoming_message_at

    from messages
)

select *
from final
