{{ config({
    "schema": "attribution",
    "tags": ["attribution_model"],
    "enabled": False
  }) }}

select
    heap_user_id,
    country_first_touch as country,
    time_first_touch as period,
    channel_group_first_touch as channel_group,
    channel_first_touch as channel,
    campaign_first_touch as campaign,
    ad_first_touch as ad,
    0.5 as weight
from {{ ref('channels_per_user') }}
union all
select
    heap_user_id,
    country_last_touch as country,
    time_last_touch as period,
    channel_group_last_touch as channel_group,
    channel_last_touch as channel,
    campaign_last_touch as campaign,
    ad_last_touch as ad,
    0.5 as weight
from {{ ref('channels_per_user') }}

