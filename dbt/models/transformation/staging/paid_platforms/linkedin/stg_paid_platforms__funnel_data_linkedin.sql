-- stg_paid_platforms__funnel_data_linkedin.sql

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key([
            'date',
            'creative_id__linkedin',
            'creative_name__linkedin',
            'campaign_id__linkedin',
            'campaign__linkedin'
            ]
        ) }} as unique_key,
        date as traffic_date,
        creative_id__linkedin as ad_id,
        creative_name__linkedin as ad_name,
        campaign_id__linkedin as campaign_id,
        campaign__linkedin as campaign_name,
        clicks as num_clicks,
        impressions as num_impressions,
        cost,
        total_engagements__linkedin as num_platform_engagements,
        one_click_leads__linkedin as num_platform_form_submissions,
        video_views__linkedin as num_platform_video_views,
        video__75__linkedin as num_platform_video_views_75
    from {{ source('funnel__nig9bo63rtl_nmjzfyy', 'funnel_data_linkedin') }}
    where data_source_id = '8f820d1d-2592-4dbe-aa19-720d752514b9'
)

select * from final
