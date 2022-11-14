{{ config({
    "schema": "attribution",
    "tags": ["linkedin", "att_model"]
  })
}}


with ad_id_name_base_heap as (
    select
        split_part(split_part(landing_page_query, 'hsa_ad=', 2), '&', 1) as ad_id,
        split_part(split_part(landing_page_query, 'utm_content=', 2), '&', 1) as ad_name,
        max(time)::timestamp as last_usage_time
    from --heap_raw.heap.sessions
        {{ source('heap','sessions') }}
    where utm_source = 'linkedin'
        and landing_page_query ilike '%hsa_ad%'
    group by 1,2
),

ad_id_name_base as (
    select
        ad_id,
        ad_name,
        last_usage_time
    from ad_id_name_base_heap
    union
    select
        creative_id::varchar as ad_id,
        creative_name as ad_name,
        _fivetran_synced::timestamp as last_usage_time
    from --raw.google_sheets.linkedin_creative_id
        {{ source('google_sheets', 'linkedin_creative_id') }}
    where creative_id not in (select distinct ad_id from ad_id_name_base_heap)
),

ad_id_name as (
    select
        ad_id,
        last_value(ad_name) over (partition by ad_id order by last_usage_time) as ad_name
    from ad_id_name_base
    where ad_id is not null
        and ad_id != ''
),

creative_id_campaign_id as (
    select distinct
        id as creative_id,
        campaign_id as campaign_id
    from --raw.linkedin_ads.creative_history
        {{ source('linkedin_ads', 'creative_history') }}
    qualify row_number() over (partition by id order by last_modified_time desc) = 1
),

campaign_id_name as (
    select distinct
        id as campaign_id,
        name as campaign_name
    from --raw.linkedin_ads.campaign_history
        {{ source('linkedin_ads', 'campaign_history') }}
    qualify row_number() over (partition by id order by last_modified_time desc) = 1
),

creative_id_campaign_name as (
    select distinct
        ci.creative_id,
        cn.campaign_name
    from creative_id_campaign_id ci
    left join campaign_id_name cn
        on ci.campaign_id = cn.campaign_id
)

select
    date_trunc('day', abc.day)::date as day,
    ain.ad_name,
    cn.campaign_name,
    'linkedin' as channel_group,
    'linkedin_paid_ads' as channel,
    sum(coalesce(abc.impressions, 0)) as impressions,
    sum(coalesce(abc.clicks, 0)) as clicks,
    sum(coalesce(abc.total_engagements, 0)) as engagements,
    sum(coalesce(abc.external_website_post_click_conversions, 0)) as conversions,
    sum(coalesce(abc.cost_in_usd, 0)) as amount_usd
from --raw.linkedin_ads.ad_analytics_by_creative abc
    {{ source('linkedin_ads', 'ad_analytics_by_creative') }} abc
left join ad_id_name ain
    on abc.creative_id = ain.ad_id
left join creative_id_campaign_name cn
    on abc.creative_id = cn.creative_id
where ain.ad_name is not null
group by 1,2,3