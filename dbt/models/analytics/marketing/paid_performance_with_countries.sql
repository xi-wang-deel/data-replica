{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"]
) }}

with final_heap_model as (
    (select
        period,
        country,
        channel,
        campaign,
        sum(case when category = 'attribution_uniques' then occurences end) as attribution_uniques,
        sum(case when category = 'attribution_demo_booked' then occurences end) as attribution_demo_booked,
        sum(case when category = 'attribution_demo_completed' then occurences end) as attribution_demo_completed,
        sum(case when category = 'attribution_sqo' then occurences end) as attribution_sqo,
        sum(case when category = 'attribution_closed_won' then occurences end) as attribution_closed_won
    from
        {{ ref('attribution_whole_funnel_countries') }}
    where
        period >= '2021-06-01'
        and channel in ('linkedin_paid_ads', 'google_paid_ads', 'facebook_paid_ads', 'bing_paid_ads', 'twitter_paid_ads')
    group by 1,2,3,4)
    union
    (select distinct
        day as period,
        country,
        channel,
        campaign_name as campaign,
        0 as attribution_uniques,
        0 as attribution_demo_booked,
        0 as attribution_demo_completed,
        0 as attribution_sqo,
        0 as attribution_closed_won
    from --transformation.dbt_attribution.stg_linkedin_campaign_day_country_aggr l
        {{ ref('stg_linkedin_campaign_day_country_aggr') }}
    ) --added to have not-available country for join later
    union
    (select distinct
        day as period,
        country,
        channel,
        campaign_name as campaign,
        0 as attribution_uniques,
        0 as attribution_demo_booked,
        0 as attribution_demo_completed,
        0 as attribution_sqo,
        0 as attribution_closed_won
    from --transformation.dbt_attribution.stg_twitter_campaign_day_country_aggr t
        {{ ref('stg_twitter_campaign_day_country_aggr') }}
    ) --added to have not-available country for join later
),

all_platform_data_google as (
    select *
    from {{ ref('stg_paid_campaign_day_country_aggr') }}
    where day >= '2021-06-01'
        and channel in ('google_paid_ads')
),

all_platform_data_other as (
    select *
    from {{ ref('stg_paid_campaign_day_country_aggr') }}
    where day >= '2021-06-01'
        and channel in ('linkedin_paid_ads', 'facebook_paid_ads', 'bing_paid_ads', 'twitter_paid_ads')
),

