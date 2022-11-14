{{ config({
    "schema": "attribution",
    "tags": ["google", "att_model"]
  }) }}

select
    date_trunc('day',cmp.date) as day,
    iff(cou.name is null, 'restricted_country_' || cmp.country_criterion_id, cou.name) as country,
    cmp.campaign_id::varchar(256) as campaign_id,
    cmp.campaign_name,
    'google' as channel_group,
    'google_paid_ads' as channel,
    sum(coalesce(cmp.clicks,0)) as clicks,
    sum(coalesce(cmp.impressions,0)) as impressions,
    sum(coalesce(cmp.cost_micros / 1000000,0)) as amount_usd
from {{ source('google_ads_new_api','user_location_campaign_view') }} as cmp
left join {{ source('google_ads_new_api','geo_target') }} as cou
    on cmp.country_criterion_id = cou.id
group by 1,2,3,4