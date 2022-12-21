{{ config({
    "schema": "dbt_attribution",
    "tags": ["linkedin"]
  })
}}

select
    date::timestamptz as day,
    campaign_id__linkedin as campaign_id,
    campaign__linkedin as campaign_name,
    'linkedin' as channel_group,
    'linkedin_paid_ads' as channel,
    sum(clicks) as clicks,
    sum(impressions) as impressions,
    sum(total_engagements__linkedin) as engagements,
    sum(post_click_conversions__linkedin) as conversions,
    sum(cost) as amount_usd
from --funnel_raw_import.funnel__nig9bo63rtl_nmjzfyy.funnel_data_linkedin
    {{ source('funnel__nig9bo63rtl_nmjzfyy', 'funnel_data_linkedin') }}
where data_source_id = '8f820d1d-2592-4dbe-aa19-720d752514b9'
group by 1,2,3