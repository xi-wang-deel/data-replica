-- stg_outreach_email_event_stats.yml

{{ config(
    materialized = 'table',
    schema = 'dbt_emails',
    tags = ['daily', 'emails']
) }}

select
    oe.email_id,

    -- Boolean flags if the event has happened for the email
    boolor_agg(oe.state in ('delivered', 'opened', 'clicked', 'replied', 'bounced')) as has_sent,
    boolor_agg(oe.state in ('delivered', 'opened', 'clicked', 'replied') or coalesce(oe.clicked_at, oe.opened_at, oe.delivered_at) is not null)
        as has_delivered,
    boolor_agg(oe.state in ('opened', 'clicked', 'replied') or coalesce(oe.clicked_at, oe.opened_at) is not null) as has_opened,
    boolor_agg(oe.state in ('clicked') or oe.clicked_at is not null) as has_clicked,
    boolor_agg(oe.state in ('bounced') or oe.bounced_at is not null) as has_bounced,

    -- Timestamp for each event when they happened first
    min(case when oe.state in ('delivered', 'opened', 'clicked', 'replied', 'bounced') then coalesce(oe.scheduled_at, oe.created_at) end)
        as email_sent_at,
    min(
        case
            when
                oe.state in ('delivered', 'opened', 'clicked', 'replied') or coalesce(oe.clicked_at, oe.opened_at, oe.delivered_at) is not null
                then oe.delivered_at
        end
    ) as email_delivered_at,
    min(case when oe.state in ('opened', 'clicked', 'replied') or coalesce(oe.clicked_at, oe.opened_at) is not null then oe.opened_at end)
        as email_opened_at,
    min(case when oe.state in ('clicked') or oe.clicked_at is not null then oe.clicked_at end) as email_clicked_at,
    min(case when oe.state in ('bounced') or oe.bounced_at is not null then oe.bounced_at end) as email_bounced_at
from {{ ref('stg_outreach_emails') }} as oe
where oe.state in ('delivered', 'opened', 'clicked', 'replied', 'bounced')
group by 1
