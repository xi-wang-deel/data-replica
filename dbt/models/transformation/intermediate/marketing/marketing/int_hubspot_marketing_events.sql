-- int_hubspot_marketing_events

{{
  config(
    materialized = 'table',
    schema = 'marketing',
    tags = ['salesforce']
  )
}}

with events as (
    select * from {{ ref('stg_hubspot_deel__marketing_events') }}
),

events_to_contacts as (
    select * from {{ ref('stg_hubspot_deel__marketing_events_to_contacts') }}
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['atc.hubspot_id', 'e.event_id']) }} as unique_key,
        e.event_id,
        atc.hubspot_id,

        -- Strings
        case
            when e.event_type in ('deel hosted event', 'partner hosted event', 'tradeshow', 'partner tradeshow', 'partner sponsored event')
                then 'event_attended'
            when e.event_type = 'partner webinar' and e.event_status in ('registered', 'attended')
                then concat('event_', e.event_status)
        end as event_action,
        iff(event_action is not null, replace(e.event_type, ' ', '_'), null) as event_category,
        replace(e.event_engagement_level, ' ', '_') as event_engagement_level,
        e.event_name as event_label,

        -- Timestamps
        e.event_at
    from events as e
        inner join events_to_contacts as atc
            on e.event_id = atc.event_id
)

select * from final
