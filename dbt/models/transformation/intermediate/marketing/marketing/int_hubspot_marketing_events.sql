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
        list_upload_id,
        hubspot_id,

        -- Strings
        'signup_completed' as event_action,
        replace(conversion_type, '-', '_') as event_category,
        null as event_engagement_level,
        null as event_label,

        -- Timestamps
        converted_at as event_at
    from events_with_contacts
    where conversion_type in ('self-sign-up', 'in-app')
),

attendances as (
    select
        -- IDs
        list_upload_id,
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
        event_at
    from events_with_contacts
    where event_type in
        ('deel hosted event', 'partner hosted event', 'tradeshow', 'partner tradeshow', 'partner sponsored event', 'partner webinar')
),

final as (
    select * from signups
    
    union all
    
    select * from attendances
)

select * from final
