{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags=["seed", "attribution_model", "marketing"]
) }}

with platform_camp_raw as (
    (select distinct
        campaign_name,
        campaign_id,
        channel
    from
        {{ ref('stg_paid_campaign_day_aggr') }}
        --transformation.dbt_attribution.stg_paid_campaign_day_aggr
    )
    union
    (select distinct
        campaign_name,
        campaign_id,
        channel
    from
        {{ ref('stg_paid_campaign_day_country_aggr') }}
        --transformation.dbt_attribution.stg_paid_campaign_day_country_aggr
    )
    union
    (select distinct
        a.campaign as campaign_name,
        0::text as campaign_id,
        a.channel
    from --transformation.dbt_attribution.attribution_whole_funnel_pivot as a
        {{ ref('attribution_whole_funnel_pivot') }} as a
    left join --transformation.dbt_attribution.stg_paid_campaign_day_aggr c
        {{ ref('stg_paid_campaign_day_aggr') }} as c
        on a.campaign = c.campaign_name
        and a.channel = c.channel
    where c.campaign_name is null
        and a.channel in ('linkedin_paid_ads', 'google_paid_ads', 'facebook_paid_ads', 'bing_paid_ads', 'twitter_paid_ads', 'quora_paid_ads', 'capterra',
                        'reddit_paid_ads', 'natural_intelligence', 'peoplemanagingpeople', 'other_paid_ads', 'shortlister', 'tlnt', 'personnel-today',
                        'owler', 'fast-company-compass', 'financial-blind-spot', 'top-business-tech', 'startup-curated')
        and not (a.campaign rlike '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]')
        and (a.campaign is not null or a.campaign != '')
    )
),

platform_camp_raw_unique as (
    select distinct
        campaign_name,
        channel,
        last_value(campaign_id) over (partition by campaign_name, channel order by campaign_id) as campaign_id
    from platform_camp_raw
),

