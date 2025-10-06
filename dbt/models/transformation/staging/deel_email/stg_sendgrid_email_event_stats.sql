-- stg_sendgrid_email_event_stats.sql

{{ config(
    materialized = 'table',
    schema = 'dbt_emails',
    tags = ['daily', 'emails']
) }}

select
    ev.sg_message_id,

    -- Boolean flags if the event has happened for the email
    boolor_agg(ev.event in ('processed', 'delivered', 'open', 'click', 'bounce', 'group_unsubscribe', 'unsubscribe', 'group_resubscribe'))
        as has_sent,
    boolor_agg(ev.event in ('delivered', 'open', 'click', 'group_unsubscribe', 'unsubscribe', 'group_resubscribe')) as has_delivered,
    boolor_agg(ev.event in ('open', 'click', 'group_unsubscribe', 'unsubscribe', 'group_resubscribe')) as has_opened,
    boolor_agg(ev.event in ('click')) as has_clicked,
    boolor_agg(ev.event in ('bounce')) as has_bounced,
    boolor_agg(ev.event in ('group_unsubscribe', 'unsubscribe')) as has_unsubscribed,
    boolor_agg(ev.event in ('group_resubscribe')) as has_resubscribed,

    -- Timestamp for each event when they happened first
    min(
        case
            when
                ev.event in ('processed', 'delivered', 'open', 'click', 'bounce', 'group_unsubscribe', 'unsubscribe', 'group_resubscribe')
                then ev.timestamp
        end
    ) as email_sent_at,
    min(case when ev.event in ('delivered', 'open', 'click', 'group_unsubscribe', 'unsubscribe', 'group_resubscribe') then ev.timestamp end)
        as email_delivered_at,
    min(case when ev.event in ('open', 'click', 'group_unsubscribe', 'unsubscribe', 'group_resubscribe') then ev.timestamp end) as email_opened_at,
    min(case when ev.event in ('click') then ev.timestamp end) as email_clicked_at,
    min(case when ev.event in ('bounce') then ev.timestamp end) as email_bounced_at,
    min(case when ev.event in ('group_unsubscribe', 'unsubscribe') then ev.timestamp end) as email_unsubscribed_at,
    min(case when ev.event in ('group_resubscribe') then ev.timestamp end) as email_resubscribed_at
from {{ source('sendgrid', 'event') }} as ev
where ev.sg_message_id is not null
group by 1
