{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'marketing',
    tags = ['salesforce']
  )
}}

with emails as (
    select
        traffic_date,
        campaign_id,
        sum(number_of_sends) as email_sends,
        sum(number_of_deliveries) as email_delivered,
        sum(number_of_opens) as email_opens,
        sum(number_of_clicks) as email_clicks,
        sum(number_of_unsubscribes) as email_unsubscribes
    from
        {{ ref('int_braze_emails') }}
    group by
        all
),

banners as (
    select
        traffic_date,
        campaign_id,
        sum(number_of_sends) as banner_sends,
        sum(number_of_impressions) as banner_impressions,
        sum(number_of_unique_impressions) as banner_unique_impressions,
        sum(number_of_clicks) as banner_total_clicks,
        sum(number_of_unique_clicks) as banner_unique_clicks,
        sum(number_of_dismissals) as banner_dismissals
    from
        {{ ref('int_braze_banners') }}
    group by
        all
),

combine_email_banner as (
    select
        coalesce(emails.traffic_date, banners.traffic_date) as traffic_date,
        coalesce(emails.campaign_id, banners.campaign_id) as campaign_id,
        coalesce(emails.email_sends, 0) as email_sends,
        coalesce(emails.email_delivered, 0) as email_delivered,
        coalesce(emails.email_opens, 0) as email_opens,
        coalesce(emails.email_clicks, 0) as email_clicks,
        coalesce(emails.email_unsubscribes, 0) as email_unsubscribes,
        coalesce(banners.banner_sends, 0) as banner_sends,
        coalesce(banners.banner_impressions, 0) as banner_impressions,
        coalesce(banners.banner_unique_impressions, 0) as banner_unique_impressions,
        coalesce(banners.banner_total_clicks, 0) as banner_total_clicks,
        coalesce(banners.banner_unique_clicks, 0) as banner_unique_clicks,
        coalesce(banners.banner_dismissals, 0) as banner_dismissals
    from
        emails
        full outer join
            banners
            on
                emails.traffic_date = banners.traffic_date
                and emails.campaign_id = banners.campaign_id
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['traffic_date', 'campaign_id']) }} as braze_performance_unique_key,
        *
    from
        combine_email_banner
)

select * from final
