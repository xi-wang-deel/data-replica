{{ config({
    "schema": "attribution",
    "tags": ["facebook", "att_model"]
  }) }}

select
    date_trunc('day',aci.date) AS day,
    coalesce(iff(aci.country = 'XK', 'Kosovo', dc.name),'unknown') as country,
    aci.ADSET_ID as campaign_id,
    aci.ADSET_NAME AS campaign_name,
    'facebook_paid_ads' as channel,
    sum(coalesce(inline_link_clicks,0)) AS clicks,
    sum(coalesce(impressions,0)) AS impressions,
    sum(coalesce(spend,0)) as amount_usd
from {{ source('facebook_ads','adset_country_insights') }} aci
    left join {{ ref('dim_country') }} dc
        on aci.country = dc.alpha_2
group by 1,2,3,4,5
order by 1 desc