{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags=["seed", "attribution_model", "marketing"]
) }}

with platform_camp_raw as (
    select distinct
        campaign_name,
        campaign_id,
        channel
    from
        {{ ref('stg_paid_campaign_day_aggr') }}
        --transformation.dbt_attribution.stg_paid_campaign_day_aggr
),

platform_camp_type_region as (
    select
        campaign_name,
        campaign_id,
        channel,
        --paid_performance
        case
            when campaign_name = 'no_name_provided' then 'not_matched'
            when (campaign_name ilike '%nam%' or campaign_name like '%NA%' or campaign_name like 'US%' or
                  campaign_name = 'RS_Prosp_FB_LAL1') and campaign_name not ilike '%name%' then 'NAM'
            when (campaign_name ilike '%apac%' or campaign_name ilike 'SG%') then 'APAC'
            when (campaign_name ilike '%emea%' or campaign_name like '%EU%' or campaign_name like 'UK%' or campaign_name ilike '%baltic%')
                then 'EMEA'
            when (campaign_name ilike '%africa%' or campaign_name like '%SA%') then 'Africa'
            when (campaign_name ilike '%latam%' or campaign_name ilike '%brazil%' or campaign_name ilike '%mexico%') then 'LATAM'
            when campaign_name ilike '%ww%' then 'Worldwide'
            when campaign_name ilike '%row%' then 'Rest of World'
            when campaign_name in ('RS+_FB_RTG_Top5OnSite',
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
                              'OOH+Test+Ad+Set')
                then 'Worldwide'
            else 'not_matched'
        end as campaign_region,
        case
            when channel = 'google_paid_ads' and campaign_name ilike '%brand%' and campaign_name ilike '%search%' and
                 campaign_name not ilike '%non%' then 'search-brand'
            when channel = 'google_paid_ads' and campaign_name ilike '%search%' then 'search-nonbrand'
            when channel = 'bing_paid_ads' and campaign_name ilike '%brand%' and campaign_name ilike '%search%' and
                 campaign_name not ilike '%non%' then 'search-brand'
            when channel = 'bing_paid_ads' and campaign_name ilike '%search%' then 'search-nonbrand'
            when campaign_name ilike '%prosp%' then 'prospecting'
            when campaign_name ilike '%retarget%' or campaign_name ilike '%rtg%' or campaign_name ilike '%remarket%' then 'retargeting'
            when campaign_name ilike '%brand%' then 'branding'
            when campaign_name ilike '%awareness%' then 'branding'
            when campaign_name = 'Full Video' then 'branding'
            when campaign_name ilike '%events%' then 'events'
            when campaign_name ilike '%job-posting%' then 'jobs'
            when campaign_name ilike '%calculate%' then 'calculate'
            when campaign_name ilike '%download%' then 'download'
            when campaign_name ilike '%traffic%' then 'traffic'
            when campaign_name ilike '%webinar%' then 'webinar'
            when campaign_name = 'KB - Website Visitors L60 - Demo Page  - Static' then 'retargeting'
            when campaign_name = 'KB+-+Website+Visitors+L60+-+Demo+Page++-+Static' then 'retargeting'
            when campaign_name = 'KB - Job Titles - Conversation Ads - NA' then 'prospecting'
            when campaign_name = 'KB - Target List - Conversation Ads - NA' then 'prospecting'
            when campaign_name = 'Website Conversions - Jan 19th - Non list' then 'prospecting'
            when campaign_name = 'Website conversions - Jan 19, 2021' then 'prospecting'
            else 'other'
        end as campaign_type
    from
        platform_camp_raw
)

select
    campaign_name,
    campaign_id,
    channel,
    campaign_region,
    campaign_type,
    --paid_performance
    case
        when campaign_type in ('prospecting', 'search-brand', 'retargeting', 'search-nonbrand') then 'acquisition'
        when campaign_type in ('branding', 'events', 'jobs') then 'awareness'
        when campaign_type in ('download', 'calculate', 'traffic', 'webinar') then 'consideration'
        else 'other'
    end as campaign_group
from
    platform_camp_type_region