view: tmp_marketing_campaigns {
  sql_table_name:
   -- if dev -- dev_analytics.marketing.tmp_marketing_campaigns
   -- if prod -- analytics.marketing.tmp_marketing_campaigns
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:NILAY TURMEN ;;
## Created date:25/11/2024;;
## Updated date:11/25/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    primary_key: yes
    type: string
    hidden: yes
    sql: ${TABLE}.unique_key ;;
    description: "Surrogate key of campaign, source and marketing program. The unique identifier for our advertising campaigns."
  }

  dimension: campaign_id {
    type: number
    sql: ${TABLE}.campaign_id ;;
    description: "The identifier of the campaign"
  }

  dimension: funnel_stage {
    type: string
    hidden: yes
    sql: ${TABLE}.funnel_stage ;;
    description: "Lifecycle stage the campaign is targeting, e.g., awareness, conversion"
    }

    dimension: marketing_program {
    type: string
    hidden: yes
    sql: ${TABLE}.marketing_program ;;
    description: "The program the marketing campaign belongs to"
  }

  dimension: marketing_team {
    type: string
    hidden: yes
    sql: ${TABLE}.marketing_team ;;
    description: "The team owning the budget for the campaign, e.g., Paid"
  }

  dimension: utm_source {
    type: string
    hidden: yes
    sql: ${TABLE}.utm_source ;;
    description: "UTM Source sent for the campaign"
  }

  dimension: campaign_name {
    type: string
    sql: ${TABLE}.campaign_name ;;
    description: "The name fo the campaign"
  }

  dimension: campaign_join_key {
    type: string
    hidden: yes
    sql: ${TABLE}.campaign_join_key ;;
    description: "The field used to join different traffic sources. This will match the entity sent as utm_campaign
    for each networks, either the name or ID of the campaign"
  }

  dimension: campaign_group {
    type: string
    sql: ${TABLE}.campaign_group ;;
    description: "The campaign group info extracted from campaign name"
  }

  dimension: campaign_type {
    type: string
    sql: ${TABLE}.campaign_type ;;
    description: "The campaign type info extracted from campaign name"
  }

  dimension: campaign_details {
    type: string
    sql: ${TABLE}.campaign_details ;;
    description: "The details of campaign extracted from campaign name. It contains audience, targeting and other details of campaign"
  }

  dimension: campaign_category {
    type: string
    sql: ${TABLE}.campaign_category ;;
    description: "The category of campaign extracted from campaign name"
  }

  dimension: campaign_category_marketing_group {
    type: string
    sql: ${TABLE}.campaign_category_marketing_group ;;
    description: "Grouping(fintech, pay, manage, hire, it, services, platform) of categories of campaign extracted from campaign name"
  }

  dimension: business_unit {
    type: string
    sql: ${TABLE}.business_unit ;;
    description: "Mapping of campaign category to deel business units"
  }

  dimension: primary_product_code {
    type: string
    sql: ${TABLE}.primary_product_code ;;
    description: "Mapping of campaign category to deel primary product codes"
  }

  dimension: campaign_vendor {
    type: string
    sql: ${TABLE}.vendor ;;
    description: "The vendor of campaign extracted from campaign name"
  }

  dimension: campaign_ad_type {
    type: string
    sql: ${TABLE}.ad_type ;;
    description: "The ad type extracted from campaign name"
  }

  dimension: geo_info {
    type: string
    sql: ${TABLE}.geo_info ;;
    description: "The geo info extracted from campaign name. It contains region, tier and country code info"
  }

  dimension: campaign_region {
    type: string
    sql: ${TABLE}.region ;;
    description: "The region of the campaign"
  }

  dimension: campaign_tier {
    type: string
    sql: ${TABLE}.tier ;;
    description: "The tier of the campaign"
  }

  dimension: campaign_country_code {
    type: string
    sql: ${TABLE}.country_code ;;
    description: "The country the campaign is targeting"
  }

  dimension: deel_region {
    type: string
    sql: ${TABLE}.deel_region ;;
    description: "Grouping of campaign region to deel region definitions. For instance: NAM + LATAM = AMS"
  }

  dimension: campaign_audience {
    type: string
    sql: ${TABLE}.audience ;;
    description: "The audience the campaign is targeting"
  }

  dimension: campaign_targeting {
    type: string
    sql: ${TABLE}.targeting ;;
    description: "The way the campaign is targeting the audience"
  }

  dimension: other_details {
    type: string
    sql: ${TABLE}.other_details ;;
    description: "Other details of campaign"
  }

  dimension: segment {
    type: string
    sql: ${TABLE}.segment ;;
    description: "Grouping of campaign company size to deel company segments"
  }

  dimension: campaign_region_tier {
    type: string
    sql: ${TABLE}.campaign_region_tier ;;
    description: "Specifies the regional tier of the campaign, categorizing regions into hierarchical levels e.g., AMS-T1, AMS-T3"
  }

  dimension: marketing_program_source {
    type: string
    sql: ${TABLE}.marketing_program_source ;;
    description: "Combines markeitng program and source"
  }

  dimension: abm_campaign_program_type {
    type: string
    group_label: "ABM Campaigns"
    sql: ${TABLE}.abm_campaign_program_type ;;
    description: "Specifies the ABM program type associated with the campaign"
  }

  dimension: paid_ads_okr_region_group {
    type: string
    group_label: "Paid Ads OKRs: Groups"
    label: "Paid Ads OKR: Region Group"
    sql: ${TABLE}.paid_ads_okr_region_group ;;
    description: "Defines the regional grouping for paid ads, aligning campaigns with regional OKRs"
  }

  dimension: paid_ads_okr_channel_group {
    type: string
    group_label: "Paid Ads OKRs: Groups"
    label: "Paid Ads OKR: Channel Group"
    sql: ${TABLE}.paid_ads_okr_channel_group ;;
    description: "Defines the channel grouping for paid ads, aligning campaigns with channel-specific OKRs"
  }

  dimension: is_searchbrand_type {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_searchbrand_type ;;
    description: "The flag to identify whether the campaign is a search brand one"
  }

  dimension: is_abm_campaign {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_abm_campaign ;;
    description: "The flag to identify whether the campaign is an ABM one"
  }

  dimension: has_utm_content {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.has_utm_content ;;
    description: "The flag to identify whether the campaign source has content"
  }

  dimension: is_evergreen_campaign {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_evergreen_campaign ;;
    description: "Flag to identify whether the campaign is an evergreen campaign"
  }

  dimension: is_paid_program {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_paid_program ;;
    description: "Flag to identify whether the campaign is part of a paid program"
  }

  dimension: paid_pl_grouping {
    type: string
    group_label: "Paid Ads OKRs: Groups"
    sql: case
        when ${marketing_program_source} in ('paid_sponsorship / shrm','paid_sponsorship / hrdive','paid_sponsorship / hr-brew','paid_sponsorship / cfodive') then 'sponsored_post'
        when ${marketing_program_source} in ('paid_sponsorship / beehiiv','paid_sponsorship / hrpronews','paid_sponsorship / hrci','paid_sponsorship / culturerh',
                                          'paid_sponsorship / accountingtoday','paid_sponsorship / nickday',
                                          'paid_sponsorship / shortsqueeze','paid_sponsorship / tldrfounder','paid_sponsorship / hrd','paid_sponsorship / peoplemanagingpeople',
                                          'paid_sponsorship / hrm','paid_sponsorship / hrzone','paid_sponsorship / smartbrief','paid_sponsorship / founderspass','paid_sponsorship / sifted',
                                          'paid_sponsorship / hrjolt','paid_sponsorship / hr-grapevine','paid_sponsorship / startupscaleup','paid_sponsorship / leadershipintech',
                                          'paid_sponsorship / ihateithere','paid_sponsorship / chainofthought','paid_sponsorship / personnel-today','paid_sponsorship / napkinmath',
                                          'paid_sponsorship / cfotrends','paid_sponsorship / emergingtechupdate','paid_sponsorship / ceotrends','listicle_leadbuy_listing / payrollorg', 'paid_sponsorship / human-times') then 'sponsored_newsletter'
        when ${marketing_program_source} in ('paid_social / linkedin','abm / linkedin') then 'paid_social / linkedin'
        when ${marketing_program_source} in ('paid_social / facebook','abm / facebook') then 'paid_social / facebook'
        when ${marketing_program_source} in ('paid_search / bing','paid_brand_search / bing') then 'paid_search / bing'
        when ${marketing_program} in ('paid_search','paid_brand_search') then 'paid_search / google'
        when ${marketing_program_source} in ('listicle_leadbuy_listing / peoplemanagingpeople','listicle_leadbuy_listing / mvf-global',
                                          'listicle_leadbuy_listing / selectsoftwarereviews','listicle_leadbuy_listing / spotower',
                                          'listicle_leadbuy_listing / techno-advice','listicle_leadbuy_listing / fadv','listicle_leadbuy_listing / businesscom',
                                          'listicle_leadbuy_listing / appvizer','listicle_leadbuy_listing / comparisun','listicle_leadbuy_listing / recruiterslineup',
                                          'listicle_leadbuy_listing / ryzebeyond','listicle_leadbuy_listing / hrlineup','listicle_leadbuy_listing / shortlister',
                                          'listicle_leadbuy_listing / chatgpt.com','listicle_leadbuy_listing / softwaresuggest','listicle_leadbuy_listing / omr','listicle_leadbuy_listing / natural_intelligence', 'listicle_leadbuy_listing / producthunt', 'listicle_leadbuy_listing / leadr', 'listicle_leadbuy_listing / global-hiring-toolkit') then 'paid_listicle'
        when ${marketing_program_source} in ('listicle_leadbuy_listing / shrm','listicle_leadbuy_listing / select','listicle_leadbuy_listing / softwareadvice',
                                          'listicle_leadbuy_listing / prospectpath','listicle_leadbuy_listing / peoplemanagingpeople',
                                          'listicle_leadbuy_listing / ryzebeyond','listicle_leadbuy_listing / betterbuys',
                                          'listicle_leadbuy_listing / selectsoftwarereviews') then 'paid_lead_buy'
        when ${marketing_program_source} in ('listicle_leadbuy_listing / capterra','listicle_leadbuy_listing / g2','listicle_leadbuy_listing / shrm',
                                          'listicle_leadbuy_listing / chatgpt.com','listicle_leadbuy_listing / perplexity', 'listicle_leadbuy_listing / saasworthy', 'listicle_leadbuy_listing / globalpayrollassociation') then 'paid_company_listing'
        when ${marketing_program_source} in ('paid_social / whatsappbtn','paid_social / global-hiring-toolkit','paid_social / partner','paid_social / chatgpt.com', 'paid_social / other') then 'other_paid_social'
        when ${marketing_program_source} in ('paid_sponsorship / anteriad','paid_sponsorship / google','paid_sponsorship / youtube','paid_sponsorship / nytimes','paid_sponsorship / demand-works',
                                          'paid_sponsorship / ggmj', 'paid_sponsorship / employeeexperiencepro', 'paid_sponsorship / cashnut', 'paid_sponsorship / entbusinessnews', 'paid_sponsorship / techcrunch', 'paid_awareness / worklife', 'paid_awareness / nytimes') then 'other_paid'
    end ;;
    description: "Grouping of program and sources for paid team s pl"
  }

  dimension_group: campaign_created {
    type: time
    timeframes: [date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}.created_at ;;
  }

  dimension_group: campaign_last_seen {
    type: time
    timeframes: [date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}.last_seen_at ;;
  }

#}

}
