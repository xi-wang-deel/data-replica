--stg_hubspot_email_event_stats

{{ config(
    materialized = 'table',
    schema = 'dbt_emails',
    tags = ['daily', 'emails']
) }}

select
    email_id,
    -- Boolean flags if the event has happened for the email
    boolor_agg(email_event in ('Sent', 'Delivered', 'Opened', 'Clicked', 'Bounced')) as has_sent,
    boolor_agg(email_event in ('Delivered', 'Opened', 'Clicked')) as has_delivered,
    boolor_agg(email_event in ('Opened', 'Clicked')) as has_opened,
    boolor_agg(email_event = 'Clicked') as has_clicked,
    boolor_agg(email_event = 'Bounced') as has_bounced,

    -- Timestamp for each event when they happened first
    min(case when email_event in ('Sent', 'Delivered', 'Opened', 'Clicked', 'Bounced') then created_at end) as email_sent_at,
    min(case when email_event in ('Delivered', 'Opened', 'Clicked') then created_at end) as email_delivered_at,
    min(case when email_event in ('Opened', 'Clicked') then created_at end) as email_opened_at,
    min(case when email_event = 'Clicked' then created_at end) as email_clicked_at,
    min(case when email_event = 'Bounced' then created_at end) as email_bounced_at
from {{ ref('base_hubspot_deel__email_events') }}
group by 1
