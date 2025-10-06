-- stg_aws_email_event_stats.sql

{{ config(
    materialized = 'table',
    schema = 'dbt_emails',
    tags = ['daily', 'emails']
) }}

with final as (
    select
        email_id,

        -- Boolean flags if the event has happened for the email
        boolor_agg(event_type in ('Send', 'Delivery', 'Open', 'Click', 'Bounce')) as has_sent,
        boolor_agg(event_type in ('Delivery', 'Open', 'Click')) as has_delivered,
        boolor_agg(event_type in ('Open', 'Click')) as has_opened,
        boolor_agg(event_type in ('Click')) as has_clicked,
        boolor_agg(event_type in ('Bounce')) as has_bounced,
        boolor_agg(event_type in ('Rendering Failure')) as has_rendered_failure,
        boolor_agg(event_type in ('Complaint')) as has_complaint,

        -- Timestamp for each event when they happened first
        -- For the Send event, use email timestamp, not event created_at
        min(case when event_type in ('Send', 'Delivery', 'Open', 'Click', 'Bounce') then event_created_at end) as email_sent_at,
        min(case when event_type in ('Delivery', 'Open', 'Click', 'Bounce') then event_created_at end) as email_delivered_at,
        min(case when event_type in ('Open', 'Click', 'Bounce') then event_created_at end) as email_opened_at,
        min(case when event_type in ('Click') then event_created_at end) as email_clicked_at,
        min(case when event_type in ('Bounce') then event_created_at end) as email_bounced_at,
        min(case when event_type in ('Rendering Failure') then event_created_at end) as email_rendering_failure_at,
        min(case when event_type in ('Complaint') then event_created_at end) as email_complaint_at
    from {{ ref('stg_aws_email_events') }}
    group by 1
)

select *
from final
