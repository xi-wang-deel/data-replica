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
        and channel in ('linkedin_paid_ads', 'google_paid_ads', 'facebook_paid_ads', 'bing_paid_ads', 'twitter_paid_ads')--, 'quora_paid_ads', 'capterra')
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

resources_downloaded as (
    select
        DATE_TRUNC(day, submitted_at)::date as day,
        channel,
        campaign,
        SUM(resource_downloaded) as resources_downloaded
    --from analytics.dbt_marketing.resource_downloads_attribution
    from {{ ref('resource_downloads_attribution') }}
    group by 1,2,3
),

final as (
    select
        COALESCE(a.day,b.day,final_heap_model.period)::date as day,
        COALESCE(a.channel,b.channel,final_heap_model.channel) as channel,
        COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign,'campaign_not_available') as campaign,
        case
            when COALESCE(a.channel,b.channel,final_heap_model.channel) = 'google_paid_ads' and COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%brand%' and COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%search%' and COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) not ilike '%non%'
                then 'search-brand'
            when COALESCE(a.channel,b.channel,final_heap_model.channel) = 'google_paid_ads' and COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%search%'
                then 'search-nonbrand'
            when COALESCE(a.channel,b.channel,final_heap_model.channel) = 'bing_paid_ads' and COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%brand%' and COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%search%' and COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) not ilike '%non%'
                then 'search-brand'
            when COALESCE(a.channel,b.channel,final_heap_model.channel) = 'bing_paid_ads' and COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%search%'
                then 'search-nonbrand'
            when COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%prosp%'
                then 'prospecting'
            when COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%retarget%'
                or COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%rtg%'
                or COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%remarket%'
                then 'retargeting'
            when COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%brand%'
                then 'branding'
            when COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%awareness%'
                then 'branding'
            when COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'Full Video'
                then 'branding'
            when COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%events%'
                then 'events'
            when COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%job-posting%'
                then 'jobs'
            when COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%calculate%'
                then 'calculate'
            when COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%download%'
                then 'download'
            when COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%traffic%'
                then 'traffic'
            when COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%webinar%'
                then 'webinar'
            when COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'KB - Website Visitors L60 - Demo Page  - Static'
                then 'retargeting'
            when COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'KB+-+Website+Visitors+L60+-+Demo+Page++-+Static'
                then 'retargeting'
            when COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'KB - Job Titles - Conversation Ads - NA'
                then 'prospecting'
            when COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'KB - Target List - Conversation Ads - NA'
                then 'prospecting'
            when COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'Website Conversions - Jan 19th - Non list'
                then 'prospecting'
            when COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'Website conversions - Jan 19, 2021'
                then 'prospecting'
            else 'other'
            end as campaign_type,
            case
                when COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'no_name_provided' then 'not_matched'
                when (COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%nam%' or COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) like '%NA%' or COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) like 'US%' or COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'RS_Prosp_FB_LAL1'
                        or COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) in (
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
                                    'Search_NonBranded_International_NAM-T1_PM')) and COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) not ilike '%name%' then 'NAM'
                when (COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%apac%' or COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike 'SG%'
                        or COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) in (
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
                when (COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%emea%' or COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) like '%EU%' or COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) like 'UK%' or COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%baltic%'
                        or COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) in (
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
                when (COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%africa%' or COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) like '%SA%'
                        or COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) in (
                                    '*KB - Search - NonBranded - Country Hire - AFRICA_T1',
                                    'Search_Competitors_Africa-T1',
                                    'Search_Brand_AFRICA-T1_BM',
                                    'Search_NonBranded_International_AFRICA-T1_EM',
                                    'Search_NonBranded_International_AFRICA-T1_BM',
                                    'Search_Brand_AFRICA-T1_EM' )) then 'Africa'
                when (COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%latam%' or COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%brazil%' or COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%mexico%'
                        or COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) in (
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
                when COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%row%' then 'Rest of World'
                when COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ilike '%ww%'
                        or COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) in (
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
        COALESCE(a.clicks,b.clicks,0) as clicks,
        COALESCE(a.impressions,b.impressions,0) as impressions,
        COALESCE(a.engagements,b.engagements,0) as engagements,
        COALESCE(a.conversions,b.conversions,0) as conversions,
        COALESCE(a.amount_usd,b.amount_usd,0) as spend,
        COALESCE(final_heap_model.attribution_uniques,0) as uniques,
        COALESCE(final_heap_model.attribution_leads,0) as leads,
        COALESCE(final_heap_model.attribution_demo_booked,0) as demos_booked,
        COALESCE(final_heap_model.attribution_demo_completed,0) as demos_completed,
        COALESCE(final_heap_model.attribution_sqo,0) as sqos,
        COALESCE(final_heap_model.attribution_closed_won,0) as closed,
        COALESCE(dg.resources_downloaded, dr.resources_downloaded, 0) as resources_downloaded
    from
        final_heap_model
        full outer join all_platform_data_channels a
            on a.day::date = final_heap_model.period::date
            and a.campaign_name = final_heap_model.campaign
        full outer join all_platform_data_google b
            on b.day::date = final_heap_model.period::date
            and b.campaign_id::text = final_heap_model.campaign::text
        left join resources_downloaded dg
            on dg.day = COALESCE(a.day,b.day,final_heap_model.period)::date
            and dg.channel = COALESCE(a.channel,b.channel,final_heap_model.channel)
            and dg.campaign::text = COALESCE(b.campaign_id::text,final_heap_model.campaign::text)
        left join resources_downloaded dr
        on dr.day = COALESCE(a.day,b.day,final_heap_model.period)::date
        and dr.channel = COALESCE(a.channel,b.channel,final_heap_model.channel)
        and dr.campaign = COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign,'campaign_not_available')
    order by 1 desc,2,4 desc
),

