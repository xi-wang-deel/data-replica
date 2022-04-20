{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"]
) }}

with final_heap_model as (
    select *
    --FROM TRANSFORMATION.DBT_ATTRIBUTION.ATTRIBUTION_WHOLE_FUNNEL_PIVOT
    from {{ ref('attribution_whole_funnel_pivot') }}
    where
        period >= '2021-06-01'
        and channel in ('linkedin_paid_ads', 'google_paid_ads', 'facebook_paid_ads', 'bing_paid_ads', 'twitter_paid_ads', 'g2')--, 'quora_paid_ads', 'capterra')
    order by 1 desc
),

all_platform_data as (
    select *
    --FROM TRANSFORMATION.DBT_ATTRIBUTION.STG_PAID_CAMPAIGN_DAY_AGGR
    from {{ ref('stg_paid_campaign_day_aggr') }}
    where day >= '2021-06-01'
),

all_platform_data_channels as (
    select * 
    from all_platform_data 
    where channel in ('linkedin_paid_ads', 'facebook_paid_ads', 'bing_paid_ads', 'twitter_paid_ads', 'capterra', 'quora_paid_ads')
),

all_platform_data_google as (
    select * 
    from all_platform_data 
    where channel in ('google_paid_ads')
),

final as (
    select
        coalesce(a.day,b.day,final_heap_model.period)::date as day,
        coalesce(a.channel,b.channel,final_heap_model.channel) as channel,
        coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign,'campaign_not_available') as campaign,
        case
            when coalesce(a.channel,b.channel,final_heap_model.channel) = 'google_paid_ads' and coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%brand%' and coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%search%' and coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) not ilike '%non%'
                then 'search-brand'
            when coalesce(a.channel,b.channel,final_heap_model.channel) = 'google_paid_ads' and coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%search%'
                then 'search-nonbrand'
            when coalesce(a.channel,b.channel,final_heap_model.channel) = 'bing_paid_ads' and coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%brand%' and coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%search%' and coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) not ilike '%non%'
                then 'search-brand'
            when coalesce(a.channel,b.channel,final_heap_model.channel) = 'bing_paid_ads' and coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%search%'
                then 'search-nonbrand'
            when coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%prosp%'
                then 'prospecting'
            when coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%retarget%'
                or coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%rtg%'
                or coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%remarket%'
                then 'retargeting'
            when coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%brand%'
                then 'branding'
            when coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%awareness%'
                then 'branding'
            when coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'Full Video'
                then 'branding'
            when coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%events%'
                then 'events'
            when coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%job-posting%'
                then 'jobs'
            when coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%calculate%'
                then 'calculate'
            when coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%download%'
                then 'download'
            when coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%traffic%'
                then 'traffic'
            when coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%webinar%'
                then 'webinar'
            when coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'KB - Website Visitors L60 - Demo Page  - Static'
                then 'retargeting'
            when coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'KB+-+Website+Visitors+L60+-+Demo+Page++-+Static'
                then 'retargeting'
            when coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'KB - Job Titles - Conversation Ads - NA'
                then 'prospecting'
            when coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'KB - Target List - Conversation Ads - NA'
                then 'prospecting'
            when coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'Website Conversions - Jan 19th - Non list'
                then 'prospecting'
            when coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'Website conversions - Jan 19, 2021'
                then 'prospecting'
            else 'other'
            end as campaign_type,
            case
                when coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'no_name_provided' then 'not_matched'
                when (coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%nam%' or coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) like '%NA%' or coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) like 'US%' or coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'RS_Prosp_FB_LAL1') and coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) not ilike '%name%' then 'NAM'
                when (coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%apac%' or coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike 'SG%') then 'APAC'
                when (coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%emea%' or coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) like '%EU%' or coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) like 'UK%' or coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%baltic%'
                        or coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) in (
                                    'Estonia_Branding_FB_SeriesD',
                                    'Estonia_Branding_FB_PR',
                                    'Estonia_Branding_FB_Arileht-Article',
                                    '*KB - Search - Brand - UK_T1 - BMM',
                                    '**KB - Search - Brand - UK_T1 - EM')) then 'EMEA'
                when (coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%africa%' or coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) like '%SA%') then 'Africa'
                when (coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%latam%' or coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%brazil%' or coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%mexico%') then 'LATAM'
                when coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%row%' then 'Rest of World'
                when coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%ww%'
                        or coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) in (
                                    'RS+_FB_RTG_Top5OnSite',
                                    'FB_OOHTest_LAL_June2021+-+Version+B',
                                    'FB_OOHTest_LAL_June2021 - Version A',
                                    'RS _FB_RTG_Top5OnSite',
                                    'Full Video_Awareness',
                                    'FB_OOHTest_LAL_June2021+-+Version+C',
                                    'RfH-Conference_LI_2021',
                                    'RfH-Conference_FB_2021',
                                    'KB - Website Visitors L60 - Demo Page  - Static',
                                    'Full+Video_Awareness',
                                    'OOH+Test',
                                    'Tier2_Prospecting_Conversions',
                                    'KB - Discovery -Remarketing',
                                    'KB_Retargeting_Conversations_Ads',
                                    'RS_FB_RTG_Request',
                                    'RS_FB_RTG_EngagedPost',
                                    'Website conversions - Jan 19, 2021',
                                    'LI_OOHCreative-Test_June2021',
                                    'FB_OOHTest_LAL_June2021 - Version B',
                                    'FB_OOHTest_LAL_June2021 - Version D',
                                    'FB_OOHTest_LAL_June2021+-+Version+D',
                                    'Website Conversions - Jan 19th - Non list',
                                    'KB+-+Website+Visitors+L60+-+Demo+Page++-+Static',
                                    'Brand awareness - May 21, 2021',
                                    'FB_OOHTest_LAL_June2021',
                                    'FB_OOHTest_LAL_June2021 - Version C',
                                    'OOH+Test+Ad+Set',
                                    'RS_FB_RTG_EngagedPost_A/BtestV2',
                                    'RS_FB_RTG_EngagedPost_A/BtestV1',
                                    'KB - Website Visitors L60 - Demo Page  - Static_A/BtestV2',
                                    'KB - Website Visitors L60 - Demo Page  - Static_A/BtestV1')
                then 'Worldwide'
                else 'not_matched'
            end as campaign_region,
        coalesce(a.clicks,b.clicks,0) as clicks,
        coalesce(a.impressions,b.impressions,0) as impressions,
        coalesce(a.conversions,b.conversions,0) as conversions,
        coalesce(a.amount_usd,b.amount_usd,0) as spend,
        coalesce(final_heap_model.attribution_uniques,0) as uniques,
        coalesce(final_heap_model.attribution_leads,0) as leads,
        coalesce(final_heap_model.attribution_demo_booked,0) as demos_booked,
        coalesce(final_heap_model.attribution_demo_completed,0) as demos_completed,
        coalesce(final_heap_model.attribution_sqo,0) as sqos,
        coalesce(final_heap_model.attribution_closed_won,0) as closed
    from
        final_heap_model
        full outer join all_platform_data_channels a
            on a.day::date = final_heap_model.period::date
            and a.campaign_name = final_heap_model.campaign
        full outer join all_platform_data_google b
            on b.day::date = final_heap_model.period::date
            and b.campaign_id::text = final_heap_model.campaign::text
    order by 1 desc,2,4 desc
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
    group by
        campaign
),

last_day_with_conversion as (
    select
        channel,
        campaign,
        max(day) as last_conversion_day
    from final
    where demos_booked > 0
    group by 1,2
)

select
    f.day,
    f.channel,
    f.campaign,
    f.campaign_type,
    case
        when f.campaign_type in ('prospecting', 'search-brand', 'retargeting', 'search-nonbrand') then 'acquisition'
        when f.campaign_type in ('branding', 'events', 'jobs') then 'awareness'
        when f.campaign_type in ('download', 'calculate', 'traffic', 'webinar') then 'consideration'
        else 'other'
    end as campaign_group,
    f.campaign_region,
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
    f.conversions,
    f.spend,
    sum(f.spend) over (partition by f.channel, f.campaign order by f.day asc rows unbounded preceding) as cumulative_spend,
    f.uniques,
    f.leads,
    f.demos_booked,
    sum(f.demos_booked) over (partition by f.channel, f.campaign order by f.day asc rows unbounded preceding) as cumulative_demos_booked,
    f.demos_completed,
    f.sqos,
    sum(f.sqos) over (partition by f.channel, f.campaign order by f.day asc rows unbounded preceding) as cumulative_sqos,
    f.closed,
    cumulative_spend - sum(case when f.day <= coalesce(ldwc.last_conversion_day, fdoc.first_day) then f.spend else 0 end) over (partition by f.channel, f.campaign order by f.day asc rows unbounded preceding) as spend_since_latest_conversion,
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
order by 2,3,1
