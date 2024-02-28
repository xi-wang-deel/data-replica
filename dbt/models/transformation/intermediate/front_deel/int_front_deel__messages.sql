-- int_front_deel__messages.sql

{{ config(
    materialized = 'table',
    schema = 'front',
    tags = ['front']
) }}

with messages as (
    select *
    from {{ ref('stg_front_deel__message') }}
),

attachments as (
    select *
    from {{ ref('stg_front_deel__attachment') }}
),

message_attachments as (
    select
        message_id,
        count(*) as attachment_count

    from
        attachments

    group by 1
),

final as (
    select
        -- IDs
        m.message_id,
        m.conversation_id,
        m.author_id,

        -- Strings
        m.message_type,
        m.message_blurb,
        iff(m.is_message_inbound, 'inbound', 'outbound') as message_direction,

        -- Numerics
        ma.attachment_count,

        -- Booleans

        -- Dates

        -- Timestamps
        m.message_created_at,
        case
            when m.is_message_inbound
                then
                    min(case when m.is_message_inbound = false then m.message_created_at end)
                        over (partition by m.conversation_id order by m.message_created_at rows between current row and unbounded following)
        end as next_replied_at,
        case
            when m.is_message_inbound = false
                then
                    max(case when m.is_message_inbound = true then m.message_created_at end)
                        over (partition by m.conversation_id order by m.message_created_at rows between unbounded preceding and current row)
        end as previous_incoming_message_at

    -- Semi-structured data

    from
        messages as m
        left join message_attachments as ma
            on m.message_id = ma.message_id
)

select *
from final
