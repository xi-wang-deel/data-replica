-- int_paid_platforms_peoplemanagingpeople.sql

{{ config(
    schema = 'marketing',
    materialized = 'view',
    tags = ['salesforce']
  ) }}

with listicle_stats as (
    select * from {{ ref('stg_paid_platforms__peoplemanagingpeople') }}
),

campaign_mapping as (
    select *
    from {{ ref('stg_google_sheets_deel__paid_platforms_campaign_name_mapping') }}
    where
        utm_medium = 'paid-listicle'
        and utm_source = 'peoplemanagingpeople'
),

final as (
    select
        l.traffic_date,
        null as iso_country_code_2,
        null as ad_id,
        lower(c.ad_name) as ad_name,
        null as campaign_id,
        lower(c.campaign_name) as campaign_name,
        lower(c.campaign_name) as campaign_join_key,
        false as is_free_spend,
        'peoplemanagingpeople' as platform_source,
        'paid-listicle' as platform_medium,
        'paid' as budget_team,
        sum(l.num_clicks) as num_clicks,
        sum(l.num_impressions) as num_impressions,
        sum(l.cost) as cost,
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
    from listicle_stats as l
        left join campaign_mapping as c
            on l.listicle_name = c.listicle_name
    group by all
)

select * from final