platform_camp_type_region as (
    select
        campaign_name,
        campaign_id,
        channel,
        --paid_performance
        case
            when campaign_name = 'no_name_provided' then 'not_matched'
            when (campaign_name ilike '%nam%' or campaign_name like '%NA%' or campaign_name like 'US%'
                    or campaign_name in (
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
                                    'Search_NonBranded_International_NAM-T1_PM',
                                    'RS_Prosp_FB_LAL1')) and campaign_name not ilike '%name%' then 'NAM'
            when (campaign_name ilike '%apac%' or campaign_name ilike 'SG%'
                    or campaign_name in (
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
            when campaign_name ilike '%emea%' or campaign_name like '%EU%' or campaign_name like 'UK%' or campaign_name ilike '%baltic%'
                    or campaign_name in (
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
                                    'Search_Brand_EMEA-T1_BMM-RLSA',
                                    'Estonia_Branding_FB_PR-Ohtuleht-Aug22',
                                    'Estonia_Branding_FB_PR-Foundme-Aug22 - Copy') then 'EMEA'
            when campaign_name ilike '%africa%' or campaign_name like '%SA%'
                    or campaign_name in (
                                    '*KB - Search - NonBranded - Country Hire - AFRICA_T1',
                                    'Search_Competitors_Africa-T1',
                                    'Search_Brand_AFRICA-T1_BM',
                                    'Search_NonBranded_International_AFRICA-T1_EM',
                                    'Search_NonBranded_International_AFRICA-T1_BM',
                                    'Search_Brand_AFRICA-T1_EM' ) then 'Africa'
            when campaign_name ilike '%latam%' or campaign_name ilike '%brazil%' or campaign_name ilike '%mexico%'
                    or campaign_name in (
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
                                    'Search_Competitors_LATAM-T1_eng') then 'LATAM'
            when campaign_name ilike '%ww%' or campaign_name ilike '%row%' then 'Worldwide'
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
                                    'WW_Search_Competitors',
                                    'RS_FB_RTG_EngagedPost_AB') then 'Worldwide'
            else 'not_matched'
        end as campaign_region,
        case when campaign_name like '%T1a%' or campaign_name like '%T1A%' then 'T1a'
             when campaign_name like '%T1b%' or campaign_name like '%T1B%' then 'T1b'
             when campaign_name like '%T1c%' or campaign_name like '%T1C%' then 'T1b'
             when campaign_name like '%T1%' then 'T1'
             when campaign_name like '%T2%' then 'T2'
             when campaign_name like '%T3%' then 'T3'
             --by region
             when campaign_name ilike 'NAM_%' then 'T1'
             --by subregion in LATAM
             when campaign_name ilike '%brazil%' or campaign_name like '%-BR_%' or campaign_name ilike '%mexico%' then 'T1'
             when campaign_name ilike '%Col-Bol-Ec%' or campaign_name ilike '%Chil-Peru%' or campaign_name ilike '%Central-Carib%' or campaign_name ilike '%ARG-UY-PY%' then 'T2'
             --by country name
            when campaign_name ilike '%United States%' then 'T1'
            when campaign_name ilike '%Canada%' then 'T1'
            when campaign_name ilike '%Antigua and Barbuda%' then 'T2'
            when campaign_name ilike '%Anguilla%' then 'T2'
            when campaign_name ilike '%Aruba%' then 'T2'
            when campaign_name ilike '%Bahamas%' then 'T2'
            when campaign_name ilike '%Barbados%' then 'T2'
            when campaign_name ilike '%Belize%' then 'T2'
            when campaign_name ilike '%Bermuda%' then 'T2'
            when campaign_name ilike '%Cayman Islands%' then 'T2'
            when campaign_name ilike '%Curaçao%' then 'T2'
            when campaign_name ilike '%Dominican Republic%' then 'T2'
            when campaign_name ilike '%Dominica%' then 'T2'
            when campaign_name ilike '%Grenada%' then 'T2'
            when campaign_name ilike '%Haiti%' then 'T2'
            when campaign_name ilike '%Jamaica%' then 'T2'
            when campaign_name ilike '%Puerto Rico%' then 'T2'
            when campaign_name ilike '%Sint Maarten (Dutch part)%' then 'T2'
            when campaign_name ilike '%Saint Kitts and Nevis%' then 'T2'
            when campaign_name ilike '%Saint Vincent and the Grenadines%' then 'T2'
            when campaign_name ilike '%Saint Lucia%' then 'T2'
            when campaign_name ilike '%Suriname%' then 'T2'
            when campaign_name ilike '%Turks and Caicos Islands%' then 'T2'
            when campaign_name ilike '%Trinidad and Tobago%' then 'T2'
            when campaign_name ilike '%Virgin Islands, British%' then 'T2'
            when campaign_name ilike '%Virgin Islands, U.S.%' then 'T2'
            when campaign_name ilike '%United States Minor Outlying Islands%' then 'T2'
            when campaign_name ilike '%France%' then 'T1a'
            when campaign_name ilike '%Germany%' then 'T1a'
            when campaign_name ilike '%United Kingdom%' then 'T1a'
            when campaign_name ilike '%Ireland%' then 'T1a'
            when campaign_name ilike '%Netherlands%' then 'T1a'
            when campaign_name ilike '%Israel%' then 'T1a'
            when campaign_name ilike '%Belgium%' then 'T1a'
            when campaign_name ilike '%Switzerland%' then 'T1a'
            when campaign_name ilike '%Sweden%' then 'T1b'
            when campaign_name ilike '%Finland%' then 'T1b'
            when campaign_name ilike '%Denmark%' then 'T1b'
            when campaign_name ilike '%Norway%' then 'T1b'
            when campaign_name ilike '%Portugal%' then 'T1b'
            when campaign_name ilike '%Spain%' then 'T1b'
            when campaign_name ilike '%Latvia%' then 'T1b'
            when campaign_name ilike '%Lithuania%' then 'T1b'
            when campaign_name ilike '%Estonia%' then 'T1b'
            when campaign_name ilike '%Italy%' then 'T1b'
            when campaign_name ilike '%Austria%' then 'T2'
            when campaign_name ilike '%Cyprus%' then 'T2'
            when campaign_name ilike '%Czechia%' then 'T2'
            when campaign_name ilike '%Slovakia%' then 'T2'
            when campaign_name ilike '%Saudi Arabia%' then 'T2'
            when campaign_name ilike '%Iceland%' then 'T2'
            when campaign_name ilike '%Luxembourg%' then 'T2'
            when campaign_name ilike '%Malta%' then 'T2'
            when campaign_name ilike '%Poland%' then 'T3'
            when campaign_name ilike '%Bulgaria%' then 'T3'
            when campaign_name ilike '%Croatia%' then 'T3'
            when campaign_name ilike '%Jersey%' then 'T3'
            when campaign_name ilike '%Gibraltar%' then 'T3'
            when campaign_name ilike '%Liechtenstein%' then 'T3'
            when campaign_name ilike '%Greece%' then 'T3'
            when campaign_name ilike '%Hungary%' then 'T3'
            when campaign_name ilike '%Monaco%' then 'T3'
            when campaign_name ilike '%Serbia%' then 'T3'
            when campaign_name ilike '%Turkey%' then 'T3'
            when campaign_name ilike '%United Arab Emirates%' then 'T3'
            when campaign_name ilike '%Qatar%' then 'T3'
            when campaign_name ilike '%Australia%' then 'T1'
            when campaign_name ilike '%New Zealand%' then 'T1'
            when campaign_name ilike '%Hong Kong%' then 'T1'
            when campaign_name ilike '%Singapore%' then 'T1'
            when campaign_name ilike '%Armenia%' then 'T2'
            when campaign_name ilike '%India%' then 'T2'
            when campaign_name ilike '%Indonesia%' then 'T2'
            when campaign_name ilike '%China%' then 'T2'
            when campaign_name ilike '%Macao%' then 'T2'
            when campaign_name ilike '%Malaysia%' then 'T2'
            when campaign_name ilike '%Philippines%' then 'T2'
            when campaign_name ilike '%Sri Lanka%' then 'T2'
            when campaign_name ilike '%Thailand%' then 'T2'
            when campaign_name ilike '%Viet Nam%' then 'T2'
            when campaign_name ilike '%Taiwan, Province of China%' then 'T2'
            when campaign_name ilike '%South Africa%' then 'T1'
            when campaign_name ilike '%Kenya%' then 'T1'
            when campaign_name ilike '%Nigeria%' then 'T1'
            when campaign_name ilike '%Egypt%' then 'T2'
            when campaign_name ilike '%Mauritius%' then 'T2'
            when campaign_name ilike '%Morocco%' then 'T2'
            when campaign_name ilike '%Brazil%' then 'T1'
            when campaign_name ilike '%Mexico%' then 'T1'
            when campaign_name ilike '%Argentina%' then 'T2'
            when campaign_name ilike '%Uruguay%' then 'T2'
            when campaign_name ilike '%Paraguay%' then 'T2'
            when campaign_name ilike '%Colombia%' then 'T2'
            when campaign_name ilike '%Bolivia, Plurinational State of%' then 'T2'
            when campaign_name ilike '%Ecuador%' then 'T2'
            when campaign_name ilike '%Chile%' then 'T2'
            when campaign_name ilike '%Peru%' then 'T2'
            when campaign_name ilike '%Costa Rica%' then 'T2'
            when campaign_name ilike '%Panama%' then 'T2'
            when campaign_name ilike '%Guatemala%' then 'T2'
            when campaign_name ilike '%El Salvador%' then 'T2'
            when campaign_name ilike '%Honduras%' then 'T2'
            when campaign_name ilike '%Nicaragua%' then 'T2'
        end as campaign_tier,
        case
            when channel in ('natural_intelligence', 'peoplemanagingpeople') then 'prospecting'
            when campaign_name ilike '%hrdive%' and campaign_name ilike '%complaince%' then 'prospecting'
            when campaign_name ilike '%hrpronews%' and campaign_name ilike '%dec21%' then 'prospecting'
            when campaign_name ilike '%prosp%'
                     or campaign_name in ('KB - Job Titles - Conversation Ads - NA',
                                        'KB - Target List - Conversation Ads - NA',
                                        'Website Conversions - Jan 19th - Non list',
                                        'Website conversions - Jan 19, 2021',
                                        'NAM_Refresh_AB_AnyoneAnywhere-B',
                                        'NAM_CB_FB_HR_All',
                                        'EMEA-T1_CB_FB_TechStack-Integrations_FNC-SNR_Sml-Med-Mid',
                                        'NAM_CB_FB_TechStack-Integrations_FNC-SNR_Sml-Med_mid',
                                        'NAM_Refresh_AB_HiringInternationally-B ') then 'prospecting'
            when (channel = 'google_paid_ads' and campaign_name ilike '%brand%' and campaign_name ilike '%search%' and campaign_name not ilike '%non%') or
                 (channel = 'bing_paid_ads' and campaign_name ilike '%brand%' and campaign_name ilike '%search%' and campaign_name not ilike '%non%')
                then 'search-brand'
            when (channel = 'google_paid_ads' and campaign_name ilike '%search%') or
                 (channel = 'bing_paid_ads' and campaign_name ilike '%search%') then 'search-nonbrand'
            when campaign_name ilike '%retarget%' or campaign_name ilike '%rtg%' or campaign_name ilike '%remarket%' then 'retargeting'
            when campaign_name in ('KB - Website Visitors L60 - Demo Page  - Static',
                                    'KB+-+Website+Visitors+L60+-+Demo+Page++-+Static') then 'retargeting'
            when campaign_name ilike '%brand%' or campaign_name ilike '%awareness%' or campaign_name = 'Full Video' then 'branding'
            when campaign_name ilike '%events%' then 'events'
            when campaign_name ilike '%job-posting%' then 'jobs'
            when campaign_name ilike '%calculate%' then 'calculate'
            when campaign_name ilike '%download%' then 'download'
            when campaign_name ilike '%hrdive%' and campaign_name ilike '%halfblast%' then 'download'
            when campaign_name ilike '%hrpronews%' and campaign_name ilike '%intl-hiring-guide%' then 'download'
            when campaign_name ilike '%traffic%' then 'traffic'
            when campaign_name ilike '%webinar%' then 'webinar'
            else 'other'
        end as campaign_type,
    case when channel in ('natural_intelligence', 'peoplemanagingpeople', 'shortlister') then 'paid-listicles'
         when channel in ('capterra', 'g2', 'ssr') then 'review-sites'
         when channel in ('tlnt', 'personnel-today', 'owler', 'fast-company-compass', 'financial-blind-spot', 'top-business-tech', 'startup-curated') then 'email-newsletter'
         when campaign_name ilike '%hrdive%' or campaign_name ilike '%hrpronews%' or campaign_name ilike '%ceotrends%' then 'email-newsletter'
         when campaign_name ilike '%^-LGF^_%' escape '^' or campaign_name ilike '%^_LGF^_%' escape '^' then 'LinkedIn Lead Gen Form'
         when campaign_name ilike '%^_SC^_%' escape '^' or campaign_name ilike '%^_SC^-%' escape '^' then 'LinkedIn Image Ad'
         when campaign_name ilike '%^_SV^_%' escape '^' then 'LinkedIn Video Ad'
         when campaign_name ilike '%^_Msg^_%' escape '^' then 'LinkedIn Message Ad'
         when campaign_name ilike '%^_Conversation^_%' escape '^' or campaign_name ilike '%^_Conversations^_%' escape '^' then 'LinkedIn Conversation Ad'
         when campaign_name ilike '%^_TXT^_%' escape '^' then 'LinkedIn Text Ad'
         when campaign_name ilike '%^_Carousel^_%' escape '^' or campaign_name ilike '%^-Carousel^_%' escape '^' then 'LinkedIn Carousel Ad'
         when campaign_name ilike '%^_FB^_%' escape '^' then 'Facebook Image & Video Ads'
         when campaign_name ilike '%^_brand^_%' escape '^' then 'brand'
         when campaign_name ilike '%^_nonbranded^_%' escape '^' or campaign_name ilike '%^_competitors^_%' escape '^' or campaign_name ilike '%^_nonbranded^-%' escape '^' then 'nonbranded'
         when campaign_name ilike '%^_display^_%' escape '^' or campaign_name ilike '%^-display^_%' escape '^' or campaign_name ilike '%^_display^-%' escape '^' or campaign_name ilike '%^-display^-%' escape '^' then 'Display'
         when campaign_name ilike '%^_TW^_%' escape '^' then 'Twitter Ads'
         when channel = 'facebook_paid_ads' then 'Facebook Image & Video Ads'
         else 'other'
    end as ad_type
    from
        platform_camp_raw_unique
)

select
    {{ dbt_utils.surrogate_key(['campaign_name', 'channel']) }} as pk,
    campaign_name,
    campaign_id,
    channel,
    campaign_region,
    iff(campaign_region = 'Worldwide', null, campaign_tier) as campaign_tier,
    campaign_type,
    ad_type,
    --paid_performance
    case
        when campaign_type in ('prospecting', 'search-brand', 'search-nonbrand', 'retargeting') then 'acquisition'
        when campaign_type in ('branding', 'events', 'jobs') then 'awareness'
        when campaign_type in ('download', 'calculate', 'traffic', 'webinar') then 'consideration'
        else 'other'
    end as campaign_group
from
    platform_camp_type_region
where campaign_name != ''