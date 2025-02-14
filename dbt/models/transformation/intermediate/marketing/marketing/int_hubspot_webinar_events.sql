-- int_hubspot_webinar_events

{{
  config(
    materialized = 'table',
    schema = 'marketing',
    tags = ['salesforce']
  )
}}

with attendances as (
    select * from {{ ref('stg_hubspot_deel__marketing_events_attendances') }}
),

attendances_to_contacts as (
    select * from {{ ref('stg_hubspot_deel__marketing_events_attendances_to_contacts') }}
),

final as (
    select
        -- IDs
        a.attendance_id,
        atc.hubspot_id,

        -- Strings
        'webinar' as event_category,
        iff(event_attendance_status in ('registered', 'attended'), concat('event_', event_attendance_status), null) as event_action,
        a.event_label,

        -- Timestamps
        a.event_attended_at as event_at
    from attendances as a
        inner join attendances_to_contacts as atc
            on a.attendance_id = atc.attendance_id
)

select * from final
