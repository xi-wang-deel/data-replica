-- front_deel__messages.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    tags = ['front'],
    enabled = false
) }}

with messages as (
    select
        *,
        row_number() over (partition by conversation_id order by message_created_at) as message_conversation_index,
        row_number() over (partition by conversation_id, message_direction order by message_created_at) as message_direction_index
    from {{ ref('int_front_deel__messages') }}
),

conversation_status_history as (
    select *
    from {{ ref('stg_front_deel__conversation_status_history') }}
),

conversation_assign_and_messages as (
    select
        conversation_id,
        null as message_id,
        target_teammate_id as teammate_id,
        conversation_updated_at as updated_at,
        'assign' as update_type

    from
        conversation_status_history

    where
        conversation_status = 'assign'

    union all

    select
        conversation_id,
        message_id,
        author_id as teammate_id,
        message_created_at as updated_at,
        'message' as update_type

    from
        messages
),

assigned_time as (
    select
        message_id,
        max(case when update_type = 'assign' then updated_at end)
            over (partition by conversation_id order by updated_at rows between unbounded preceding and current row)
            as last_assigned_at,
        lag(case when update_type = 'assign' then teammate_id end) ignore nulls
            over (partition by conversation_id order by updated_at)
            as last_assigned_teammate_id

    from conversation_assign_and_messages

),

final as (
    select
        -- IDs
        m.message_id,
        m.conversation_id,
        m.author_id,
        m.portal_message_id,
        t.last_assigned_teammate_id,
        m.onboarding_case_id,

        -- Strings
        m.message_type,
        m.message_blurb,
        m.message_direction,
        m.message_from_email,

        -- Numerics
        m.attachment_count,
        m.handle_time_secs,
        {{ datediff_hours_excluding_weekends('m.previous_incoming_message_at', 'm.message_created_at') }}
            as business_hours_since_previous_incoming_message,
        m.message_recipient_count,

        -- Booleans
        iff(m.message_conversation_index = 1, true, false) as first_message_in_conversation,
        iff(m.message_direction_index = 1 and m.message_direction = 'outbound', true, false) as first_outbound_message_in_conversation,
        iff(m.message_direction_index = 1 and m.message_direction = 'inbound', true, false) as first_inbound_message_in_conversation,
        iff(m.message_direction = m.previous_message_direction, true, false) as follow_up_message_without_response,

        -- Dates

        -- Timestamps
        m.message_created_at,
        m.next_replied_at,
        m.previous_incoming_message_at,
        iff(m.message_direction = 'outbound', t.last_assigned_at, null) as last_assigned_at

    from
        messages as m
        left join assigned_time as t
            on m.message_id = t.message_id
)

select *
from final
