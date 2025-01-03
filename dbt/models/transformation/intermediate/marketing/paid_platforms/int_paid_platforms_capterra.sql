-- int_paid_platforms_capterra.sql

{{ config(
    schema = 'marketing',
    materialized = 'view',
    tags = ['salesforce']
  ) }}

with campaign_stats as (
    select * from {{ ref('base_paid_platforms__capterra') }}
),

final as (
    select
        traffic_date,
        upper(iso_country_code_2) as iso_country_code_2,
        null as ad_id,
        lower(ad_name) as ad_name,
        null as campaign_id,
        lower(campaign_name) as campaign_name,
        lower(campaign_name) as campaign_join_key,
        false as is_free_spend,
        'capterra' as platform_source,
        'paid-company-listing' as platform_medium,
        'paid' as budget_team,
        sum(num_clicks) as num_clicks,
        sum(num_impressions) as num_impressions,
        sum(cost) as cost,
        null as num_platform_engagements,
        null as num_platform_form_submissions,
        null as num_platform_calculate_conversions,
        null as num_platform_video_views,
        null as num_platform_video_views_75,
        null as num_attendees,
        null as num_events,
        null as num_downloads,
        {{ dbt_utils.generate_surrogate_key(['traffic_date',
                                    'platform_source',
                                    'platform_medium',
                                    'campaign_join_key',
                                    'ad_name',
                                    'iso_country_code_2'
                                    ]
                                      ) }} as date_campaign_country_id
    from campaign_stats
    group by all
)

select * from final
