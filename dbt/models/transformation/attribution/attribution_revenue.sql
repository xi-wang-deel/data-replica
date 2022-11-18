{{ config({
    "schema": "attribution",
    "tags": ["attribution_model"]
}) }}

select 
    email,
    company_size,
    created_date as period,
    country_first_touch as country,
    channel_group_first_touch as channel_group,
    channel_first_touch as channel,
    campaign_first_touch as campaign,
    ad_first_touch as ad,
    0.5 * revenue as weight
from {{ ref('fact_inbound_leads') }}
where revenue is not null
union all
select
    email,
    company_size,
    created_date as period,
    country_last_touch as country,
    channel_group_last_touch as channel_group,
    channel_last_touch as channel,
    campaign_last_touch as campaign,
    ad_last_touch as ad,
    0.5 * revenue as weight
from {{ ref('fact_inbound_leads') }}
where revenue is not null