first_day_of_campaign as (
    select
        channel,
        campaign,
        MIN(day) as first_day
    from final
    group by 1,2
),

last_day_with_spend as (
    select
        campaign,
        MAX(day) as last_paid_day
    from final
    where spend != 0
    group by
        campaign
),

last_day_with_conversion as (
    select
        channel,
        campaign,
        MAX(day) as last_conversion_day
    from final
    where demos_booked > 0
    group by 1,2
),

final_table as (
    select
        f.day,
        f.channel,
        f.campaign,
        f.campaign_type,
        case when f.campaign ilike '%^_SC^_%' escape '^' then 'LinkedIn Image Ad'
             when f.campaign ilike '%^_SV^_%' escape '^' then 'LinkedIn Video Ad'
             when f.campaign ilike '%^_Msg^_%' escape '^' then 'LinkedIn Message Ad'
             when f.campaign ilike '%^_Conversation^_%' escape '^' or f.campaign ilike '%^_Conversations^_%' escape '^' then 'LinkedIn Conversation Ad'
             when f.campaign ilike '%^_TXT^_%' escape '^' then 'LinkedIn Text Ad'
             when f.campaign ilike '%^_FB^_%' escape '^' then 'Facebook Image & Video Ads'
             when f.campaign ilike '%^_Carousel^_%' escape '^' or f.campaign ilike '%^-Carousel^_%' escape '^' then 'LinkedIn Carousel Ad'
             when f.campaign ilike '%^-LGF^_%' escape '^' or f.campaign ilike '%^_LGF^_%' escape '^' then 'LinkedIn Lead Gen Form'
             when f.campaign in ('NAM_Prosp_Payroll-TTL-INT',
                                'NAM-T2_Prosp_Payroll-TTL-INT',
                                'EMEA-T1_Prosp_Payroll-TTL-INT',
                                'APAC-T1_Prosp_Payroll-TTL-INT',
                                'NAM_Refresh_AB_HiringInternationally-A',
                                'NAM_Refresh_AB_AnyoneAnywhere-B',
                                'NAM_Refresh_AB_AnyoneAnywhere-A',
                                'NAM_Refresh_AB_HiringInternationally-B',
                                'EMEA-T2_Prosp_Payroll-TTL-INT',
                                'EMEA-T3_Prosp_HR-TTL-INT',
                                'NAM_CB_Prosp_Core-Tags_All-SNR',
                                'EMEA-T1_CB_Prosp_Core-Industries_All',
                                'NAM_CB_Prosp_Core-Industries_All-SNR',
                                'NAM-T2_CB_Prosp_Core-Tags_All-SNR',
                                'NAM-T2_CB_Prosp_Core-Industries_All-SNR') then 'Facebook Image & Video Ads'
             else 'other'
        end as ad_type,
        case
            when f.campaign_type in ('prospecting', 'search-brand', 'retargeting', 'search-nonbrand') then 'acquisition'
            when f.campaign_type in ('branding', 'events', 'jobs') then 'awareness'
            when f.campaign_type in ('download', 'calculate', 'traffic', 'webinar') then 'consideration'
            else 'other'
        end as campaign_group,
        f.campaign_region,
        case
            when ldws.last_paid_day < CURRENT_DATE - 4
                then 'Inactive'
            when ldws.last_paid_day >= CURRENT_DATE - 4
                then 'Running'
            else 'No Spend'
        end as campaign_status,
        DATEDIFF('day', fdoc.first_day, f.day) as day_of_campaign,
        MAX(day_of_campaign) over (partition by f.channel, f.campaign) as latest_day_of_campaign,
        f.clicks,
        f.impressions,
        f.engagements,
        f.conversions,
        f.spend,
        SUM(f.spend)
            over (partition by f.channel, f.campaign order by f.day asc rows unbounded preceding) as cumulative_spend,
        f.uniques,
        f.leads,
        f.demos_booked,
        SUM(f.demos_booked)
            over (partition by f.channel, f.campaign order by f.day asc rows unbounded preceding) as cumulative_demos_booked,
        f.demos_completed,
        f.sqos,
        SUM(f.sqos)
            over (partition by f.channel, f.campaign order by f.day asc rows unbounded preceding) as cumulative_sqos,
        f.closed,
        f.resources_downloaded,
        cumulative_spend -
        SUM(case when f.day <= COALESCE(ldwc.last_conversion_day, fdoc.first_day) then f.spend else 0 end)
            over (partition by f.channel, f.campaign order by f.day asc rows unbounded preceding) as spend_since_latest_conversion,
        -- in some cases there is high spend because it's a main campaign but slight heap data lag
        -- so also require some time frame of high spend
        GREATEST(0, DATEDIFF('day', COALESCE(ldwc.last_conversion_day, fdoc.first_day),
                             f.day)) as days_since_latest_conversion,
        -- null if no spend, 0 if in the past, positive if after latest spend
        GREATEST(0, DATEDIFF('day', ldws.last_paid_day, f.day)) as days_since_latest_spend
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
                        from final_table
                        where channel = 'google_paid_ads'
                            and campaign rlike '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]')
)

select
    f.day,
    f.channel,
    COALESCE(case when f.campaign rlike '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]' then o.campaign_name
        else f.campaign end, 'campaign_not_available') as campaign,
    f.campaign_type,
    f.ad_type,
    f.campaign_group,
    f.campaign_region,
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
    f.leads,
    f.demos_booked,
    f.cumulative_demos_booked,
    f.demos_completed,
    f.sqos,
    f.cumulative_sqos,
    f.closed,
    f.resources_downloaded,
    f.spend_since_latest_conversion,
    f.days_since_latest_conversion,
    f.days_since_latest_spend
from final_table f
full outer join google_id_overwrite o
    on f.campaign = o.campaign_id::text
order by 2,3,1