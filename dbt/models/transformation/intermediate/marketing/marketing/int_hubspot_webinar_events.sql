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
    -- Filter out dirty events from the future, so that they don't throw off max(event_at) in the next step
    where event_attended_at::date <= current_date
),

attendances_to_contacts as (
    select * from {{ ref('stg_hubspot_deel__marketing_events_attendances_to_contacts') }}
),

cleaned as (
    select
        -- IDs
        atc.hubspot_id,

        -- Strings
        'webinar' as event_category,
        iff(a.event_attendance_status in ('registered', 'attended'), concat('event_', a.event_attendance_status), null) as event_action,
        a.event_label,
        null as event_override_attribute,

        -- Dates
        a.event_attended_at::date as event_date,

        -- Timestamps
        a.event_attended_at as event_at
    from attendances as a
        inner join attendances_to_contacts as atc
            on a.attendance_id = atc.attendance_id
    qualify row_number() over (partition by atc.hubspot_id, event_action, a.event_label, event_date order by a.event_attended_at asc) = 1
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['hubspot_id', 'event_action', 'event_label', 'event_at']) }} as unique_key,
        *
    from cleaned
)

select * from final
