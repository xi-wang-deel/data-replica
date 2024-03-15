-- int_front_deel__messages.sql

{{ config(
    materialized = 'table',
    schema = 'front',
    tags = ['front']
) }}

{% set first_step_string = 'you should have received a separate invitation to access your account and complete the intakes' %}
{% set last_step_string = 'your case is now in the queue for assignment to the production team who will oversee the next steps.' %}

with messages as (
    select *
    from {{ ref('stg_front_deel__message') }}
),

attachments as (
    select *
    from {{ ref('stg_front_deel__attachment') }}
),

messages_export_base as (
    select *
    from {{ ref('stg_front_deel__messages_export') }}
),

message_analytics as (
    select distinct
        message_id,
        portal_message_id,
        conversation_segment_id,
        reaction_time_secs,
        total_reply_time_secs,
        handle_time_secs,
        response_time_secs,
        is_in_business_hours,
        is_first_response

    from messages_export_base
),

message_attachments as (
    select
        message_id,
        count(*) as attachment_count,
        listagg(distinct attachment_type, ', ') within group (order by attachment_type) as attachment_types

    from
        attachments

    group by 1
),

final as (
    select
        -- IDs
        m.message_id,
        m.conversation_id,
        a.conversation_segment_id,
        m.author_id,
        a.portal_message_id,

        -- Strings
        m.message_type,
        m.message_blurb,
        iff(m.is_message_inbound, 'inbound', 'outbound') as message_direction,
        lag(message_direction) over (partition by m.conversation_id order by m.message_created_at) as previous_message_direction,
        lead(message_direction) over (partition by m.conversation_id order by m.message_created_at) as next_message_direction,
        ma.attachment_types,

        -- Numerics
        ma.attachment_count,
        a.handle_time_secs,

        -- Booleans
        contains(lower(m.message_blurb), '{{ first_step_string }}') as is_first_step_in_process,
        contains(lower(m.message_blurb), '{{ last_step_string }}') as is_last_step_in_process,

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
        left join message_analytics as a
            on m.message_id = a.message_id
)

select *
from final
