-- int_paid_platforms_bing.sql

{{ config(
    schema = 'marketing',
    materialized = 'view',
    tags = ['salesforce']
  ) }}


with campaign_stats as (
    select * from {{ ref('base_paid_platforms__bing') }}
),

campaign_names as (
    select * from {{ ref('stg_paid_platforms__bing_campaign_history') }}
),

current_names as (
    select
        campaign_id,
        campaign_name
    from campaign_names
    qualify row_number() over (partition by campaign_id order by updated_at desc) = 1
),

final as (
    select
        campaign_stats.traffic_date,
        upper(campaign_stats.iso_country_code_2) as iso_country_code_2,
        null as ad_id,
        null as ad_name,
        campaign_stats.campaign_id,
        lower(current_names.campaign_name) as campaign_name,
        campaign_stats.campaign_id::varchar as campaign_join_key,
        false as is_free_spend,
        'bing' as platform_source,
        iff(current_names.campaign_name ilike '%_native_%', 'native-ads', 'paid-search') as platform_medium,
        'paid' as budget_team,
        sum(campaign_stats.num_clicks) as num_clicks,
        sum(campaign_stats.num_impressions) as num_impressions,
        sum(campaign_stats.cost) as cost,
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
        left join current_names
            on campaign_stats.campaign_id = current_names.campaign_id
    group by all
)

select * from final
