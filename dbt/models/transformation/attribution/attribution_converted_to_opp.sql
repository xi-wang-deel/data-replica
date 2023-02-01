{{ config({
    "schema": "attribution",
    "tags": ["attribution_model"]
}) }}

select 
    email,
    company_size,
    has_hr_demo,
    created_date as period,
    country_first_touch as country,
    channel_group_first_touch as channel_group,
    channel_first_touch as channel,
    campaign_first_touch as campaign,
    ad_first_touch as ad,
    0.5 as weight
from {{ ref('fact_inbound_leads') }}
where converted_to_opp = 1
union all
select
    email,
    company_size,
    has_hr_demo,
    created_date as period,
    country_last_touch as country,
    channel_group_last_touch as channel_group,
    channel_last_touch as channel,
    campaign_last_touch as campaign,
    ad_last_touch as ad,
    0.5 as weight
from {{ ref('fact_inbound_leads') }}
where converted_to_opp = 1