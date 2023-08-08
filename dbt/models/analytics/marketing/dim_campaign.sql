{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags=["seed", "attribution_model", "marketing"]
) }}

with platform_camp_raw as (
    (select distinct
        campaign_name,
        campaign_id,
        channel_group,
        channel
    from
        {{ ref('stg_paid_campaign_day_aggr') }}
        --transformation.dbt_attribution.stg_paid_campaign_day_aggr
    )
    union
    (select distinct
        campaign_name,
        campaign_id,
        channel_group,
        channel
    from
        {{ ref('stg_paid_campaign_day_country_aggr') }}
        --transformation.dbt_attribution.stg_paid_campaign_day_country_aggr
    )
    union
    (select distinct
        a.campaign as campaign_name,
        0::text as campaign_id,
        a.channel_group,
        a.channel
    from --transformation.dbt_attribution.attribution_whole_funnel_pivot as a
        {{ ref('attribution_whole_funnel_pivot') }} as a
    left join --transformation.dbt_attribution.stg_paid_campaign_day_aggr c
        {{ ref('stg_paid_campaign_day_aggr') }} as c
        on a.campaign = c.campaign_name
        and a.channel = c.channel
    where c.campaign_name is null
        and a.channel_group not in ('other', 'nonpaid', 'internal_deel_testing', 'organic')
        and not (a.campaign rlike '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]')
        and (a.campaign is not null or a.campaign != '')
    )
),

platform_camp_raw_unique as (
    select distinct
        campaign_name,
        channel_group,
        channel,
        last_value(campaign_id) over (partition by campaign_name, channel order by campaign_id) as campaign_id
    from platform_camp_raw
),

