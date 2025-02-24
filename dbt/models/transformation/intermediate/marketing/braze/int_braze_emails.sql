-- int_braze_emails

{{
  config(
    materialized = 'table',
    schema = 'marketing',
    tags = ['salesforce']
  )
}}

with first_campaign_open as (
    select
        min(open_time) as open_time,
        campaign_id,
        canvas_step_id,
        user_id
    from
        {{ ref('stg_braze__email_open') }}
    group by
        all
),

first_campaign_open_agg as (
    select
        date_trunc('day', date(open_time)) as traffic_date,
        coalesce(campaign_id, 'no_campaign_id') as campaign_id,
        coalesce(canvas_step_id, 'no_canvas_step_id') as canvas_step_id,
        count(distinct user_id) as unique_email_opens_in_campaign_all_time
    from
        first_campaign_open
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
        {{ ref('stg_braze__email_click') }}
    group by
        all
),

first_campaign_click_agg as (
    select
        date_trunc('day', date(click_time)) as traffic_date,
        coalesce(campaign_id, 'no_campaign_id') as campaign_id,
        coalesce(canvas_step_id, 'no_canvas_step_id') as canvas_step_id,
        count(distinct user_id) as unique_email_clicks_in_campaign_all_time
    from
        first_campaign_click
    group by
        all
),

send as (
    select
        date_trunc('day', date(send_time)) as traffic_date,
        coalesce(campaign_id, 'no_campaign_id') as campaign_id,
        coalesce(canvas_step_id, 'no_canvas_step_id') as canvas_step_id,
        count(email_send_id) as number_of_sends,
        null as number_of_opens,
        null as unique_email_opens_in_campaign_all_time,
        null as number_of_deliveries,
        null as number_of_clicks,
        null as unique_email_clicks_in_campaign_all_time,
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
        coalesce(canvas_step_id, 'no_canvas_step_id') as canvas_step_id,
        null as number_of_sends,
        count(open_id) as number_of_opens,
        null as number_of_deliveries,
        null as number_of_clicks,
        null as unique_email_clicks_in_campaign_all_time,
        null as number_of_unsubscribes
    from
        {{ ref('stg_braze__email_open') }}
    group by
        all
),

open_with_unique as (
    select
        open.traffic_date,
        open.campaign_id,
        open.canvas_step_id,
        open.number_of_sends,
        open.number_of_opens,
        first_campaign_open_agg.unique_email_opens_in_campaign_all_time,
        open.number_of_deliveries,
        open.number_of_clicks,
        open.unique_email_clicks_in_campaign_all_time,
        open.number_of_unsubscribes
    from
        open
        left join
            first_campaign_open_agg
            on
                open.traffic_date = first_campaign_open_agg.traffic_date
                and open.campaign_id = first_campaign_open_agg.campaign_id
                and open.canvas_step_id = first_campaign_open_agg.canvas_step_id
),

delivery as (
    select
        date_trunc('day', date(delivery_time)) as traffic_date,
        coalesce(campaign_id, 'no_campaign_id') as campaign_id,
        coalesce(canvas_step_id, 'no_canvas_step_id') as canvas_step_id,
        null as number_of_sends,
        null as number_of_opens,
        null as unique_email_opens_in_campaign_all_time,
        count(delivery_id) as number_of_deliveries,
        null as number_of_clicks,
        null as unique_email_clicks_in_campaign_all_time,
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
        coalesce(canvas_step_id, 'no_canvas_step_id') as canvas_step_id,
        null as number_of_sends,
        null as number_of_opens,
        null as unique_email_opens_in_campaign_all_time,
        null as number_of_deliveries,
        count(click_id) as number_of_clicks,
        null as number_of_unsubscribes
    from
        {{ ref('stg_braze__email_click') }}
    group by
        all
),

click_with_unique as (
    select
        click.traffic_date,
        click.campaign_id,
        click.canvas_step_id,
        click.number_of_sends,
        click.number_of_opens,
        click.unique_email_opens_in_campaign_all_time,
        click.number_of_deliveries,
        click.number_of_clicks,
        first_campaign_click_agg.unique_email_clicks_in_campaign_all_time,
        click.number_of_unsubscribes
    from
        click
        left join
            first_campaign_click_agg
            on
                click.traffic_date = first_campaign_click_agg.traffic_date
                and click.campaign_id = first_campaign_click_agg.campaign_id
                and click.canvas_step_id = first_campaign_click_agg.canvas_step_id
),

unsubscribe as (
    select
        date_trunc('day', date(unsubscribe_time)) as traffic_date,
        coalesce(campaign_id, 'no_campaign_id') as campaign_id,
        coalesce(canvas_step_id, 'no_canvas_step_id') as canvas_step_id,
        null as number_of_sends,
        null as number_of_opens,
        null as unique_email_opens_in_campaign_all_time,
        null as number_of_deliveries,
        null as number_of_clicks,
        null as unique_email_clicks_in_campaign_all_time,
        count(unsubscribe_id) as number_of_unsubscribes
    from
        {{ ref('stg_braze__email_unsubscribe') }}
    group by
        all
),

combined as (
    select * from send
    union all
    select * from open_with_unique
    union all
    select * from delivery
    union all
    select * from click_with_unique
    union all
    select * from unsubscribe
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['traffic_date', 'campaign_id', 'canvas_step_id']) }} as unique_key,
        'email' as campaign_channel,
        traffic_date,
        campaign_id,
        canvas_step_id,
        sum(number_of_sends) as number_of_sends,
        sum(number_of_opens) as number_of_opens,
        sum(unique_email_opens_in_campaign_all_time) as unique_email_opens_in_campaign_all_time,
        sum(number_of_deliveries) as number_of_deliveries,
        sum(number_of_clicks) as number_of_clicks,
        sum(unique_email_clicks_in_campaign_all_time) as unique_email_clicks_in_campaign_all_time,
        sum(number_of_unsubscribes) as number_of_unsubscribes
    from
        combined
    group by
        all
)

select * from final
