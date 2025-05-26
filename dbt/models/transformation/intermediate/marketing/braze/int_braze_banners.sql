-- int_braze_banners

{{
  config(
    materialized = 'table',
    schema = 'marketing',
    tags = ['bi_daily']
  )
}}

with first_campaign_impression as (
    select
        min(impression_time) as impression_time,
        campaign_id,
        canvas_step_id,
        user_id
    from
        {{ ref('stg_braze__contentcard_impression') }}
    group by
        all
),

first_campaign_impression_agg as (
    select
        date_trunc('day', date(impression_time)) as traffic_date,
        coalesce(campaign_id, 'no_campaign_id') as campaign_id,
        coalesce(canvas_step_id, 'no_canvas_step_id') as canvas_step_id,
        count(distinct user_id) as unique_banner_impressions_in_campaign_all_time
    from
        first_campaign_impression
    group by
        all
),

first_campaign_click as (
    select
        min(click_time) as click_time,
        campaign_id,
        canvas_step_id,
        user_id
    from
        {{ ref('stg_braze__contentcard_click') }}
    group by
        all
),

first_campaign_click_agg as (
    select
        date_trunc('day', date(click_time)) as traffic_date,
        coalesce(campaign_id, 'no_campaign_id') as campaign_id,
        coalesce(canvas_step_id, 'no_canvas_step_id') as canvas_step_id,
        count(distinct user_id) as unique_banner_clicks_in_campaign_all_time
    from
        first_campaign_click
    group by
        all
),

first_campaign_send as (
    select
        min(send_time) as send_time,
        campaign_id,
        canvas_step_id,
        user_id
    from
        {{ ref('stg_braze__contentcard_send') }}
    group by
        all
),

first_campaign_send_agg as (
    select
        date_trunc('day', date(send_time)) as traffic_date,
        coalesce(campaign_id, 'no_campaign_id') as campaign_id,
        coalesce(canvas_step_id, 'no_canvas_step_id') as canvas_step_id,
        count(distinct user_id) as unique_banner_sends_in_campaign_all_time
    from
        first_campaign_send
    group by
        all
),

send as (
    select
        date_trunc('day', date(send_time)) as traffic_date,
        coalesce(campaign_id, 'no_campaign_id') as campaign_id,
        coalesce(canvas_step_id, 'no_canvas_step_id') as canvas_step_id,
        count(banner_send_id) as number_of_sends,
        null as number_of_impressions,
        null as unique_banner_impressions_in_campaign_all_time,
        null as number_of_dismissals,
        null as number_of_clicks,
        null as unique_banner_clicks_in_campaign_all_time,
        null as unique_banner_sends_in_campaign_all_time
    from
        {{ ref('stg_braze__contentcard_send') }}
    group by
        all
),

send_with_unique as (
    select
        send.traffic_date,
        send.campaign_id,
        send.canvas_step_id,
        send.number_of_sends,
        send.number_of_impressions,
        send.unique_banner_impressions_in_campaign_all_time,
        send.number_of_dismissals,
        send.number_of_clicks,
        send.unique_banner_clicks_in_campaign_all_time,
        first_campaign_send_agg.unique_banner_sends_in_campaign_all_time
    from
        send
        left join
            first_campaign_send_agg
            on
                send.traffic_date = first_campaign_send_agg.traffic_date
                and send.campaign_id = first_campaign_send_agg.campaign_id
                and send.canvas_step_id = first_campaign_send_agg.canvas_step_id
),

impression as (
    select
        date_trunc('day', date(impression_time)) as traffic_date,
        coalesce(campaign_id, 'no_campaign_id') as campaign_id,
        coalesce(canvas_step_id, 'no_canvas_step_id') as canvas_step_id,
        null as number_of_sends,
        count(impression_id) as number_of_impressions,
        null as unique_banner_impressions_in_campaign_all_time,
        null as number_of_dismissals,
        null as number_of_clicks,
        null as unique_banner_clicks_in_campaign_all_time,
        null as unique_banner_sends_in_campaign_all_time
    from
        {{ ref('stg_braze__contentcard_impression') }}
    group by
        all
),

