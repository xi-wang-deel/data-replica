{{ config({
    "schema": "dbt_attribution",
    "tags": ["linkedin"]
  })
}}

select
    date::timestamptz as day,
    geo_country__linkedin as country,
    campaign_id__linkedin as campaign_id,
    campaign__linkedin as campaign_name,
    'linkedin' as channel_group,
    'linkedin_paid_ads' as channel,
    sum(clicks) as clicks,
    sum(impressions) as impressions,
    --sum(total_engagements__linkedin) as engagements,
    --sum(post_click_conversions__linkedin) as conversions,
    sum(cost) as amount_usd
from --funnel_raw_import.funnel__nig9bo63rtl_nmjzfyy.funnel_data_linkedin
    {{ source('funnel__nig9bo63rtl_nmjzfyy', 'funnel_data_linkedin') }}
where data_source_id = '92b9ec16-5ec2-44ba-9208-417f9513da5b'
group by 1,2,3,4