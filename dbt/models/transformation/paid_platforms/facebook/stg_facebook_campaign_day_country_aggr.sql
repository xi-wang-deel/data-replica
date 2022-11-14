{{ config({
    "schema": "attribution",
    "tags": ["facebook", "att_model"]
  }) }}

with campaign_history as (
    select
        adset_id as campaign_id,
        adset_name as campaign_name
    from--raw.facebook_ads.adset_insights
        {{ source('facebook_ads', 'adset_insights') }}
    qualify row_number() over (partition by adset_name order by date desc) = 1
)

select
    date_trunc('day',aci.date) as day,
    coalesce(iff(aci.country = 'XK', 'Kosovo', dc.name),'unknown') as country,
    c.campaign_id::varchar(256) as campaign_id,
    aci.adset_name as campaign_name,
    'facebook' as channel_group,
    'facebook_paid_ads' as channel,
    sum(coalesce(aci.inline_link_clicks,0)) as clicks,
    sum(coalesce(aci.impressions,0)) as impressions,
    sum(coalesce(aci.spend,0)) as amount_usd
from {{ source('facebook_ads','adset_country_insights') }} aci
left join {{ ref('dim_country') }} dc
    on aci.country = dc.alpha_2
left join campaign_history c
    on aci.adset_name = c.campaign_name
group by 1,2,3,4
order by 1 desc