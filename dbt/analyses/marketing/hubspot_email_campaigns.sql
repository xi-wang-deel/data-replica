{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["daily", "marketing"],
    enabled = False
) }}

with campaign_stats as (
    select
        c.name,
        e.created::date as day,
        count(distinct case when e.type = 'SENT' then e.recipient end) as sent_count,
        count(distinct case when e.type = 'DELIVERED' then e.recipient end) as delivered_count,
        count(distinct case when e.type = 'OPEN' then e.recipient end) as open_count,
        count(distinct case when e.type = 'CLICK' then e.recipient end) as click_count
    from --raw.hubspot.email_event e
        {{ source('hubspot', 'email_event') }} as e
        left join --raw.hubspot.email_campaign c
            {{ source('hubspot', 'email_campaign') }} as c
            on e.email_campaign_id = c.id
    where c.type in ('AUTOMATED_EMAIL', 'BATCH_EMAIL', 'AB_EMAIL')
    group by 1, 2
),

website_data as (
    select
        campaign,
        session_date,
        sum(session) as session,
        sum(visitor) as visitor
    from --analytics.dbt_marketing.heap_website_sessions
        {{ ref('heap_website_sessions') }}
    where campaign is not null
    group by 1, 2
)

select
    {{ dbt_utils.generate_surrogate_key(['c.name', 'c.day']) }} as pk,
    c.name,
    c.day,
    sum(c.sent_count) as sent,
    sum(c.delivered_count) as delivered,
    sum(c.open_count) as open,
    sum(c.click_count) as click,
    sum(s.session) as session,
    sum(s.visitor) as visitor,
    sum(a.attribution_demo_booked) as demo_booked
from campaign_stats as c
    left join website_data as s
        on
            c.name = s.campaign
            and c.day = s.session_date
    left join --transformation.dbt_attribution.attribution_whole_funnel_pivot a
        {{ ref('attribution_whole_funnel_pivot') }} as a
        on
            c.name = a.campaign
            and c.day = a.period::date
group by 1, 2, 3
