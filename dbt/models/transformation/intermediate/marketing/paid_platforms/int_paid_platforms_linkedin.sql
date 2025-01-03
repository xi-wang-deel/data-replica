-- int_paid_platforms_linkedin.sql

{{ config(
    schema = 'marketing',
    materialized = 'view',
    tags = ['salesforce']
  ) }}

with campaign_stats as (
    select * from {{ ref('stg_paid_platforms__funnel_data_linkedin') }}
),

final as (
    select
        traffic_date,
        null as iso_country_code_2,
        ad_id,
        lower(ad_name) as ad_name,
        campaign_id,
        lower(campaign_name) as campaign_name,
        lower(campaign_name) as campaign_join_key,
        is_free_spend,
        'linkedin' as platform_source,
        case
            when split_part(split_part(campaign_name, '_', 6), '-', 3) = 'ctv' then 'ctv' else 'paid-social'
        end as platform_medium,
        'paid' as budget_team,
        sum(num_clicks) as num_clicks,
        sum(num_impressions) as num_impressions,
        sum(cost) as cost,
        sum(num_platform_engagements) as num_platform_engagements,
        sum(num_platform_form_submissions) as num_platform_form_submissions,
        null as num_platform_calculate_conversions,
        sum(num_platform_video_views) as num_platform_video_views,
        sum(num_platform_video_views_75) as num_platform_video_views_75,
        null as num_attendees,
        null as num_events,
        null as num_downloads,
        {{ dbt_utils.generate_surrogate_key(['traffic_date',
                                    'platform_source',
                                    'platform_medium',
                                    'campaign_join_key',
                                    'campaign_id',
                                    'ad_name',
                                    'ad_id',
                                    'iso_country_code_2'
                                    ]
                                      ) }} as date_campaign_country_id
    from campaign_stats
    where traffic_date is not null
    group by all
)

select * from final