final as (
    select
        coalesce(a.day, b.day, final_heap_model.period)::date as day,
        coalesce(a.country, b.country, final_heap_model.country) as country,
        coalesce(a.channel, b.channel, final_heap_model.channel) as channel,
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
                when (coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%nam%' or coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) like '%NA%' or coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) like 'US%' or coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'RS_Prosp_FB_LAL1'
                        or coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) in (
                                    'Search_NonBranded_DSA_NAM-T1',
                                    'KB - Search - DSA - Hiring Guide - NAM',
                                    'Search_Brand_NAM-T1_BM',
                                    'Search_NonBranded_Payroll_NAM-T1_EM',
                                    'Display_Prospecting_Discovery_NAM-T1',
                                    'Search_NonBranded_International_NAM-T1_BM',
                                    'Search_NonBranded_Country-Hire_NAM-T2',
                                    'Search_NonBranded_International_NAM-T2_BM',
                                    'Search_Competitors_NAM-T1',
                                    'Search_Competitors_NAM-T2',
                                    'Search_Brand_NAM-T1_EM',
                                    'Search_Brand_NAM-T2_EM',
                                    'Search_NonBranded_International_NAM-T1_PM')) and coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) not ilike '%name%' then 'NAM'
                when (coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%apac%' or coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike 'SG%'
                        or coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) in (
                                    'Search_Competitors_Japan-JA',
                                    'Search_NonBranded_International_APAC-T1_BM',
                                    'Search_Brand_APAC-T2_EM',
                                    'Search_Brand_APAC-Japan-JA_EM',
                                    'Search_Brand_APAC-T2_BM',
                                    'Search_Competitors_APAC-T1',
                                    'Search_Brand_APAC-T1_BM',
                                    'Search_Brand_APAC-T1_EM',
                                    'Search_Competitors_APAC-T2',
                                    'Search_NonBranded_Country-Hire_APAC-T2',
                                    'Search_NonBranded_International_APAC-T2_BM')) then 'APAC'
                when (coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%emea%' or coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) like '%EU%' or coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) like 'UK%' or coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%baltic%'
                        or coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) in (
                                    'Estonia_Branding_FB_SeriesD',
                                    'Estonia_Branding_FB_PR',
                                    'Estonia_Branding_FB_Arileht-Article',
                                    '*KB - Search - Brand - UK_T1 - BMM',
                                    '**KB - Search - Brand - UK_T1 - EM',
                                    'Search_Brand_UK-T1_BM',
                                    'Latvia_FB_Branding_FB_PR-Launch',
                                    'Estonia_FB_Branding_FB_PR-Delfi-Apr22',
                                    'Estonia_FB_Branding_FB_PR-Postimees-May4',
                                    'Estonia_FB_Branding_FB_PR-Delfi-Apr26',
                                    'Lithuania_FB_Awareness_PR-Coverage',
                                    'Lithuania_Branding_FB_Delfi2',
                                    'Sweden_Branding_FB_Launch-Event-Feb22',
                                    'Search_Competitors_EMEA-T1',
                                    'Search_Brand_EMEA-T1_EM',
                                    '*KB - Search - NonBranded - DSA - EMEA_T1',
                                    'UK_Search_NonBranded',
                                    'Search_NonBranded_International_EMEA-T2_BM',
                                    '**KB - Search - Brand - EMEA_T1 - EM Home Page vs Inbound General - EMEA',
                                    'Display_Prospecting_Discovery_EMEA-T1',
                                    'KB - Search - Brand - EMEA - EM',
                                    '*KB - Search_Competitors_EMEA_T2_Broad',
                                    '*KB - Search_Competitors_EMEA_T1_Broad',
                                    '*KB - Search - NonBranded - International_Payroll - EMEA_T2',
                                    'Search_NonBranded_Country-Hire_EMEA-T1',
                                    'Search_Brand_EMEA-T2_EM',
                                    'Search_Brand_EMEA-T2_BM',
                                    'Search_NonBranded_International_EMEA-T1_BM',
                                    'Search_NonBranded_International_EMEA-T3_BM',
                                    'Search_NonBranded_Payroll_EMEA-T1',
                                    'Search_Brand_EMEA-T1_BM',
                                    'Search_NonBranded_Payroll_EMEA_es',
                                    'Search_Competitors_EMEA-T2',
                                    'Search_NonBranded_International_EMEA-T2_PM',
                                    '*KB - Search - NonBranded - International_Payroll - EMEA_T1',
                                    'Search_Brand_EMEA-UKI_EM',
                                    'Search_NonBranded_Country-Hire_EMEA-T2',
                                    'Search_Brand_EMEA-T1_BMM-RLSA')) then 'EMEA'
                when (coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%africa%' or coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) like '%SA%'
                        or coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) in (
                                    '*KB - Search - NonBranded - Country Hire - AFRICA_T1',
                                    'Search_Competitors_Africa-T1',
                                    'Search_Brand_AFRICA-T1_BM',
                                    'Search_NonBranded_International_AFRICA-T1_EM',
                                    'Search_NonBranded_International_AFRICA-T1_BM',
                                    'Search_Brand_AFRICA-T1_EM' )) then 'Africa'
                when (coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%latam%' or coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%brazil%' or coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%mexico%'
                        or coalesce(a.campaign_name,b.campaign_name,final_heap_model.campaign) in (
                                    'Search_Brand_LATAM_Chil-Peru_BM_es',
                                    'Search_NonBranded_Payroll_LATAM_es',
                                    'Search_NonBranded_International_LATAM_Chil-Peru_BM_es',
                                    '*KB - Search - Brand - LATAM_T1 - BMM(eng)',
                                    'Search_NonBranded_Payroll_LATAM-Mexico_es',
                                    'Search_Competitors_LATAM_br',
                                    '*KB - Search - Brand - LATAM_T2 - BMM(eng)',
                                    'Search_NonBranded_International_LATAM_Central-Carib_BM_es',
                                    'Search - NonBranded - International - LATAM_T1_Broad',
                                    'KB - Search - Brand - LATAM_T1 - EM (es)',
                                    'Search_Brand_LATAM-T1_EM-eng',
                                    'Search_Competitors_LATAM-T1_eng')) then 'LATAM'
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
                                    'KB - Website Visitors L60 - Demo Page  - Static_A/BtestV1',
                                    'Display_Discovery_Remarketing',
                                    'Display_Discovery_Remarketing',
                                    'KB_Display_Remarketing_WW',
                                    'RS%20_FB_RTG_Top5OnSite',
                                    'KB - Video - Remarketing',
                                    'WW_Search_Competitors')
                then 'Worldwide'
                else 'not_matched'
            end as campaign_region,
        coalesce(a.clicks, b.clicks, 0) as clicks,
        coalesce(a.impressions, b.impressions, 0) as impressions,
        coalesce(a.amount_usd, b.amount_usd, 0) as spend,
        coalesce(final_heap_model.attribution_uniques, 0) as uniques,
        coalesce(final_heap_model.attribution_demo_booked, 0) as demos_booked,
        coalesce(final_heap_model.attribution_demo_completed, 0) as demos_completed,
        coalesce(final_heap_model.attribution_sqo, 0) as sqos,
        coalesce(final_heap_model.attribution_closed_won, 0) as closed
    from
        final_heap_model
        full outer join all_platform_data_other a
            on a.day::date = final_heap_model.period::date
            and a.campaign_name = final_heap_model.campaign
            and a.country = final_heap_model.country
        full outer join all_platform_data_google b
            on b.day::date = final_heap_model.period::date
            and b.campaign_id::text = final_heap_model.campaign::text
            and b.country = final_heap_model.country
    order by 1 desc, 2, 4 desc
)

