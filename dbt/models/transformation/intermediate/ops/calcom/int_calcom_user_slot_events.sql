-- int_calcom_user_slot_events.sql

{{
  config(
    materialized = 'table',
    schema = 'ops',
    unique_key = 'user_slot_event_id',
    tags = ['daily']
  )
}}

-- CTE to select all slots from the staging table
with slots as (
    select *
    from {{ ref('stg_api_calcom_deel__slots') }}
),

-- CTE to select user events that are not instant events
user_events as (
    select *
    from {{ ref('stg_api_calcom_deel__user_event_types') }}
    where is_instant_event = false
),

-- CTE to select all group events from the staging table
group_events as (
    select *
    from {{ ref('stg_api_calcom_deel__group_event_types') }}
),

-- CTE to join group events with their associated users
group_events_users as (
    select
        -- IDs
        u.value::int as calcom_user_id,
        ge.event_id,
        ge.parent_event_id,
        ge.team_id,

        -- Strings
        ge.event_title,
        ge.event_description,
        ge.event_slug,
        'https://deel.cal.com/' || trim(ge.profile['slug'], '"') || '/' || ge.event_slug as event_url,
        trim(ge.profile['name'], '"') as event_owner,

        -- Integers
        et_json.value['length']::int as event_length_minutes,

        -- Booleans
        et_json.value['isInstantEvent']::boolean as is_instant_event


    from group_events as ge,
        lateral flatten(input => ge.event_types) as et_json,
        lateral flatten(input => et_json.value['userIds']::variant) as u

    -- Filter to retain only the event_type configuration corresponding to the analyzed event.
    -- The event_types JSON includes configurations for multiple events; this condition ensures
    -- we only keep the configuration where the event_type ID matches the current event ID.
    where et_json.value['id']::int = ge.event_id

),

min_max_slot_date as (
    select
        min(slot_date) as min_slot_date,
        dateadd(month, 1, current_date()) as max_slot_date
    from slots

),

-- CTE to generate a date dimension table within the slot date range
dim_date as (
    select 
        dd.date,
        to_timestamp_tz(date) as date_time
    from {{ ref('int_date') }} as dd
        cross join min_max_slot_date as msd

    where dd.date between msd.min_slot_date and msd.max_slot_date

),

group_user_events as (
    select
        -- IDs
        ue.calcom_user_id,
        ue.event_id,
        null as parent_event_id,
        null as team_id,
        s.slot_unique_id as slot_id,

        -- Strings
        ue.event_title,
        ue.event_description,
        ue.event_slug,
        'https://deel.cal.com/' || split_part(u.email, '@', 1) || '/' || ue.event_slug as event_url,
        u.full_name as event_owner,

        --Integers
        ue.event_length_minutes,

        -- Dates
        dd.date as slot_date,

        --Booleans
        false as is_group_event,
        true as is_user_event,

        --Timestamps
        coalesce(s.slot_start_at, dd.date_time) as slot_start_at,
        dateadd(minutes, ue.event_length_minutes, slot_start_at) as slot_end_at

    from user_events as ue
        left join {{ ref('stg_api_calcom_deel__users') }} as u
            on ue.calcom_user_id = u.calcom_user_id
        cross join dim_date as dd
        left join slots as s
            on
                ue.event_id = s.event_id
                and dd.date = s.slot_date

    union all

    select
        -- IDs
        geu.calcom_user_id,
        geu.event_id,
        geu.parent_event_id,
        geu.team_id,
        s.slot_unique_id as slot_id,

        -- Strings
        geu.event_title,
        geu.event_description,
        geu.event_slug,
        geu.event_url,
        geu.event_owner,

        --Integers
        geu.event_length_minutes,

        -- Dates
        dd.date as slot_date,

        --Booleans
        true as is_group_event,
        false as is_user_event,

        --Timestamps
        coalesce(s.slot_start_at, dd.date_time) as slot_start_at,
        dateadd(minutes, geu.event_length_minutes, slot_start_at) as slot_end_at

    from group_events_users as geu
        cross join dim_date as dd
        left join slots as s
            on
                geu.event_id = s.event_id
                and dd.date = s.slot_date

    where geu.is_instant_event = false

),

slots_group_user_events as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['event_id', 'slot_start_at', 'calcom_user_id']) }} as user_slot_event_id,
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

        --Integers
        event_length_minutes,

        -- Dates
        slot_date,

        --Booleans
        is_group_event,
        is_user_event,
        iff(slot_id is not null, true, false) as is_slot_configured,

        --Timestamps
        slot_start_at,
        slot_end_at

    from group_user_events

),

final as (
    select
        -- IDs
        user_slot_event_id,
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

        -- Booleans
        is_group_event,
        is_user_event,
        is_slot_configured,

        -- Timestamps
        slot_start_at,
        slot_end_at

    from slots_group_user_events

)

select *
from final
