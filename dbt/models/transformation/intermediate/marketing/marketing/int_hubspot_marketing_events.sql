-- int_hubspot_marketing_events

{{
  config(
    materialized = 'table',
    schema = 'marketing',
    tags = ['salesforce']
  )
}}

with events as (
    select * from {{ ref('stg_hubspot_deel__marketing_event_list_uploads') }}
     -- Filter out dirty events from the future, so that they don't throw off max(event_at) in the next step
    where event_at::date <= current_date
),

events_to_contacts as (
    select * from {{ ref('stg_hubspot_deel__marketing_event_list_uploads_to_contacts') }}
),

events_with_contacts as (
    select
        e.*,
        atc.hubspot_id
    from events as e
        inner join events_to_contacts as atc
            on e.list_upload_id = atc.list_upload_id
),

signups as (
    select
        -- IDs
        hubspot_id,

        -- Strings
        'signup_completed' as event_action,
        replace(conversion_type, '-', '_') as event_category,
        null as event_engagement_level,
        null as event_label,

        -- Timestamps
        event_at,
        -- list uploads can be created after the event, to catch these events in int_account_user_events we need to use created_at
        created_at
    from events_with_contacts
    where conversion_type in ('self-sign-up', 'in-app')
    -- dedup same events happening on the same day
    qualify row_number() over (
        partition by hubspot_id, event_at::date, event_category order by event_at desc
    ) = 1
),

attendances as (
    select
        -- IDs
        hubspot_id,

        -- Strings
        case
            when event_type = 'partner webinar' and event_status in ('registered', 'attended')
                then concat('event_', event_status)
            else 'event_attended'
        end as event_action,
        replace(event_type, ' ', '_') as event_category,
        replace(event_engagement_level, ' ', '_') as event_engagement_level,
        event_name as event_label,

        -- Timestamps
        event_at,
        -- list uploads can be created after the event, to catch these events in int_account_user_events we need to use created_at
        created_at
    from events_with_contacts
    where
        event_type in
        ('deel hosted event', 'partner hosted event', 'tradeshow', 'partner tradeshow', 'partner sponsored event', 'partner webinar')
    -- dedup same events happening on the same day
    qualify row_number() over (
        partition by hubspot_id, event_at::date, event_action, event_category, event_engagement_level order by event_at
    ) = 1
),

unioned as (
    select * from signups

    union all

    select * from attendances
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(
            ['hubspot_id', 'event_action', 'event_category', 'event_engagement_level', 'event_at']
        ) }} as unique_key,
        *
    from unioned
)

select * from final
