-- stg_hubspot_email_event_stats.sql

{{ config(
    materialized = 'table',
    schema = 'dbt_emails',
    tags = ['daily', 'emails']
) }}

select
    ev.email_id,

    -- Boolean flags if the event has happened for the email
    boolor_agg(ev.event_type in ('SENT', 'DELIVERED', 'OPEN', 'CLICK', 'BOUNCE')) as has_sent,
    boolor_agg(ev.event_type in ('DELIVERED', 'OPEN', 'CLICK')) as has_delivered,
    boolor_agg(ev.event_type in ('OPEN', 'CLICK')) as has_opened,
    boolor_agg(ev.event_type in ('CLICK')) as has_clicked,
    boolor_agg(ev.event_type in ('BOUNCE')) as has_bounced,

    -- Timestamp for each event when they happened first
    min(case when ev.event_type in ('SENT', 'DELIVERED', 'OPEN', 'CLICK', 'BOUNCE') then ev.event_created_at end) as email_sent_at,
    min(case when ev.event_type in ('DELIVERED', 'OPEN', 'CLICK') then ev.event_created_at end) as email_delivered_at,
    min(case when ev.event_type in ('OPEN', 'CLICK') then ev.event_created_at end) as email_opened_at,
    min(case when ev.event_type in ('CLICK') then ev.event_created_at end) as email_clicked_at,
    min(case when ev.event_type in ('BOUNCE') then ev.event_created_at end) as email_bounced_at
from {{ ref('stg_hubspot_email_events') }} as ev
group by 1
