{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"]
) }}

with final_heap_model as (
    select *
    from --transformation.dbt_attribution.attribution_whole_funnel_pivot
        {{ ref('attribution_whole_funnel_pivot') }}
    where
        period >= '2021-06-01'
        and channel in ('linkedin_paid_ads', 'google_paid_ads', 'facebook_paid_ads', 'bing_paid_ads', 'twitter_paid_ads', 'quora_paid_ads', 'capterra',
                        'reddit_paid_ads', 'natural_intelligence', 'peoplemanagingpeople', 'other_paid_ads', 'shortlister', 'tlnt', 'personnel-today',
                        'owler', 'fast-company-compass', 'financial-blind-spot', 'top-business-tech', 'startup-curated')
    order by 1 desc
),

all_platform_data as (
    select *
    from --transformation.dbt_attribution.stg_paid_campaign_day_aggr
        {{ ref('stg_paid_campaign_day_aggr') }}
    where day >= '2021-06-01'
),

all_platform_data_channels as (
    select *
    from all_platform_data
    where channel in ('linkedin_paid_ads', 'facebook_paid_ads', 'bing_paid_ads', 'twitter_paid_ads', 'quora_paid_ads', 'capterra', 'reddit_paid_ads',
                        'natural_intelligence', 'peoplemanagingpeople', 'other_paid_ads', 'shortlister', 'tlnt', 'personnel-today', 'owler',
                        'fast-company-compass', 'financial-blind-spot', 'top-business-tech', 'startup-curated')
),

all_platform_data_google as (
    select *
    from all_platform_data
    where channel in ('google_paid_ads')
),

resources_downloaded as (
    select
        date_trunc(day, submitted_at)::date as day,
        channel,
        campaign,
        sum(resource_downloaded) as resources_downloaded
    from --analytics.dbt_marketing.resource_downloads_attribution
        {{ ref('resource_downloads_attribution') }}
    group by 1,2,3
),

final as (
select
    coalesce(a.day, b.day, fhm.period)::date as day,
    coalesce(a.channel, b.channel, fhm.channel) as channel,
    coalesce(a.campaign_name, b.campaign_name, fhm.campaign, 'campaign_not_available') as campaign,
    coalesce(a.clicks, b.clicks, 0) as clicks,
    coalesce(a.impressions, b.impressions, 0) as impressions,
    coalesce(a.engagements, b.engagements, 0) as engagements,
    coalesce(a.conversions, b.conversions, 0) as conversions,
    coalesce(a.amount_usd, b.amount_usd, 0) as spend,
    coalesce(fhm.attribution_uniques, 0) as uniques,
    coalesce(fhm.attribution_object_created, 0) as object_created,
    coalesce(fhm.attribution_demo_booked, 0) as demo_booked,
    coalesce(fhm.attribution_demo_completed, 0) as demo_completed,
    coalesce(fhm.attribution_converted_to_opp, 0) as converted_to_opp,
    coalesce(fhm.attribution_opp_closed_won, 0) as opp_closed_won,
    coalesce(dg.resources_downloaded, dr.resources_downloaded, 0) as resources_downloaded
from
    final_heap_model as fhm
    full outer join all_platform_data_channels as a
        on a.day::date = fhm.period::date
        and a.channel = fhm.channel
        and a.campaign_name = fhm.campaign
    full outer join all_platform_data_google as b
        on b.day::date = fhm.period::date
        and b.campaign_id::text = fhm.campaign::text
    left join resources_downloaded as dg
        on dg.day = coalesce(a.day,b.day,fhm.period)::date
        and dg.channel = coalesce(a.channel,b.channel,fhm.channel)
        and dg.campaign::text = coalesce(b.campaign_id::text,fhm.campaign::text)
    left join resources_downloaded as dr
        on dr.day = coalesce(a.day,b.day,fhm.period)::date
        and dr.channel = coalesce(a.channel,b.channel,fhm.channel)
        and dr.campaign = coalesce(a.campaign_name,b.campaign_name,fhm.campaign,'campaign_not_available')
),

first_day_of_campaign as (
    select
        channel,
        campaign,
        min(day) as first_day
    from final
    group by 1,2
),

last_day_with_spend as (
    select
        campaign,
        max(day) as last_paid_day
    from final
    where spend != 0
    group by campaign
),

last_day_with_conversion as (
    select
        channel,
        campaign,
        max(day) as last_conversion_day
    from final
    where demo_booked > 0
    group by 1,2
),

