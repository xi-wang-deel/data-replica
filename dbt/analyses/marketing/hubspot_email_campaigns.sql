{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["daily", "marketing"],
    enabled = False
) }}

with campaign_stats as (
    select
        email_campaign_name as name,
        created_at::date as day,
        count(distinct case when email_event = 'Sent' then recipient_email_address end) as sent_count,
        count(distinct case when email_event = 'Delivered' then recipient_email_address end) as delivered_count,
        count(distinct case when email_event = 'Opened' then recipient_email_address end) as open_count,
        count(distinct case when email_event = 'Clicked' then recipient_email_address end) as click_count
    from
        {{ ref('base_hubspot_deel__email_events') }}
    where email_campaign_type in ('AUTOMATED_EMAIL', 'BATCH_EMAIL', 'AB_EMAIL')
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
