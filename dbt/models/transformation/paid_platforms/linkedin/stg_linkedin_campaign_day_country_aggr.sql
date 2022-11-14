{{ config({
    "schema": "attribution",
    "tags": ["linkedin", "att_model"]
  })
}}

with camp_results_by_member_country as (
    select
        date_trunc('day',abc.day) as day,
        g.value as country,
        abc.campaign_id,
        lcd.campaign_name,
        'linkedin' as channel_group,
        'linkedin_paid_ads' as channel,
        sum(coalesce(abc.clicks,0)) as clicks,
        sum(coalesce(abc.impressions,0)) as impressions,
        --sum(coalesce(abc.total_engagements,0)) as engagements,
        --sum(coalesce(abc.external_website_post_click_conversions,0)) as conversions,
        sum(coalesce(abc.cost_in_usd,0)) as amount_usd
    from --raw.linkedin_ads.ad_analytics_by_member_country abc
        {{ source('linkedin_ads', 'ad_analytics_by_member_country') }} abc
    left join --raw.linkedin_ads.geo g
        {{ source('linkedin_ads', 'geo') }} g
        on abc.member_country = g.id
    left join --transformation.dbt_attribution.stg_linkedin_campaign_day_aggr lcd
         {{ ref('stg_linkedin_campaign_day_aggr') }} lcd
        on abc.day = lcd.day
        and abc.campaign_id = lcd.campaign_id
    group by 1,2,3,4
),

campaign_name_id_match as (
    select distinct
        id as campaign_id,
        name as campaign_name
    from --raw.linkedin_ads.campaign_history
        {{ source('linkedin_ads', 'campaign_history') }}
    qualify row_number() over (partition by id order by last_modified_time desc) = 1
),

sum_camp_results_country_member as (
    select
        cmc.day,
        cmc.channel_group,
        cmc.channel,
        cmc.campaign_id,
        sum(cmc.clicks) as clicks,
        sum(cmc.impressions) as impressions,
        --sum(cmc.engagements) as engagements,
        --sum(cmc.conversions) as conversions,
        sum(cmc.amount_usd) as amount_usd
    from camp_results_by_member_country cmc
    group by 1,2,3,4
)

select
    crmc.day,
    crmc.country,
    crmc.campaign_id::varchar(256) as campaign_id,
    coalesce(crmc.campaign_name, cnm.campaign_name) as campaign_name,
    crmc.channel_group,
    crmc.channel,
    sum(crmc.clicks) as clicks,
    sum(crmc.impressions) as impressions,
    sum(crmc.amount_usd) as amount_usd
from camp_results_by_member_country crmc
left join campaign_name_id_match cnm
    on crmc.campaign_id = cnm.campaign_id
group by 1,2,3,4,5,6
union
select
    lcd.day,
    'linkedin' as country,
    lcd.campaign_id::varchar(256) as campaign_id,
    lcd.campaign_name,
    'linkedin' as channel_group,
    lcd.channel,
    sum(coalesce(lcd.clicks,0)) - sum(coalesce(sccm.clicks,0)) as clicks,
    sum(coalesce(lcd.impressions,0)) - sum(coalesce(sccm.impressions,0)) as impressions,
    --sum(lcd.engagements) - sum(sccm.engagements) as engagements,
    --sum(lcd.conversions) - sum(sccm.conversions) as conversions,
    sum(coalesce(lcd.amount_usd,0)) - sum(coalesce(sccm.amount_usd,0)) as amount_usd
from --transformation.dbt_attribution.stg_linkedin_campaign_day_aggr lcd
     {{ ref('stg_linkedin_campaign_day_aggr') }} lcd
left join sum_camp_results_country_member sccm
    on lcd.day = sccm.day
    and lcd.campaign_id = sccm.campaign_id
group by 1,2,3,4,5,6