{{ config({
    "schema": "attribution",
    "tags": ["google", "att_model"]
  }) }}

with campaign_history as (
    select
        id as campaign_id,
        name as campaign_name
    from
        {{ source('google_ads_new_api','campaign_history') }}
    qualify row_number() over (partition by id order by updated_at desc) = 1
)

select
    date_trunc('day', cs.date) as day,
    cs.id as campaign_id,
    coalesce(ch.campaign_name, 'no_name_provided') as campaign_name,
    'google' as channel_group,
    'google_paid_ads' as channel,
    sum(coalesce(cs.clicks, 0)) as clicks,
    sum(coalesce(cs.impressions, 0)) as impressions,
    sum(coalesce(cs.conversions, 0)) as conversions,
    sum(coalesce(cs.cost_micros / 1000000,0)) as amount_usd
from
    {{ source('google_ads_new_api','campaign_stats') }} cs
    left join campaign_history ch
        on cs.id = ch.campaign_id
group by 1,2,3