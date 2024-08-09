{{
  config(
    materialized = 'table',
    schema = 'marketing',
    tags = ['salesforce']
  )
}}
--
with send as (
    select
        date_trunc('day', date(send_time)) as traffic_date,
        coalesce(campaign_id, 'no_campaign_id') as campaign_id,
        count(email_send_id) as number_of_sends,
        null as number_of_opens,
        null as number_of_deliveries,
        null as number_of_clicks,
        null as number_of_unsubscribes
    from
        {{ ref('stg_braze__email_send') }}
    group by
        all
),

open as (
    select
        date_trunc('day', date(open_time)) as traffic_date,
        coalesce(campaign_id, 'no_campaign_id') as campaign_id,
        null as number_of_sends,
        count(open_id) as number_of_opens,
        null as number_of_deliveries,
        null as number_of_clicks,
        null as number_of_unsubscribes
    from
        {{ ref('stg_braze__email_open') }}
    group by
        all
),

delivery as (
    select
        date_trunc('day', date(delivery_time)) as traffic_date,
        coalesce(campaign_id, 'no_campaign_id') as campaign_id,
        null as number_of_sends,
        null as number_of_opens,
        count(delivery_id) as number_of_deliveries,
        null as number_of_clicks,
        null as number_of_unsubscribes
    from
        {{ ref('stg_braze__email_delivery') }}
    group by
        all
),

click as (
    select
        date_trunc('day', date(click_time)) as traffic_date,
        coalesce(campaign_id, 'no_campaign_id') as campaign_id,
        null as number_of_sends,
        null as number_of_opens,
        null as number_of_deliveries,
        count(click_id) as number_of_clicks,
        null as number_of_unsubscribes
    from
        {{ ref('stg_braze__email_click') }}
    group by
        all
),

unsubscribe as (
    select
        date_trunc('day', date(unsubscribe_time)) as traffic_date,
        coalesce(campaign_id, 'no_campaign_id') as campaign_id,
        null as number_of_sends,
        null as number_of_opens,
        null as number_of_deliveries,
        null as number_of_clicks,
        count(unsubscribe_id) as number_of_unsubscribes
    from
        {{ ref('stg_braze__email_unsubscribe') }}
    group by
        all
),

combined as (
    select * from send
    union all
    select * from open
    union all
    select * from delivery
    union all
    select * from click
    union all
    select * from unsubscribe
),

final as (
    select
        traffic_date,
        campaign_id,
        sum(number_of_sends) as number_of_sends,
        sum(number_of_opens) as number_of_opens,
        sum(number_of_deliveries) as number_of_deliveries,
        sum(number_of_clicks) as number_of_clicks,
        sum(number_of_unsubscribes) as number_of_unsubscribes
    from
        combined
    group by
        all
)

select * from final
