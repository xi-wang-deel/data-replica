-- int_paid_platforms_bench.sql

{{ config(
    schema = 'marketing',
    materialized = 'view',
    tags = ['salesforce']
  ) }}

with campaign_stats as (
    select * from {{ ref('stg_paid_platforms__bench_reports') }}
),

final as (
    select
        traffic_date,
        iso_country_code_2,
        null as ad_id,
        null as ad_name,
        null as campaign_id,
        campaign_name,
        campaign_name as campaign_join_key,
        case
            when platform = 'Yahoo DSP' then 'yahoo-ads'
            when platform = 'Taboola Ads' then 'taboola'
            when platform = 'The Trade Desk' then 'thetradedesk'
            when platform = 'Meta Ads Manager' then 'facebook'
            when platform = 'LinkedIn Campaign Manager' then 'linkedin'
            else 'other-paid'
        end as platform_source,
        case
            when platform in ('Yahoo DSP', 'Taboola Ads') then 'native-ads'
            when platform in ('Meta Ads Manager', 'LinkedIn Campaign Manager') then 'paid-social'
            when platform = 'The Trade Desk' then 'display'
            else 'other-paid'
        end as platform_medium,
        'paid' as budget_team,
        num_clicks,
        num_impressions,
        cost,
        null as num_platform_engagements,
        null as num_platform_form_submissions,
        null as num_platform_calculate_conversions,
        null as num_platform_video_views,
        null as num_platform_video_views_75
    from campaign_stats
    where traffic_date is not null
)

select * from final