final_table_base as (
select
    f.day,
    f.channel,
    f.campaign,
    case
        when ldws.last_paid_day < current_date - 4
            then 'Inactive'
        when ldws.last_paid_day >= current_date - 4
            then 'Running'
        else 'No Spend'
    end as campaign_status,
    datediff('day', fdoc.first_day, f.day) as day_of_campaign,
    max(day_of_campaign) over (partition by f.channel, f.campaign) as latest_day_of_campaign,
    f.clicks,
    f.impressions,
    f.engagements,
    f.conversions,
    f.spend,
    sum(f.spend) over (partition by f.channel, f.campaign order by f.day asc rows unbounded preceding) as cumulative_spend,
    f.uniques,
    f.object_created,
    f.demo_booked,
    sum(f.demo_booked) over (partition by f.channel, f.campaign order by f.day asc rows unbounded preceding) as cumulative_demo_booked,
    f.demo_completed,
    f.converted_to_opp,
    sum(f.converted_to_opp) over (partition by f.channel, f.campaign order by f.day asc rows unbounded preceding) as cumulative_converted_to_opp,
    f.opp_closed_won,
    f.resources_downloaded,
    cumulative_spend -
    sum(case when f.day <= coalesce(ldwc.last_conversion_day, fdoc.first_day) then f.spend else 0 end)
        over (partition by f.channel, f.campaign order by f.day asc rows unbounded preceding) as spend_since_latest_conversion,
    -- in some cases there is high spend because it's a main campaign but slight heap data lag
    -- so also require some time frame of high spend
    greatest(0, datediff('day', coalesce(ldwc.last_conversion_day, fdoc.first_day), f.day)) as days_since_latest_conversion,
    -- null if no spend, 0 if in the past, positive if after latest spend
    greatest(0, datediff('day', ldws.last_paid_day, f.day)) as days_since_latest_spend
from
    final f
    left join last_day_with_spend ldws
        on f.campaign = ldws.campaign
    left join first_day_of_campaign fdoc
        on f.channel = fdoc.channel
        and f.campaign = fdoc.campaign
    left join last_day_with_conversion ldwc
        on f.channel = ldwc.channel
        and f.campaign = ldwc.campaign
),

google_id_overwrite as (
    select distinct
        campaign_id,
        campaign_name
    from all_platform_data_google
    where campaign_id in (select distinct campaign
                        from final_table_base
                        where channel = 'google_paid_ads'
                            and campaign rlike '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]')
),

final_table as (
select
    f.day,
    f.channel,
    coalesce(o.campaign_name, f.campaign) as campaign,
    f.campaign_status,
    f.day_of_campaign,
    f.latest_day_of_campaign,
    f.clicks,
    f.impressions,
    f.engagements,
    f.conversions,
    f.spend,
    f.cumulative_spend,
    f.uniques,
    f.object_created,
    f.demo_booked,
    f.cumulative_demo_booked,
    f.demo_completed,
    f.converted_to_opp,
    f.cumulative_converted_to_opp,
    f.opp_closed_won,
    f.resources_downloaded,
    f.spend_since_latest_conversion,
    f.days_since_latest_conversion,
    f.days_since_latest_spend
from final_table_base f
left join google_id_overwrite o
    on f.campaign = o.campaign_id::text
)

select
    {{ dbt_utils.surrogate_key(['f.day', 'f.channel', 'f.campaign']) }} as pk,
    f.day,
    f.channel,
    f.campaign,
    coalesce(dc.campaign_type, 'not-matched') as campaign_type,
    coalesce(dc.campaign_group, 'not-matched') as campaign_group,
    coalesce(dc.ad_type, 'not-matched') as ad_type,
    coalesce(dc.campaign_region, 'not-matched') as campaign_region,
    concat(dc.campaign_region, '-', dc.campaign_tier) as tier,
    f.campaign_status,
    f.day_of_campaign,
    f.latest_day_of_campaign,
    f.spend_since_latest_conversion,
    f.days_since_latest_conversion,
    f.days_since_latest_spend,
    sum(f.clicks) as clicks,
    sum(f.impressions) as impressions,
    sum(f.engagements) as engagements,
    sum(f.conversions) as conversions,
    sum(f.spend) as spend,
    sum(case when dc.campaign_group = 'acquisition' then f.spend end) as spend_acq,
    sum(f.cumulative_spend) as cumulative_spend,
    sum(f.uniques) as uniques,
    sum(f.object_created) as object_created,
    sum(f.demo_booked) as demo_booked,
    sum(f.cumulative_demo_booked) as cumulative_demo_booked,
    sum(f.demo_completed) as demo_completed,
    sum(f.converted_to_opp) as converted_to_opp,
    sum(f.cumulative_converted_to_opp) as cumulative_converted_to_opp,
    sum(f.opp_closed_won) as opp_closed_won,
    sum(f.resources_downloaded) as resources_downloaded
from final_table f
left join --analytics.dbt_marketing.dim_campaign dc
        {{ ref('dim_campaign') }} as dc
    on dc.campaign_name = f.campaign
    and dc.channel = f.channel
group by 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15
order by 2,3,1