select
    {{ dbt_utils.surrogate_key(['day', 'country', 'channel', 'campaign', 'campaign_type', 'campaign_region']) }} as pk,
    day,
    country,
    channel,
    campaign,
    campaign_type,
    case when campaign ilike '%^_SC^_%' escape '^' then 'LinkedIn Image Ad'
         when campaign ilike '%^_SV^_%' escape '^' then 'LinkedIn Video Ad'
         when campaign ilike '%^_Msg^_%' escape '^' then 'LinkedIn Message Ad'
         when campaign ilike '%^_Conversation^_%' escape '^' or campaign ilike '%^_Conversations^_%' escape '^' then 'LinkedIn Conversation Ad'
         when campaign ilike '%^_TXT^_%' escape '^' then 'LinkedIn Text Ad'
         when campaign ilike '%^_Carousel^_%' escape '^' or campaign ilike '%^-Carousel^_%' escape '^' then 'LinkedIn Carousel Ad'
         when campaign ilike '%^-LGF^_%' escape '^' or campaign ilike '%^_LGF^_%' escape '^' then 'LinkedIn Lead Gen Form'
         when campaign ilike '%^_FB^_%' escape '^' then 'Facebook Image & Video Ads'
         when channel = 'facebook_paid_ads' then 'Facebook Image & Video Ads'
         else 'other'
    end as ad_type,
    case
        when campaign_type in ('prospecting', 'search-brand', 'retargeting', 'search-nonbrand') then 'acquisition'
        when campaign_type in ('branding', 'events', 'jobs') then 'awareness'
        when campaign_type in ('download', 'calculate', 'traffic', 'webinar') then 'consideration'
        else 'other'
    end as campaign_group,
    campaign_region,
    clicks,
    impressions,
    spend,
    uniques,
    demos_booked,
    demos_completed,
    sqos,
    closed
from final