impression_with_unique as (
    select
        impression.traffic_date,
        impression.campaign_id,
        impression.canvas_step_id,
        impression.number_of_sends,
        impression.number_of_impressions,
        first_campaign_impression_agg.unique_banner_impressions_in_campaign_all_time,
        impression.number_of_dismissals,
        impression.number_of_clicks,
        impression.unique_banner_clicks_in_campaign_all_time,
        impression.unique_banner_sends_in_campaign_all_time
    from
        impression
        left join
            first_campaign_impression_agg
            on
                impression.traffic_date = first_campaign_impression_agg.traffic_date
                and impression.campaign_id = first_campaign_impression_agg.campaign_id
                and impression.canvas_step_id = first_campaign_impression_agg.canvas_step_id
),

dismissal as (
    select
        date_trunc('day', date(dismiss_time)) as traffic_date,
        coalesce(campaign_id, 'no_campaign_id') as campaign_id,
        coalesce(canvas_step_id, 'no_canvas_step_id') as canvas_step_id,
        null as number_of_sends,
        null as number_of_impressions,
        null as unique_banner_impressions_in_campaign_all_time,
        count(dismiss_id) as number_of_dismissals,
        null as number_of_clicks,
        null as unique_banner_clicks_in_campaign_all_time,
        null as unique_banner_sends_in_campaign_all_time
    from
        {{ ref('stg_braze__contentcard_dismiss') }}
    group by
        all
),

click as (
    select
        date_trunc('day', date(click_time)) as traffic_date,
        coalesce(campaign_id, 'no_campaign_id') as campaign_id,
        coalesce(canvas_step_id, 'no_canvas_step_id') as canvas_step_id,
        null as number_of_sends,
        null as number_of_impressions,
        null as unique_banner_impressions_in_campaign_all_time,
        null as number_of_dismissals,
        count(click_id) as number_of_clicks,
        null as unique_banner_clicks_in_campaign_all_time,
        null as unique_banner_sends_in_campaign_all_time
    from
        {{ ref('stg_braze__contentcard_click') }}
    group by
        all
),

click_with_unique as (
    select
        click.traffic_date,
        click.campaign_id,
        click.canvas_step_id,
        click.number_of_sends,
        click.number_of_impressions,
        click.unique_banner_impressions_in_campaign_all_time,
        click.number_of_dismissals,
        click.number_of_clicks,
        first_campaign_click_agg.unique_banner_clicks_in_campaign_all_time,
        click.unique_banner_sends_in_campaign_all_time
    from
        click
        left join
            first_campaign_click_agg
            on
                click.traffic_date = first_campaign_click_agg.traffic_date
                and click.campaign_id = first_campaign_click_agg.campaign_id
                and click.canvas_step_id = first_campaign_click_agg.canvas_step_id
),

combined as (
    select * from send_with_unique
    union all
    select * from impression_with_unique
    union all
    select * from dismissal
    union all
    select * from click_with_unique
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['traffic_date', 'campaign_id', 'canvas_step_id']) }} as unique_key,
        'banner' as campaign_channel ,
        traffic_date,
        campaign_id,
        canvas_step_id,
        sum(number_of_sends) as number_of_sends,
        sum(number_of_impressions) as number_of_impressions,
        sum(unique_banner_impressions_in_campaign_all_time) as unique_banner_impressions_in_campaign_all_time,
        sum(number_of_dismissals) as number_of_dismissals,
        sum(number_of_clicks) as number_of_clicks,
        sum(unique_banner_clicks_in_campaign_all_time) as unique_banner_clicks_in_campaign_all_time,
        sum(unique_banner_sends_in_campaign_all_time) as unique_banner_sends_in_campaign_all_time
    from
        combined
    group by
        all
)

select * from final