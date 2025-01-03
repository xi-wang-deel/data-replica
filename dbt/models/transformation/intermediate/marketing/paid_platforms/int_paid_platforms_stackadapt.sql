-- int_paid_platforms_stackadapt.sql

{{ config(
    schema = 'marketing',
    materialized = 'view',
    tags = ['salesforce']
  ) }}

with stats_delivery as (
    select * from {{ ref('stg_paid_platforms__stackadapt_stats_delivery') }}
),

campaign as (
    select * from {{ ref('stg_paid_platforms__stackadapt_campaign') }}
),

final as (
    select
        sd.traffic_date,
        null as iso_country_code_2,
        null as ad_id,
        null as ad_name,
        sd.campaign_id,
        lower(c.campaign_name) as campaign_name,
        lower(c.campaign_name) as campaign_join_key,
        false as is_free_spend,
        'stackadapt' as platform_source,
        case
            when sd.campaign_type = 'DisplayCampaign' then 'display'
            when sd.campaign_type = 'NativeCampaign' then 'native-ads'
        end as platform_medium,
        'paid' as budget_team,
        sum(sd.num_clicks) as num_clicks,
        sum(sd.num_impressions) as num_impressions,
        sum(sd.cost) as cost,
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
    from
        stats_delivery as sd
        left join campaign as c
            on sd.campaign_id = c.campaign_id
    group by all
)

select * from final
