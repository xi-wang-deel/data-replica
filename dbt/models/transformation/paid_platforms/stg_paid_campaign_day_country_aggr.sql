{{config({
    "schema": "attribution",
    "tags": ["attribution_model"]
  })
}}

with unioned as (
    select * from {{ ref('stg_facebook_campaign_day_country_aggr') }}
    union all
    select * from {{ ref('stg_bing_campaign_day_country_aggr') }}
)

select
    day,
    country,
    campaign_id::int as campaign_id,
    campaign_name,
    channel,
    clicks,
    impressions,
    amount_usd
from unioned

