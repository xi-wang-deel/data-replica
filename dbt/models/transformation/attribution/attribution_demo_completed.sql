{{ config({
    "schema": "attribution",
    "tags": ["attribution_model"]
}) }}

select 
    lead_email, 
    lead_created_date as period, 
    country_first_touch as country,
    channel_first_touch as channel,
    campaign_first_touch as campaign,
    ad_first_touch as ad,
    0.5 as weight 
from {{ ref('fact_inbound_leads') }}
where
    first_demo_date is not null 
    and no_show_date is null
    and first_demo_date::timestamp <= current_timestamp
union all 
select 
    lead_email, 
    lead_created_date as period,
    country_last_touch as country,
    channel_last_touch as channel,
    campaign_last_touch as campaign,
    ad_last_touch as ad,
    0.5 as weight
from {{ ref('fact_inbound_leads') }}
where
    first_demo_date is not null 
    and no_show_date is null
    and first_demo_date::timestamp <= current_timestamp
