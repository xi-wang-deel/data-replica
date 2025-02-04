--fact_calcom_user_event_slots.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    unique_key = 'user_slot_event_id',
    tags = ['daily']
) }}

with user_event_slots as (
    select *
    from {{ ref('int_calcom_user_slot_events') }}
),

bookings as (
    select *
    from {{ ref('int_calcom_bookings') }}
),

users_groups_unique_events as (
    select
        --IDs
        calcom_user_id,
        event_id,
        parent_event_id,
        team_id,

        --Strings
        event_title,
        event_description,
        event_slug,
        event_url,
        event_owner,

        --Integers
        event_length_minutes,

        --Booleans
        is_group_event,
        is_user_event

    from user_event_slots
    group by all
),

user_group_event_bookings as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['b.event_id', 'b.started_at', 'b.calcom_user_id']) }} as user_slot_event_id,
        b.booking_id,
        b.calcom_user_id,
        b.event_id,
        uge.parent_event_id,
        uge.team_id,
        {{ dbt_utils.generate_surrogate_key(['b.event_id', 'b.started_at']) }} as slot_id,

        -- Strings
        uge.event_title,
        uge.event_description,
        uge.event_slug,
        uge.event_url,
        uge.event_owner,

        --Integers
        uge.event_length_minutes,

        -- Dates
        b.started_at::date as slot_date,

        --Booleans uge.is_group_event,
        uge.is_group_event,
        uge.is_user_event,
        true as is_slot_configured,
        true as is_booked,

        --Timestamps
        b.started_at as slot_start_at,
        b.ended_at as slot_end_at

    from bookings as b
        inner join users_groups_unique_events as uge
            on
                b.calcom_user_id = uge.calcom_user_id
                and b.event_id = uge.event_id
    where b.status = 'Accepted'
),

booking_user_slot_events as (
    select
        -- IDs
        coalesce(ugeb.user_slot_event_id, ues.user_slot_event_id) as user_slot_event_id,
        coalesce(ugeb.booking_id, null) as booking_id,
        coalesce(ugeb.calcom_user_id, ues.calcom_user_id) as calcom_user_id,
        coalesce(ugeb.event_id, ues.event_id) as event_id,
        coalesce(ugeb.parent_event_id, ues.parent_event_id) as parent_event_id,
        coalesce(ugeb.team_id, ues.team_id) as team_id,
        coalesce(ugeb.slot_id, ues.slot_id) as slot_id,

        -- Strings
        coalesce(ugeb.event_title, ues.event_title) as event_title,
        coalesce(ugeb.event_description, ues.event_description) as event_description,
        coalesce(ugeb.event_slug, ues.event_slug) as event_slug,
        coalesce(ugeb.event_url, ues.event_url) as event_url,
        coalesce(ugeb.event_owner, ues.event_owner) as event_owner,

        --Integers
        coalesce(ugeb.event_length_minutes, ues.event_length_minutes) as event_length_minutes,

        -- Dates
        coalesce(ugeb.slot_date, ues.slot_date) as slot_date,

        --Booleans
        coalesce(ugeb.is_group_event, ues.is_group_event) as is_group_event,
        coalesce(ugeb.is_user_event, ues.is_user_event) as is_user_event,
        coalesce(ugeb.is_slot_configured, ues.is_slot_configured) as is_slot_configured,
        coalesce(ugeb.is_booked, false) as is_booked,

        --Timestamps
        coalesce(ugeb.slot_start_at, ues.slot_start_at) as slot_start_at,
        coalesce(ugeb.slot_end_at, ues.slot_end_at) as slot_end_at

    from user_event_slots as ues
        full outer join user_group_event_bookings as ugeb
            on ues.user_slot_event_id = ugeb.user_slot_event_id
),

calculations as (
    select
        -- IDs
        user_slot_event_id,
        booking_id,
        calcom_user_id,
        event_id,
        parent_event_id,
        team_id,
        slot_id,

        -- Strings
        event_title,
        event_description,
        event_slug,
        event_url,
        event_owner,

        -- Integers
        event_length_minutes,

        -- Dates
        slot_date,

        --Booleans
        is_group_event,
        is_user_event,
        is_slot_configured,
        is_booked,
        coalesce(slot_start_at > current_timestamp() and is_booked = false and is_slot_configured = true, false) as is_slot_available,
        coalesce(
            is_slot_available
            and conditional_true_event(is_slot_available = true)
                over (
                    partition by calcom_user_id
                    order by slot_start_at
                )
            = 1,
            false
        ) as is_user_first_available_slot,
        coalesce(
            is_slot_available
            and conditional_true_event(is_slot_available = true)
                over (
                    partition by calcom_user_id, event_id
                    order by slot_start_at
                )
            = 1,
            false
        ) as is_user_event_first_available_slot,
        coalesce(
            is_slot_available
            and conditional_true_event(is_slot_available = true)
                over (
                    partition by event_id
                    order by slot_start_at
                )
            = 1,
            false
        ) as is_event_first_available_slot,
        coalesce(
            is_slot_available
            and conditional_true_event(is_slot_available = true)
                over (
                    partition by calcom_user_id
                    order by slot_start_at desc
                )
            = 1,
            false
        ) as is_user_last_available_slot,
        coalesce(
            is_slot_available
            and conditional_true_event(is_slot_available = true)
                over (
                    partition by calcom_user_id, event_id
                    order by slot_start_at desc
                )
            = 1,
            false
        ) as is_user_event_last_available_slot,
        coalesce(
            is_slot_available
            and conditional_true_event(is_slot_available = true)
                over (
                    partition by event_id
                    order by slot_start_at desc
                )
            = 1,
            false
        ) as is_event_last_available_slot,

        --Timestamps
        slot_start_at,
        slot_end_at

    from booking_user_slot_events
),

final as (
    select
        -- IDs
        user_slot_event_id,
        booking_id,
        calcom_user_id,
        event_id,
        parent_event_id,
        team_id,

        -- Strings
        event_title,
        event_description,
        event_slug,
        event_url,
        event_owner,

        -- Integers
        event_length_minutes,

        -- Dates
        slot_date,

        --Booleans
        is_group_event,
        is_user_event,
        is_slot_configured,
        is_booked,
        is_slot_available,
        is_user_first_available_slot,
        is_user_event_first_available_slot,
        is_event_first_available_slot,

        --Timestamps
        slot_start_at,
        slot_end_at

    from calculations
)

select *
from final
