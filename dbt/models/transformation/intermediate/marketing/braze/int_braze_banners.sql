{{
  config(
    materialized = 'table',
    schema = 'marketing',
    tags = ['salesforce']
  )
}}

with send as (
    select
        date_trunc('day', date(send_time)) as traffic_date,
        coalesce(campaign_id, 'no_campaign_id') as campaign_id,
        count(banner_send_id) as number_of_sends,
        null as number_of_impressions,
        null as number_of_unique_impressions,
        null as number_of_dismissals,
        null as number_of_clicks,
        null as number_of_unique_clicks
    from
        {{ ref('stg_braze__contentcard_send') }}
    group by
        all
),

impression as (
    select
        date_trunc('day', date(impression_time)) as traffic_date,
        coalesce(campaign_id, 'no_campaign_id') as campaign_id,
        null as number_of_sends,
        count(impression_id) as number_of_impressions,
        count(distinct user_id) as number_of_unique_impressions,
        null as number_of_dismissals,
        null as number_of_clicks,
        null as number_of_unique_clicks
    from
        {{ ref('stg_braze__contentcard_impression') }}
    group by
        all
),

dismissal as (
    select
        date_trunc('day', date(dismiss_time)) as traffic_date,
        coalesce(campaign_id, 'no_campaign_id') as campaign_id,
        null as number_of_sends,
        null as number_of_impressions,
        null as number_of_unique_impressions,
        count(dismiss_id) as number_of_dismissals,
        null as number_of_clicks,
        null as number_of_unique_clicks
    from
        {{ ref('stg_braze__contentcard_dismiss') }}
    group by
        all
),

click as (
    select
        date_trunc('day', date(click_time)) as traffic_date,
        coalesce(campaign_id, 'no_campaign_id') as campaign_id,
        null as number_of_sends,
        null as number_of_impressions,
        null as number_of_unique_impressions,
        null as number_of_dismissals,
        count(click_id) as number_of_clicks,
        count(distinct user_id) as number_of_unique_clicks
    from
        {{ ref('stg_braze__contentcard_click') }}
    group by
        all
),

combined as (
    select * from send
    union all
    select * from impression
    union all
    select * from dismissal
    union all
    select * from click
),

final as (
    select
        traffic_date,
        campaign_id,
        sum(number_of_sends) as number_of_sends,
        sum(number_of_impressions) as number_of_impressions,
        sum(number_of_unique_impressions) as number_of_unique_impressions,
        sum(number_of_dismissals) as number_of_dismissals,
        sum(number_of_clicks) as number_of_clicks,
        sum(number_of_unique_clicks) as number_of_unique_clicks
    from
        combined
    group by
        all
)

select * from final