platform_camp_type_region as (
    select
        campaign_name,
        campaign_id,
        channel_group,
        channel,
        --paid_performance
        case
            when (campaign_name ilike 'nam%' and campaign_name ilike '%emea%')
                    or (campaign_name ilike 'nam%' and campaign_name ilike '%apac%')
                    or (campaign_name ilike 'nam%' and campaign_name ilike '%latam%')
                    or (campaign_name ilike 'nam%' and campaign_name ilike '%africa%')
                    or (campaign_name ilike '%emea%' and campaign_name ilike '%apac%')
                    or (campaign_name ilike '%emea%' and campaign_name ilike '%latam%')
                    or (campaign_name ilike '%emea%' and campaign_name ilike '%africa%')
                    or (campaign_name ilike '%apac%' and campaign_name ilike '%latam%')
                    or (campaign_name ilike '%apac%' and campaign_name ilike '%africa%')
                    or (campaign_name ilike '%latam%' and campaign_name ilike '%africa%') then 'Worldwide'
            when campaign_name = 'no_name_provided' then 'not_matched'
            when ((campaign_name ilike '%nam%' and campaign_name not ilike '%dynamic%') or campaign_name like '%NA%' or campaign_name like 'US%'
                    or campaign_name in ('RS_Prosp_FB_LAL1')) and campaign_name not ilike '%name%' then 'NAM'
            when (campaign_name ilike '%apac%' or campaign_name in ('Search_Competitors_Japan-JA')) then 'APAC'
            when campaign_name ilike '%emea%' or campaign_name like '%EU%' or campaign_name ilike '%baltic%'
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
                                    'UK_Search_NonBranded',
                                    'Estonia_Branding_FB_PR-Ohtuleht-Aug22',
                                    'Estonia_Branding_FB_PR-Foundme-Aug22 - Copy') then 'EMEA'
            when campaign_name ilike '%africa%' then 'Africa'
            when campaign_name ilike '%latam%' or campaign_name ilike '%brazil%' or campaign_name ilike '%mexico%' then 'LATAM'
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
                                    'RS%20_FB_RTG_Top5OnSite',
                                    'KB - Video - Remarketing',
                                    'RS_FB_RTG_EngagedPost_AB') then 'Worldwide'
            else 'not_matched'
        end as campaign_region,
        case when campaign_name like '%T1%' then 'T1'
             when campaign_name like '%T2%' then 'T2'
             when campaign_name like '%LATAM-T3%' then 'T2'
             when campaign_name like '%T3%' then 'T3'
             when campaign_name like '%-t1a%' then 'T1a'
             when campaign_name like '%-t1b%' then 'T1b'
             when campaign_name like '%-t1%' then 'T1'
             when campaign_name like '%-t2b%' then 'T2b'
             when campaign_name like '%-t2%' then 'T2'
             when campaign_name like '%-t3%' then 'T3'
             --bench campaigns
             when campaign_name like 'apac-t1%' then 'T1'
             when campaign_name like 'apact1%' then 'T1'
             --by region
             when campaign_name ilike '%NAM_%' then 'T1'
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
            when campaign_name ilike '%France%' then 'T1'
            when campaign_name ilike '%Germany%' then 'T1'
            when campaign_name ilike '%United Kingdom%' then 'T1'
            when campaign_name ilike '%Ireland%' then 'T1'
            when campaign_name ilike '%Netherlands%' then 'T1'
            when campaign_name ilike '%Israel%' then 'T1'
            when campaign_name ilike '%Belgium%' then 'T1'
            when campaign_name ilike '%Switzerland%' then 'T1'
            when campaign_name ilike '%Sweden%' then 'T1'
            when campaign_name ilike '%Finland%' then 'T1'
            when campaign_name ilike '%Denmark%' then 'T1'
            when campaign_name ilike '%Norway%' then 'T1'
            when campaign_name ilike '%Portugal%' then 'T1'
            when campaign_name ilike '%Spain%' then 'T1'
            when campaign_name ilike '%Latvia%' then 'T1'
            when campaign_name ilike '%Lithuania%' then 'T1'
            when campaign_name ilike '%Estonia%' then 'T1'
            when campaign_name ilike '%Italy%' then 'T1'
            when campaign_name ilike '%Austria%' then 'T2'
            when campaign_name ilike '%Cyprus%' then 'T2'
            when campaign_name ilike '%Czechia%' then 'T2'
            when campaign_name ilike '%Slovakia%' then 'T2'
            when campaign_name ilike '%Iceland%' then 'T2'
            when campaign_name ilike '%Luxembourg%' then 'T2'
            when campaign_name ilike '%Malta%' then 'T2'
            when campaign_name ilike '%Turkey%' then 'T2'
            when campaign_name ilike '%United Arab Emirates%' then 'T2'
            when campaign_name ilike '%Saudi Arabia%' then 'T3'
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
            when campaign_name ilike '%Qatar%' then 'T3'
            when campaign_name ilike '%Australia%' then 'T1'
            when campaign_name ilike '%New Zealand%' then 'T1'
            when campaign_name ilike '%Hong Kong%' then 'T1'
            when campaign_name ilike '%Singapore%' then 'T1'
            when campaign_name ilike '%Japan%' then 'T2'
            when campaign_name ilike '%Korea, Republic of%' then 'T2'
            when campaign_name ilike '%India%' then 'T2'
            when campaign_name ilike '%China%' then 'T2'
            when campaign_name ilike '%Viet Nam%' then 'T2'
            when campaign_name ilike '%Taiwan, Province of China%' then 'T2'
            when campaign_name ilike '%Indonesia%' then 'T2'
            when campaign_name ilike '%Macao%' then 'T2'
            when campaign_name ilike '%Malaysia%' then 'T2'
            when campaign_name ilike '%Philippines%' then 'T2'
            when campaign_name ilike '%Sri Lanka%' then 'T2'
            when campaign_name ilike '%Thailand%' then 'T2'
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
            when campaign_name ilike '%Colombia%' then 'T2'
            when campaign_name ilike '%Chile%' then 'T2'
            when campaign_name ilike '%Peru%' then 'T2'
            when campaign_name ilike '%Costa Rica%' then 'T2'
            when campaign_name ilike '%Panama%' then 'T2'
            when campaign_name ilike '%Guatemala%' then 'T2'
            when campaign_name ilike '%El Salvador%' then 'T2'
            when campaign_name ilike '%Honduras%' then 'T2'
            when campaign_name ilike '%Nicaragua%' then 'T2'
            when campaign_name ilike '%Paraguay%' then 'T2'
            when campaign_name ilike '%Bolivia, Plurinational State of%' then 'T2'
            when campaign_name ilike '%Ecuador%' then 'T2'
            when campaign_name ilike '%Armenia%' then 'T2'
            when campaign_name ilike '%Afghanistan%' then 'T2'
            when campaign_name ilike '%Åland Islands%' then 'T3'
            when campaign_name ilike '%Albania%' then 'T3'
            when campaign_name ilike '%Algeria%' then 'T3'
            when campaign_name ilike '%American Samoa%' then 'T2'
            when campaign_name ilike '%Andorra%' then 'T3'
            when campaign_name ilike '%Angola%' then 'T2'
            when campaign_name ilike '%Antarctica%' then 'T2'
            when campaign_name ilike '%Azerbaijan%' then 'T2'
            when campaign_name ilike '%Bahrain%' then 'T3'
            when campaign_name ilike '%Bangladesh%' then 'T2'
            when campaign_name ilike '%Belarus%' then 'T3'
            when campaign_name ilike '%Benin%' then 'T2'
            when campaign_name ilike '%Bhutan%' then 'T2'
            when campaign_name ilike '%Bonaire, Sint Eustatius and Saba%' then 'T2'
            when campaign_name ilike '%Bosnia and Herzegovina%' then 'T3'
            when campaign_name ilike '%Botswana%' then 'T2'
            when campaign_name ilike '%Bouvet Island%' then 'T2'
            when campaign_name ilike '%British Indian Ocean Territory%' then 'T2'
            when campaign_name ilike '%Brunei Darussalam%' then 'T2'
            when campaign_name ilike '%Burkina Faso%' then 'T2'
            when campaign_name ilike '%Burundi%' then 'T2'
            when campaign_name ilike '%Cabo Verde%' then 'T2'
            when campaign_name ilike '%Cambodia%' then 'T2'
            when campaign_name ilike '%Cameroon%' then 'T2'
            when campaign_name ilike '%Central African Republic%' then 'T2'
            when campaign_name ilike '%Chad%' then 'T2'
            when campaign_name ilike '%Christmas Island%' then 'T2'
            when campaign_name ilike '%Cocos (Keeling) Islands%' then 'T2'
            when campaign_name ilike '%Comoros%' then 'T2'
            when campaign_name ilike '%Congo%' then 'T2'
            when campaign_name ilike '%Congo, The Democratic Republic of the%' then 'T3'
            when campaign_name ilike '%Cook Islands%' then 'T2'
            when campaign_name ilike '%Cuba%' then 'T2'
            when campaign_name ilike '%Djibouti%' then 'T2'
            when campaign_name ilike '%Equatorial Guinea%' then 'T2'
            when campaign_name ilike '%Eritrea%' then 'T2'
            when campaign_name ilike '%Eswatini%' then 'T2'
            when campaign_name ilike '%Ethiopia%' then 'T2'
            when campaign_name ilike '%Falkland Islands (Malvinas)%' then 'T2'
            when campaign_name ilike '%Faroe Islands%' then 'T3'
            when campaign_name ilike '%Fiji%' then 'T2'
            when campaign_name ilike '%French Guiana%' then 'T2'
            when campaign_name ilike '%French Polynesia%' then 'T2'
            when campaign_name ilike '%French Southern Territories%' then 'T2'
            when campaign_name ilike '%Gabon%' then 'T2'
            when campaign_name ilike '%Gambia%' then 'T2'
            when campaign_name ilike '%Georgia%' then 'T3'
            when campaign_name ilike '%Ghana%' then 'T2'
            when campaign_name ilike '%Greenland%' then 'T3'
            when campaign_name ilike '%Guadeloupe%' then 'T2'
            when campaign_name ilike '%Guam%' then 'T2'
            when campaign_name ilike '%Guernsey%' then 'T3'
            when campaign_name ilike '%Guinea%' then 'T2'
            when campaign_name ilike '%Guinea-Bissau%' then 'T2'
            when campaign_name ilike '%Guyana%' then 'T2'
            when campaign_name ilike '%Heard Island and McDonald Islands%' then 'T2'
            when campaign_name ilike '%Holy See (Vatican City State)%' then 'T3'
            when campaign_name ilike '%Iran, Islamic Republic of%' then 'T3'
            when campaign_name ilike '%Iraq%' then 'T3'
            when campaign_name ilike '%Isle of Man%' then 'T3'
            when campaign_name ilike '%Jordan%' then 'T3'
            when campaign_name ilike '%Kazakhstan%' then 'T2'
            when campaign_name ilike '%Kiribati%' then 'T2'
            when campaign_name ilike '%Kosovo%' then 'T3'
            when campaign_name ilike '%Kuwait%' then 'T3'
            when campaign_name ilike '%Kyrgyzstan%' then 'T2'
            when campaign_name ilike '%Lebanon%' then 'T3'
            when campaign_name ilike '%Lesotho%' then 'T2'
            when campaign_name ilike '%Liberia%' then 'T2'
            when campaign_name ilike '%Libya%' then 'T3'
            when campaign_name ilike '%Madagascar%' then 'T2'
            when campaign_name ilike '%Malawi%' then 'T2'
            when campaign_name ilike '%Maldives%' then 'T2'
            when campaign_name ilike '%Mali%' then 'T2'
            when campaign_name ilike '%Marshall Islands%' then 'T2'
            when campaign_name ilike '%Martinique%' then 'T2'
            when campaign_name ilike '%Mauritania%' then 'T2'
            when campaign_name ilike '%Mayotte%' then 'T3'
            when campaign_name ilike '%Micronesia, Federated States of%' then 'T2'
            when campaign_name ilike '%Moldova, Republic of%' then 'T3'
            when campaign_name ilike '%Mongolia%' then 'T2'
            when campaign_name ilike '%Montenegro%' then 'T3'
            when campaign_name ilike '%Montserrat%' then 'T2'
            when campaign_name ilike '%Mozambique%' then 'T2'
            when campaign_name ilike '%Myanmar%' then 'T2'
            when campaign_name ilike '%Namibia%' then 'T2'
            when campaign_name ilike '%Nauru%' then 'T2'
            when campaign_name ilike '%Nepal%' then 'T2'
            when campaign_name ilike '%New Caledonia%' then 'T2'
            when campaign_name ilike '%Niger%' then 'T2'
            when campaign_name ilike '%Niue%' then 'T2'
            when campaign_name ilike '%Norfolk Island%' then 'T2'
            when campaign_name ilike '%North Macedonia%' then 'T3'
            when campaign_name ilike '%Northern Mariana Islands%' then 'T2'
            when campaign_name ilike '%Oman%' then 'T3'
            when campaign_name ilike '%Pakistan%' then 'T2'
            when campaign_name ilike '%Palau%' then 'T2'
            when campaign_name ilike '%Palestine, State of%' then 'T3'
            when campaign_name ilike '%Papua New Guinea%' then 'T2'
            when campaign_name ilike '%Pitcairn%' then 'T2'
            when campaign_name ilike '%Réunion%' then 'T2'
            when campaign_name ilike '%Romania%' then 'T3'
            when campaign_name ilike '%Russian Federation%' then 'T3'
            when campaign_name ilike '%Rwanda%' then 'T2'
            when campaign_name ilike '%Saint Barthélemy%' then 'T2'
            when campaign_name ilike '%Saint Helena, Ascension and Tristan da Cunha%' then 'T2'
            when campaign_name ilike '%Saint Martin (French part)%' then 'T2'
            when campaign_name ilike '%Saint Pierre and Miquelon%' then 'T2'
            when campaign_name ilike '%Samoa%' then 'T2'
            when campaign_name ilike '%San Marino%' then 'T3'
            when campaign_name ilike '%Sao Tome and Principe%' then 'T2'
            when campaign_name ilike '%Senegal%' then 'T2'
            when campaign_name ilike '%Seychelles%' then 'T2'
            when campaign_name ilike '%Sierra Leone%' then 'T2'
            when campaign_name ilike '%Slovenia%' then 'T3'
            when campaign_name ilike '%Solomon Islands%' then 'T2'
            when campaign_name ilike '%Somalia%' then 'T2'
            when campaign_name ilike '%South Georgia and the South Sandwich Islands%' then 'T2'
            when campaign_name ilike '%South Sudan%' then 'T3'
            when campaign_name ilike '%Sudan%' then 'T3'
            when campaign_name ilike '%Svalbard and Jan Mayen%' then 'T3'
            when campaign_name ilike '%Syrian Arab Republic%' then 'T3'
            when campaign_name ilike '%Tajikistan%' then 'T2'
            when campaign_name ilike '%Tanzania, United Republic of%' then 'T2'
            when campaign_name ilike '%Timor-Leste%' then 'T2'
            when campaign_name ilike '%Togo%' then 'T2'
            when campaign_name ilike '%Tokelau%' then 'T2'
            when campaign_name ilike '%Tonga%' then 'T2'
            when campaign_name ilike '%Tunisia%' then 'T2'
            when campaign_name ilike '%Turkmenistan%' then 'T2'
            when campaign_name ilike '%Tuvalu%' then 'T2'
            when campaign_name ilike '%Uganda%' then 'T2'
            when campaign_name ilike '%Ukraine%' then 'T3'
            when campaign_name ilike '%Uzbekistan%' then 'T2'
            when campaign_name ilike '%Vanuatu%' then 'T2'
            when campaign_name ilike '%Venezuela, Bolivarian Republic of%' then 'T2'
            when campaign_name ilike '%Wallis and Futuna%' then 'T2'
            when campaign_name ilike '%Western Sahara%' then 'T2'
            when campaign_name ilike '%Yemen%' then 'T3'
            when campaign_name ilike '%Zambia%' then 'T2'
            when campaign_name ilike '%Zimbabwe%' then 'T2'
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
            when campaign_name ilike '%brand%' or campaign_name ilike '%awareness%' then 'branding'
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
    case when channel_group = 'other_paid' and channel = 'peoplemanagingpeople' then 'Display'
         when channel_group = 'paid-listicle' then 'Paid Listicle'
         when channel_group = 'review-sites' then 'Review Sites'
         when channel_group = 'email-newsletter' then 'Email Newsletter'
         when campaign_name ilike '%FB^-LGF%' escape '^' then 'Facebook Lead Gen Form'
         when campaign_name ilike '%^-LGF^_%' escape '^' or campaign_name ilike '%^_LGF^_%' escape '^' then 'LinkedIn Lead Gen Form'
         when campaign_name ilike '%^_SC^_%' escape '^' or campaign_name ilike '%^_SC^-%' escape '^' then 'LinkedIn Image Ad'
         when campaign_name ilike '%^_SV^_%' escape '^' then 'LinkedIn Video Ad'
         when campaign_name ilike '%^_Msg^_%' escape '^' then 'LinkedIn Message Ad'
         when campaign_name ilike '%^_Conversation^_%' escape '^' or campaign_name ilike '%^_Conversations^_%' escape '^' then 'LinkedIn Conversation Ad'
         when campaign_name ilike '%^_TXT^_%' escape '^' then 'LinkedIn Text Ad'
         when campaign_name ilike '%^_Carousel^_%' escape '^' or campaign_name ilike '%^-Carousel^_%' escape '^' then 'LinkedIn Carousel Ad'
         when campaign_name ilike '%dynamic%' then 'LinkedIn Dynamic Ads'
         when campaign_name ilike '%^_FB^_%' escape '^' then 'Facebook Image & Video Ads'
         when campaign_name ilike '%^_TT^_%' escape '^' then 'Tiktok'
         when channel = 'facebook_paid_ads' then 'Facebook Image & Video Ads'
         when campaign_name ilike '%nat%' and not (campaign_name ilike '%international%' or campaign_name ilike '%combinator%') then 'Native Ad'
         when campaign_name ilike '%^_brand^_%' escape '^' then 'Brand'
         when campaign_name ilike '%^_nonbranded^_%' escape '^' or campaign_name ilike '%^_competitors^_%' escape '^' or campaign_name ilike '%^_nonbranded^-%' escape '^' then 'Nonbranded'
         when campaign_name ilike '%dis%' or campaign_name ilike '%^_display^_%' escape '^' or campaign_name ilike '%^-display^_%' escape '^' or campaign_name ilike '%^_display^-%' escape '^' or campaign_name ilike '%^-display^-%' escape '^' then 'Display'
         when campaign_name ilike '%^_TW^_%' escape '^' then 'Twitter Ads'
         else 'other'
    end as ad_type
    from
        platform_camp_raw_unique
)

select
    {{ dbt_utils.surrogate_key(['campaign_name', 'channel_group', 'channel']) }} as pk,
    campaign_name,
    campaign_id,
    channel_group,
    channel,
    campaign_region,
    iff(campaign_region = 'Worldwide', null, campaign_tier) as campaign_tier,
    case when ad_type in ('Paid Listicles', 'Review Sites') then 'prospecting'
        else campaign_type end as campaign_type,
    ad_type,
    --paid_performance
    case
        when ad_type in ('Paid Listicles', 'Review Sites') or campaign_type in ('prospecting', 'search-brand', 'search-nonbrand', 'retargeting') then 'acquisition'
        when campaign_type in ('branding', 'events', 'jobs') then 'awareness'
        when campaign_type in ('download', 'calculate', 'traffic', 'webinar') then 'consideration'
        else 'other'
    end as campaign_group
from
    platform_camp_type_region
where campaign_name != ''