view: attribution {
  sql_table_name:
    -- if dev -- dev_analytics.marketing.attribution
    -- if prod -- analytics.marketing.attribution
    ;;

  #################
  #--DIMENSIONS--#
  #################
#{
#utm_parameters{
    dimension: utm_medium {
      group_label: "UTM Parameters"
      type: string
      sql: ${TABLE}."UTM_MEDIUM" ;;
    }

    dimension: utm_source {
      group_label: "UTM Parameters"
      type: string
      sql: ${TABLE}."UTM_SOURCE" ;;
    }

    dimension: is_acceptable_medium {
      group_label: "UTM Parameters"
      description: "Filter to check if medium is one of mediums that are defined in campaign name generator"
      type: yesno
      sql: ${utm_medium} in ('free-company-profile','free-newsletter','contributed-content','email-sequence','email','intent-data','ooh','social','pdf','course','webinar','tradeshow-sponsorship','tradeshow-attendance-only','event','hosted-deel-event','partner','in-app','self-signup','organic-community','article','ctv','display','native-ads','paid-company-listing','paid-content-syndication','paid-listicle','paid-lead-buy','paid-search','paid-social','paid-video','podcast','print-ad','sponsored-newsletter','sponsored-post','int-content-synd','int-display','int-email','int-event','int-lead-buy','int-partner','int-social','int-sponsored-newsletter','int-webinar','int-website') ;;
    }

    dimension: is_paid_medium {
      group_label: "UTM Parameters"
      description: "Filter to check if medium is reported on paid marketing performance explore. Please use that explore for this kind of medium"
      type: yesno
      sql:  ${utm_source_pl_group} in ('other_paid','other_paid-social','paid-company-listing','paid-lead-buy','paid-listicle','paid-search / bing','paid-search / google','paid-social / facebook','paid-social / linkedin','sponsored-newsletter','sponsored-post');;
    }

    dimension: is_intl_mkt_medium {
      group_label: "UTM Parameters"
      description: "Filter to check if medium is reported on paid marketing performance explore. Please use that explore for this kind of medium"
      type: yesno
      sql: left(${utm_medium}, 4) = 'int-';;
    }

    dimension: is_content_cost_reported_paid_medium_source {
      group_label: "UTM Parameters"
      description: "Filter to check if cost of content of a medium/source is reported on paid marketing performance explore."
      type: yesno
      sql: ${utm_medium} in ('paid-social','paid-listicle','sponsored-newsletter','display','sponsored-post','paid-lead-buy','paid-content-syndication')
        and ${utm_source} in ('linkedin','facebook','quora','selectsoftwarereviews','tiktok','hr-brew','producthunt','techno-advice','hrpronews','recruiterslineup','hrdive','cfotrends','cfobrew','paved','ceotrends','shortlister','cooupdate','entrepreneur','remoteworkingtrends','entbusinessnews','hr-grapevine','sifted','selecthub','employeeexperiencepro','inc-this-morning','hrci','insideoffice','digitalworkplacetrends','peoplemanagingpeople','human-times','personnel-today','planetcompliance','caotrends','enterprisewebpro','emergingtechupdate','accountingtoday','fintechupdate','ere','internalcommspro','houcks','prospectpath','nedonboard','trendsvc','future-of-work-essentials','techround','slidebean','franchisemagazine','founderspass','failory','refind','fintechnext','build-raise-scale','remotive','eemagazine','builttosellnews','talentinsights','founder-pass','ee-magazine','pitchwall','demand-works','pitch-club','cashnut');;
    }

    dimension: utm_medium_paid_nonpaid_group {
      group_label: "UTM Parameters"
      description: "Paid mediums are article, display, native-ads, paid-company-listing, paid-content-syndication, paid-listicle, paid-lead-buy, paid-search, paid-social and paid-video, sponsored-newsletter."
      type: string
      sql:case --paid properly stamped mediums
        when ${TABLE}."UTM_MEDIUM" in ('article','display','native-ads','paid-company-listing','paid-content-syndication','paid-listicle','paid-lead-buy','paid-search','paid-social','paid-video','podcast','print-ad','sponsored-newsletter','sponsored-post') then 'paid'
        --paid old or wrongly stamped mediums
        when ${TABLE}."UTM_MEDIUM" in ('cpc','cpm','email-newsletter','ppc','paidsocial','paid','paid social') then 'paid'
        when regexp_like(${TABLE}."UTM_MEDIUM", '^[0-9]{11}$') and ${TABLE}."UTM_SOURCE" = 'google' then 'paid'
        --nonpaid properly stamped mediums
        when ${TABLE}."UTM_MEDIUM" in ('organic','direct','free-company-profile','company_profile' ,'contributed-content','email-sequence','email','event-sponsored-ad','intent-data','ooh','mm-content-synd','pdf','webinar','tradeshow-sponsorship','tradeshow-attendance-only','event','hosted-deel-event','in-app','self-signup','organic-community') then 'nonpaid'
        when left(${TABLE}."UTM_MEDIUM", 4) = 'int-' then 'nonpaid'
        --nonpaid old or wrongly stamped mediums
        when ${TABLE}."UTM_MEDIUM" in ('nonpaid','referral','email-blast','copy_mail','survey','Tradeshow','mql-email','deel-hosted-event','Webinar','direct-referral','direct','organic','content','banner', 'tradeshow', 'email+sequence', 'prospect newsletter') then 'nonpaid'
        when ${TABLE}."UTM_MEDIUM" is null and (${TABLE}."UTM_SOURCE" is null or ${TABLE}."UTM_SOURCE" in ('direct', 'tradeshow-sponsorship', 'google')) then 'nonpaid'
        --else
        else 'other' end;;
    }

    dimension: utm_medium_source {
      group_label: "UTM Parameters"
      type: string
      sql: CONCAT(${TABLE}."UTM_MEDIUM", ' / ', ${TABLE}."UTM_SOURCE") ;;
    }

  dimension: utm_source_pl_group {
    group_label: "UTM Parameters"
    description: "Grouping of utm_mediums / utm_source as required for P&L analysis. Mapping based on Google sheet definitions (https://docs.google.com/spreadsheets/d/1MVwgjpBmrHb8GDuWlQydWXGKKUD86OY-QBhB1e6r3GA)."
    type: string
    sql:  case
              --sponsored-post/newsletter
              when ${utm_medium} in ('sponsored-post') then 'sponsored-post'
              when ${utm_medium} in ('sponsored-newsletter') then 'sponsored-newsletter'
              --social
              when ${utm_medium} in ('social','organic-social','Linkedin','free-company-profile','company_profile','boosted-social') then 'social'
              when ${utm_medium} is null and ${utm_source} in ('linkedin') then 'social'
              --paid-social facebook/linkedin/other
              when ${utm_source} = 'linkedin' and ${utm_medium} in ('cpc','cpm','paid','paid-social') then 'paid-social / linkedin'
              when ${utm_source} = 'facebook' and ${utm_medium} in ('cpc','paid','paid-social') then 'paid-social / facebook'
              when ${utm_medium} in ('paid-social') and ${utm_source} not in ('facebook','linkedin') then 'other_paid-social'
              --paid-search bing/google
              when ${utm_medium} = 'paid-search' and ${utm_source} = 'bing' then 'paid-search / bing'
              when ${utm_medium} = 'paid-search' and ${utm_source} != 'bing' then 'paid-search / google'
              when ${utm_medium} = 'cpc' and ${utm_source} = 'google' then 'paid-search / google'
              when regexp_like(${utm_medium}, '^[0-9]{11}$') and ${utm_source} = 'google' then 'paid-search / google'
              --paid-listicle
              when ${utm_medium} in ('paid-listicle') then 'paid-listicle'
              when ${utm_medium} in ('cpc') and ${utm_source} in ('hrlineup','recruiterslineup') then 'paid-listicle'
              --paid-lead-buy/paid-company-listing
              when ${utm_medium} in ('paid-lead-buy', 'Paid-Lead-Buy') then 'paid-lead-buy'
              when ${utm_medium} in ('paid-company-listing') then 'paid-company-listing'
              --other_paid
              when ${utm_medium} in ('display','paid-video','podcast') then 'other_paid'
              when ${utm_medium} in ('cpc','cpm') and ${utm_source} in ('partner') then 'other_paid'
              when ${utm_medium} in ('course','organic') and ${utm_source} in ('partner') then 'other_paid'
              --organic
              when ${utm_medium} in ('webinar','Webinar','banner','course') and ${utm_source} in ('webinar','Webinar','deel_blog','gated_assets') then 'organic'
              when ${utm_medium} in ('organic','pdf') then 'organic'
              when ${utm_medium} is null and ${utm_source} in ('webinar') then 'organic'
              --mktg
              when ${utm_medium} in ('webinar','Webinar') and ${utm_source} in ('partnership','pave','Partner') then 'mktg'
              when ${utm_medium} in ('community','direct-referral','email','in-app','referral','self-signup','intercom','global-hiring-toolkit') then 'mktg'
              when ${utm_medium} is null and ${utm_source} in ('direct','global-hiring-toolkit','intercom') then 'mktg'
              --international
              when ${utm_medium} in ('int-content-synd','int-email','int-event','int-lead-buy','int-partner','int-parner','int-social','int-tradeshow','int-sponsored-newsletter','int-webinar','int-website','mm-content-synd') then 'international'
              when ${utm_medium} in ('event') and ${utm_source} in ('int-event') then 'international'
              when left(${utm_medium}, 4) = 'int-' then 'international'
              --events
              when ${utm_medium} in ('event') and ${utm_source} in ('Partner','event','partnership','partner') then 'events'
              when ${utm_medium} in ('deel-hosted-event','hosted-deel-event','tradeshow-attendance-only','tradeshow-sponsorship', 'Tradeshow', 'Hosted-Event') then 'events'
              -- direct
              when ${utm_medium} is null and ${utm_source} is null then 'direct'
              when ${utm_medium} in ('direct-referral') then 'direct'
              -- The rest
              else 'non-growth'
            end ;;
  }

  ##L3 OKR Custom Groupings

  dimension: paid_ads_okr_channel_grouping {
    group_label: "Paid Ads OKRs: Groupings"
    label: "UTM: Paid Ads OKR Grouping"
    type: string
    sql: case
    --Acquisition
    when ${utm_source} = 'google' and ${marketing_campaigns.campaign_group} = 'acq' and ${utm_medium} = 'paid-search' then 'Acq - Google Search'
    when ${utm_source} in ('google','youtube') and ${marketing_campaigns.campaign_group} = 'acq' and ${utm_medium} in ('paid-video','display') then 'Acq - Google/YT Display'
    when ${utm_source} = 'bing' and ${marketing_campaigns.campaign_group} = 'acq' then 'Acq - Bing'
    when ${utm_source} = 'facebook' and ${marketing_campaigns.campaign_group} in ('acq','q3') then 'Acq - Meta'
    when ${utm_source} = 'tiktok' and ${marketing_campaigns.campaign_group} = 'tt' then 'Acq - Test Paid-Search'
    when ${utm_medium} = 'ctv' and ${marketing_campaigns.campaign_group} = 'acq' then 'Acq - CTV'
    when ${utm_source} = 'linkedin' and ${marketing_campaigns.campaign_group} in ('acq', 'prosp', 'sc', 'conversations', 'li-lgf', 'conversation','retargeting') then 'Acq - LinkedIn'
    when ${utm_medium} in ('paid-listicle','paid-lead-buy','paid-company-listing') then 'Acq - ReviewSites/PaidListicle/LeadBuy'
    when ${marketing_campaigns.campaign_group} = 'acq' and ${utm_medium} in ('paid-search') then 'Acq - Test Paid-Search'
    when ${marketing_campaigns.campaign_group} = 'acq' and ${utm_medium} in ('paid-social') then 'Acq - Test Paid-Social'
    when ${marketing_campaigns.utm_medium} = 'paid-search' and ${utm_source} in ('google','googlr') and ${marketing_campaigns.campaign_group} not in ('engage','consider') then 'Acq - Google Search'
    when ${utm_source} = 'quora' and ${marketing_campaigns.campaign_group} != 'acq' and ${marketing_campaigns.campaign_group} != 'consider' then 'Acq - Test Paid-Social'
    when ${marketing_campaigns.campaign_group} = 'acq' then 'Acq - TestChannels'
    --Awareness
    when ${utm_source} = 'facebook' and ${marketing_campaigns.campaign_group} = 'aware' then 'Aware - Meta'
    when ${utm_medium} = 'ctv' and ${marketing_campaigns.campaign_group} = 'aware' then 'Aware - CTV'
    when ${utm_source} = 'linkedin' and ${marketing_campaigns.campaign_group} = 'aware' then 'Aware - LinkedIn'
    when ${utm_source} = 'tiktok' and ${marketing_campaigns.campaign_group} in ('aware','awareness') then 'Aware - Tiktok'
    when ${utm_source} in ('google','youtube') and ${marketing_campaigns.campaign_group} = 'aware' then 'Aware - Google/YT'
    when ${utm_source} = 'demandbase' and ${marketing_campaigns.campaign_group} = 'aware' then 'Aware - Test Display'
    when ${utm_medium} = 'display' and ${marketing_campaigns.campaign_group} = 'aware' then 'Aware - Test Display'
    when ${utm_medium} = 'podcast' and ${marketing_campaigns.campaign_group} = 'aware' then 'Aware - Podcast'
    --Consider
    when ${utm_source} = 'facebook' and ${marketing_campaigns.campaign_group} in ('engage','consider','engage-consideration') then 'Consider - Meta'
    when ${utm_medium} = 'ctv' and ${marketing_campaigns.campaign_group} in ('engage','consider') then 'Consider - CTV'
    when ${utm_source} = 'linkedin' and ${marketing_campaigns.campaign_group} in ('engage','consider','engage-consideration') then 'Consider - LinkedIn'
    when ${utm_source} = 'bing' and ${marketing_campaigns.campaign_group} in ('engage','consider') and ${utm_medium} != 'native-ads' then 'Consider - Bing'
    when ${utm_source} = 'google' and ${marketing_campaigns.campaign_group} in ('engage','consider') and ${utm_medium} = 'paid-search' then 'Consider - Google Search'
    when ${utm_source} in ('google','youtube') and ${marketing_campaigns.campaign_group} in ('engage','consider') and ${utm_medium} in ('paid-video','display') then 'Consider - Google/YT Display'
    when ${utm_medium} = 'sponsored-newsletter' then 'Consider - Newsletter'
    when ${utm_medium} = 'paid-content-syndication' and ${marketing_campaigns.campaign_group} in ('engage','consider') then 'Consider - ContentSync'
    when ${utm_medium} = 'sponsored-post' and ${marketing_campaigns.campaign_group} in ('engage','consider') then 'Consider - SponsoredPost'
    when ${marketing_campaigns.campaign_group} = 'consider' and ${utm_medium} in ('paid-search','paid-search') then 'Consider - Test Paid-Search'
    when ${marketing_campaigns.campaign_group} = 'consider' and ${utm_medium} in ('paid-social','paid-social') then 'Consider - Test Paid-Social'
    when ${utm_source} = 'demandbase' and ${marketing_campaigns.campaign_group} = 'engage' then 'Consider - Test Display'
    when ${utm_medium} = 'native-ads' and ${utm_source} = 'bing' and ${marketing_campaigns.campaign_group} = 'engage' then 'Consider - Test Paid Social '
    when ${marketing_campaigns.campaign_group} = 'consider' then 'Consider - TestChannels'
    else 'other' end ;;
  }

  dimension: paid_ads_okr_region_grouping {
    group_label: "Paid Ads OKRs: Groupings"
    label: "Paid Ads OKR: Region Grouping"
    type: string
    sql: case
        when ${marketing_campaigns.campaign_name} like '%^_ind-%' ESCAPE '^' then 'IND'
        when ${marketing_campaigns.campaign_name} like '%abm%' then 'IND'
        when ${marketing_campaigns.campaign_name} like '%abtest%' then 'WW'
        when ${marketing_campaigns.utm_source} like '%nytimes%' then 'WW'
        when ${marketing_campaigns.utm_source} = 'facebook' AND ${marketing_campaigns.campaign_name} like '%ww%' then 'WW'
        when ${dim_country.region_tier} in ('AMS-T1','NAM-T1') then 'AMS-T1'
        when ${dim_country.region_tier} in ('AMS-T2','LATAM-T2') then 'AMS-T2'
        when ${dim_country.region_tier} in ('AMS-T3','NAM-T2') then 'AMS-T3'
        when ${dim_country.region_tier} = 'APAC-T1' then 'APAC-T1'
        when ${dim_country.region_tier} = 'APAC-T2' then 'APAC-T2'
        when ${dim_country.region_tier} = 'APAC-T3' then 'APAC-T3'
        when ${dim_country.region_tier} in ('BRAZIL-T1','LATAM-T1') then 'BRAZIL-T1'
        when ${dim_country.region_tier} in ('EMEA-T1','EMEA-T1A','EMEA-T1B') then 'EMEA-T1'
        when ${dim_country.region_tier} = 'EMEA-T2' then 'EMEA-T2'
        when ${dim_country.region_tier} = 'EMEA-T3' then 'EMEA-T3'
        when ${dim_country.region_tier} in ('EMEA-T4','Africa') OR ${dim_country.region_tier} like '%AFRICA%' then 'EMEA-T4'
        when ${dim_country.region_tier} = 'EMEA-T5' then 'EMEA-T5'
        when ${dim_country.region_tier} = 'WW' then 'WW'
        else 'other' end;;
}

  dimension: utm_medium_inb_mktg_group {
    group_label: "UTM Parameters"
    label: "UTM Medium: Inb. Mktg Group"
    description: "Inbound Marketing Grouping of utm_source_pl_grouping (utm_mediums / utm_sources), where 'non-growth' = 'other', else 'inbound-mktg-all'."
    type: string
    sql: case when ${utm_source_pl_group} = 'non-growth' then 'other' else 'inbound-mktg-all' end;;
  }

    dimension: utm_campaign {
      group_label: "UTM Parameters"
      type: string
      sql: ${TABLE}."UTM_CAMPAIGN" ;;
    }

    dimension: utm_content {
      group_label: "UTM Parameters"
      type: string
      sql: LOWER(${TABLE}."UTM_CONTENT") ;;
    }

    dimension: utm_term {
      group_label: "UTM Parameters"
      type: string
      sql: ${TABLE}."UTM_TERM" ;;
    }

    dimension: utm_place {
      group_label: "UTM Parameters"
      type: string
      sql: ${TABLE}."UTM_PLACE" ;;
    }

    dimension: referrer {
      group_label: "UTM Parameters"
      type: string
      sql: ${TABLE}."REFERRER" ;;
    }
#}

#marketing_contents{
    dimension: stage_of_ad {
      view_label: "Marketing Contents"
      type: string
      sql: SPLIT_PART(${utm_content}, '_', 1) ;;
    }

    dimension: content_category {
      view_label: "Marketing Contents"
      type: string
      sql: SPLIT_PART(${utm_content}, '_', 2) ;;
    }

    dimension: content_type {
      view_label: "Marketing Contents"
      type: string
      sql: SPLIT_PART(${utm_content}, '_', 3) ;;
    }

    dimension: content_details {
      view_label: "Marketing Contents"
      type: string
      sql: SPLIT_PART(${utm_content}, '_', 4) ;;
    }

    dimension: language {
      view_label: "Marketing Contents"
      type: string
      sql: SPLIT_PART(${utm_content}, '_', 5) ;;
    }

    dimension: creative_name {
      view_label: "Marketing Contents"
      type: string
      sql: SPLIT_PART(${content_details}, '-', 1) ;;
    }

    dimension: other_details {
      view_label: "Marketing Contents"
      type: string
      sql: SPLIT_PART(${content_details}, '-', 2) ;;
    }

    dimension: other_details_2 {
      view_label: "Marketing Contents"
      type: string
      sql: SPLIT_PART(${content_details}, '-', 3) ;;
    }

  dimension: utm_ad_product_category {
    view_label: "Marketing Contents"
    group_label: "Product Category"
    label: "Ad/Content Name: Product"
    description: "Product category extracted from the ad-name (utm_content)."
    type: string
    sql: case when lower(replace(${utm_content},'_','-')) like any ('%gmobil%','%mobility%') then 'MOB'
          when lower(replace(${utm_content},'_','-')) like any ('%ghic%','%contractor%','%-ic-%','%ic-rtgall%') then 'IC / SHD'
            when lower(replace(${utm_content},'_','-')) like any ('%gheor%','%eor%','%countryhire%')  then 'EOR'
              when lower(replace(${utm_content},'_','-')) like any ('%-hr-%','%hris%','%hrms%','%deelhr%','%hcm%','%hr-rtgall%')  then 'DHR'
                when lower(replace(${utm_content},'_','-')) like any ('%-peo-%','%usp%','%ghpeo%','%peo-%','%benefitsadmin%') then 'PEO / USP'
            when lower(replace(${utm_content},'_','-')) like any ('%-gp-%','%payroll%','%gp-rtgall%') then 'GP'
          else 'General / Other' end;;
  }


#}

    dimension: utm_product_combo {
      label: "UTM Product Combo"
      type: string
      description: "UTM campaign name and UTM ad/content name product combo. It uses product info from ad/content name if possible. If not, it uses product info from campaign name. Else 'General / Other'"
      sql: case when ${utm_ad_product_category} != 'General / Other' then ${utm_ad_product_category} else ${marketing_campaigns.campaign_name_product} end;;
    }

  dimension: utm_term_product_category {
    view_label: "Marketing Contents"
    group_label: "Product Category"
    label: "UTM Term: Product"
    type: string
    description: "Product category extracted from the utm_term (search keyword when filtering utm_medium = 'paid-search')."
    sql: case when lower(${utm_term}) like any ('%eor%','%employer of record%','%global hiring%','%employee of record%', '%global hiring%','%hiring in%', '%hire%', '%hiring%') then 'EOR'
          when lower(${utm_term}) like any ('%contractor%', '%contingent%','%shield%','%freelancer%','%1099%','%contratistas%') then 'IC / SHD'
            when lower(${utm_term}) like any ('%payroll%','%pay%','%nomina%','%paie%','%portage salarial%','%pagos,paga%') then 'GP'
                when lower(${utm_term}) like any ('%mobility%','%immigration%','%visa%','%relocate%','%relocation%','%sponsor%','%immigratie%','%legalpad%') then 'MOB'
              when lower(${utm_term}) like any ('%peo%','%professional employer organization%','%professional employee organization%','%us payroll%','%domestic payroll%','%usa payroll%','%employee leasing%','%benefit%','%domestic payroll%','%local payroll%','%insurance%','%healthcare%','%401k%')  then 'PEO / USP'
          when lower(${utm_term}) like any ('%deel hr%','%deal hr%','%hris%','%hrms%','%hrit%','%hcm%','%engage%','%onboarding%','%survey%','%pto%','%rh%','%free%','%performance%','%lms%','%zavvy%','%time off%') then 'DHR'
        else 'General / Other' end;;
  }


    dimension: lead_source_category {
      group_label: "Prospect Details"
      description: "If value is set as 'Inbound-Marketing' or 'Inbound-Product' by Rev Ops team. It is masked as Marketing Direct. All other values expect null are masked as Marketing Influenced"
      type: string
      sql: ${TABLE}."LEAD_SOURCE_CATEGORY" ;;
    }

    dimension: lead_source_assets {
      group_label: "Prospect Details"
      type: string
      sql: ${TABLE}."LEAD_SOURCE_ASSETS" ;;
    }

    dimension: prospect_status {
      group_label: "Prospect Details"
      type: string
      sql: ${TABLE}."PROSPECT_STATUS" ;;
    }

    dimension: prospect_country_name {
      group_label: "Prospect Details"
      map_layer_name: countries
      type: string
      sql: ${TABLE}."PROSPECT_COUNTRY_NAME" ;;
    }

    dimension: prospect_frontier_score {
      group_label: "Prospect Details"
      type: string
      sql: ${TABLE}."PROSPECT_FRONTIER_SCORE" ;;
    }

    dimension: products_of_interest {
      group_label: "Prospect Details"
      type: string
      sql: ${TABLE}."PRODUCTS_OF_INTEREST" ;;
    }

  dimension: mql_reason {
    group_label: "Prospect Details"
    type: string
    sql: ${TABLE}."MQL_REASON" ;;
  }

  dimension: mql_reason_details {
    group_label: "Prospect Details"
    type: string
    sql: ${TABLE}."MQL_REASON_DETAILS" ;;
  }

    dimension: prospect_company_name {
      group_label: "Prospect Company Details"
      type: string
      sql: ${TABLE}."PROSPECT_COMPANY" ;;
    }

    dimension: prospect_company_website {
      group_label: "Prospect Company Details"
      type: string
      sql: ${TABLE}."PROSPECT_COMPANY_WEBSITE" ;;
    }

    dimension: prospect_company_industry {
      group_label: "Prospect Company Details"
      type: string
      sql: ${TABLE}."PROSPECT_COMPANY_INDUSTRY" ;;
    }

    dimension: prospect_company_size {
      group_label: "Prospect Company Details"
      type: string
      sql: ${TABLE}."PROSPECT_COMPANY_SIZE" ;;
    }

    dimension: prospect_company_size_group {
      group_label: "Prospect Company Details"
      type: string
      sql: case when ${TABLE}."PROSPECT_COMPANY_SIZE" in ('1-50', '51-200', '201-2000', '2000+') then ${TABLE}."PROSPECT_COMPANY_SIZE"
        else 'wrongly-populated' end;;
    }

    dimension: prospect_company_size_segment {
      group_label: "Prospect Company Details"
      type: string
      sql: ${TABLE}."PROSPECT_COMPANY_SIZE_SEGMENT" ;;
    }

    dimension: touchpoint_source {
      type: string
      sql: ${TABLE}."TOUCHPOINT_SOURCE" ;;
    }

    dimension: touchpoint_category {
      type: string
      sql: ${TABLE}."TOUCHPOINT_CATEGORY" ;;
    }

    dimension: prospect_multiplier {
      hidden: yes
      type: number
      sql: ${TABLE}."PROSPECT_MULTIPLIER" ;;
    }

    dimension: opportunity_multiplier {
      hidden: yes
      type: number
      sql: ${TABLE}."OPPORTUNITY_MULTIPLIER" ;;
    }

    dimension: opportunity_name {
      group_label: "Opportunity Details"
      type: string
      sql: ${TABLE}."OPPORTUNITY_NAME" ;;
      link: {
        label: "View Opportunity in Salesforce"
        url: "https://deel.lightning.force.com/lightning/r/Opportunity/{{ opportunity_id }}/view"
      }
    }

    dimension: opportunity_type {
      group_label: "Opportunity Details"
      type: string
      sql: ${TABLE}."OPPORTUNITY_TYPE" ;;
    }

    dimension: opportunity_stage_name {
      group_label: "Opportunity Details"
      type: string
      sql: ${TABLE}."STAGE_NAME" ;;
    }

    dimension: product_code_list {
      group_label: "Opportunity Details"
      type: string
      sql: ${TABLE}."PRODUCT_CODE_LIST" ;;
    }

    dimension: product_code_list_category_grouping {
      group_label: "Opportunity Details"
      label: "Product Code List (Marketing Grouping)"
      description: "Marketing product grouping based on the 'Product Code List'. Multi-product SQOs are grouped under 'General / Other'."
      type: string
      sql: case when replace(${product_code_list},'_','-')  like any ('%gp%') then 'GP'
             when replace(${product_code_list},'_','-')  like any ('%mob%') then 'MOB'
              when replace(${product_code_list},'_','-')  like any ('eor') then 'EOR'
                when replace(${product_code_list},'_','-')  like any ('%ic%','%shd%') then 'IC / SHD'
                  when replace(${product_code_list},'_','-')  like any ('%peo%','%usp%') then 'PEO / USP'
                    when replace(${product_code_list},'_','-')  like any ('%dhr%') then 'DHR'
                  when replace(${product_code_list},'_','-')  like any ('%eng%') then 'ENG'
                when replace(${product_code_list},'_','-')  like any ('%it%') then 'IT'
              else 'General / Other'
            end;;
    }


    dimension: is_multiple_product {
      group_label: "Opportunity Details"
      description: "True if the opportunity's line items have more than one primary product, excluding DHR"
      type: yesno
      sql: ${TABLE}."is_multi_product" ;;
    }

    dimension: qualifying_source_category {
      group_label: "Opportunity Details"
      description: "This value is set by Rev Ops team. It uses qualifying_source_category_c field on opportunity object of salesforce"
      type: string
      sql: ${TABLE}."QUALIFYING_SOURCE_CATEGORY" ;;
    }

    dimension: is_mkt_generated_new_opp {
      group_label: "Opportunity Details"
      description: "True if Opp Type is New Business and Qualifying Source is either Marketing Direct or Influenced."
      type: yesno
      sql: ${opportunity_type} in ('New Business', 'PAYGO - New Business') and ${qualifying_source_category} in ('Inbound Marketing Direct', 'Inbound Marketing Influenced') ;;
    }

    dimension: is_demandbase_paid_abm_account {
      group_label: "Acccount Details"
      description: "Boolean (Yes / No) to identify Salesforce Account IDs, which are being targeted by paid marketing using Demandbase."
      type: yesno
      sql:  ${TABLE}."IS_DEMANDBASE_PAID_ABM_ACCOUNT";;
    }

#salesforce_campaigns{
    dimension: salesforce_campaign_name {
      view_label: "Salesforce Campaigns"
      type: string
      sql: LOWER(${TABLE}."SALESFORCE_CAMPAIGN_NAME") ;;
    }

    dimension: campaign_year {
      view_label: "Salesforce Campaigns"
      type: string
      sql: split_part(${salesforce_campaign_name}, '_', 1) ;;
    }

    dimension: campaign_quarter {
      view_label: "Salesforce Campaigns"
      type: string
      sql: split_part(${salesforce_campaign_name}, '_', 2) ;;
    }

    dimension: campaign_region {
      view_label: "Salesforce Campaigns"
      type: string
      sql: split_part(${salesforce_campaign_name}, '_', 3) ;;
    }

    dimension: campaign_subregion_or_country {
      label: "Campaign Subregion or Country"
      view_label: "Salesforce Campaigns"
      type: string
      sql: split_part(${salesforce_campaign_name}, '_', 4) ;;
    }

    dimension: campaign_team {
      view_label: "Salesforce Campaigns"
      type: string
      sql: split_part(${salesforce_campaign_name}, '_', 5) ;;
    }

    dimension: campaign_format {
      view_label: "Salesforce Campaigns"
      type: string
      sql: split_part(${salesforce_campaign_name}, '_', 6) ;;
    }

    dimension: campaign_free_text_areas {
      view_label: "Salesforce Campaigns"
      type: string
      sql: split_part(${salesforce_campaign_name}, '_', 7) ;;
    }

    dimension: campaign_type {
      view_label: "Salesforce Campaigns"
      type: string
      sql: split_part(${salesforce_campaign_name}, '_', 8) ;;
    }
#}

    dimension: gated_content_name {
      group_label: "Salesforce Campaign Details"
      type: string
      sql: SPLIT_PART(${salesforce_campaign_name}, '_', 3) ;;
      description: "Gated content name is extracted from salesforce campaign name. Third element of campaign name by underscore indicates content name."
    }

#ids{
    dimension: touchpoint_id {
      primary_key: yes
      group_label: "IDs"
      type: string
      sql: ${TABLE}."TOUCHPOINT_ID" ;;
    }

    dimension: prospect_id {
      group_label: "IDs"
      type: string
      sql: ${TABLE}."PROSPECT_ID" ;;
    }

    dimension: lead_id {
      group_label: "IDs"
      type: string
      sql: ${TABLE}."LEAD_ID" ;;
      link: {
        label: "View Lead in Salesforce"
        url: "https://deel.lightning.force.com/lightning/r/Lead/{{ value }}/view"
      }
    }

    dimension: contact_id {
      group_label: "IDs"
      type: string
      sql: ${TABLE}."CONTACT_ID" ;;
      link: {
        label: "View Contact in Salesforce"
        url: "https://deel.lightning.force.com/lightning/r/Contact/{{ value }}/view"
      }
    }

  dimension: prospect_owner_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."PROSPECT_OWNER_ID" ;;
  }

  dimension: prospect_sdr_owner_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."PROSPECT_SDR_OWNER_ID" ;;
  }

  dimension: opportunity_owner_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_ID" ;;
  }

    dimension: heap_id {
      group_label: "IDs"
      type: string
      sql: ${TABLE}."HEAP_ID" ;;
    }

    dimension: hubspot_id {
      group_label: "IDs"
      type: number
      sql: ${TABLE}."HUBSPOT_ID" ;;
    }

    dimension: opportunity_id {
      group_label: "IDs"
      type: string
      sql: ${TABLE}."OPPORTUNITY_ID" ;;
      link: {
        label: "View Opportunity in Salesforce"
        url: "https://deel.lightning.force.com/lightning/r/Opportunity/{{ value }}/view"
      }
    }

  dimension: account_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }

    dimension: salesforce_campaign_id {
      group_label: "Salesforce Campaign Details"
      type: string
      sql: ${TABLE}."SALESFORCE_CAMPAIGN_ID" ;;
    }
#}

#timestamps{
    dimension_group: prospect_created {
      view_label: "Milestones"
      type: time
      timeframes: [raw, time, hour_of_day, date, day_of_week, day_of_month, week, month, quarter, year]
      sql: ${TABLE}."PROSPECT_CREATED_AT" ;;
    }

    dimension_group: marketing_qualified {
      view_label: "Milestones"
      type: time
      timeframes: [raw, time, day_of_week, date, week, month, quarter, year]
      sql: CAST(${TABLE}."MARKETING_QUALIFIED_AT" AS TIMESTAMP_NTZ) ;;
    }

    dimension_group: sales_ready {
      view_label: "Milestones"
      type: time
      timeframes: [day_of_week, date, week, month, quarter, year]
      sql: ${TABLE}."SALES_READY_DATE" ;;
    }

    dimension_group: sales_working {
      view_label: "Milestones"
      type: time
      timeframes: [raw, time, day_of_week, date, week, month, quarter, year]
      sql: CAST(${TABLE}."SALES_WORKING_AT" AS TIMESTAMP_NTZ) ;;
    }

    dimension_group: demo_occurred {
      view_label: "Milestones"
      type: time
      timeframes: [day_of_week, date, week, month, quarter, year]
      convert_tz: no
      datatype: date
      sql: ${TABLE}."FIRST_DEMO_OCCURRED_DATE" ;;
    }

    dimension_group: opportunity_created {
      view_label: "Milestones"
      type: time
      timeframes: [raw, time, hour_of_day, date, day_of_week, day_of_month, week, month, quarter, year]
      sql: ${TABLE}."OPPORTUNITY_CREATED_AT" ;;
    }

    dimension_group: sales_qualified {
      view_label: "Milestones"
      description: "The date the prospect's furthest advanced opportunity reached Sales Qualified status, if it did"
      type: time
      timeframes: [day_of_week, date, week, month, quarter, year]
      convert_tz: no
      datatype: date
      sql: ${TABLE}."SALES_QUALIFIED_DATE";;
    }

    dimension_group: opportunity_close {
      view_label: "Milestones"
      description: "The date when the prospect's furthest advanced opportunity was closed"
      type: time
      timeframes: [day_of_week, date, week, month, quarter, year]
      convert_tz: no
      datatype: date
      sql: ${TABLE}."OPPORTUNITY_CLOSE_DATE";;
    }

    dimension_group: touched {
      view_label: "Milestones"
      description: "The time when the prospect is exposed to marketing activity"
      type: time
      timeframes: [raw, time, day_of_week, date, week, month, quarter, year]
      sql: ${TABLE}."TOUCHED_AT";;
    }
#}

#mtd_flags{
    dimension: mtd_prospect_flag  {
      type: yesno
      hidden: yes
      sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', case when {% parameter date_approach %} in ('action', 'cohort', 'funnel') then ${TABLE}."PROSPECT_CREATED_AT"
        else ${TABLE}."TOUCHED_AT" end )  ;;
    }

    dimension: mtd_mql_flag  {
      type: yesno
      hidden: yes
      sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', case when {% parameter date_approach %} in ('action', 'cohort') then CAST(${TABLE}."MARKETING_QUALIFIED_AT" AS TIMESTAMP_NTZ)
                                                                      when {% parameter date_approach %} in ('funnel') then CAST(${TABLE}."PROSPECT_CREATED_AT" AS TIMESTAMP_NTZ)
                                                                      else ${TABLE}."TOUCHED_AT" end )  ;;
    }

    dimension: mtd_srl_flag  {
      type: yesno
      hidden: yes
      sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', case when {% parameter date_approach %} in ('action', 'cohort') then CAST(${TABLE}."SALES_READY_DATE" AS TIMESTAMP_NTZ)
                                                                      when {% parameter date_approach %} in ('funnel') then CAST(${TABLE}."PROSPECT_CREATED_AT" AS TIMESTAMP_NTZ)
                                                                      else ${TABLE}."TOUCHED_AT" end )  ;;
    }

    dimension: mtd_swl_flag  {
      type: yesno
      hidden: yes
      sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', case when {% parameter date_approach %} in ('action', 'cohort') then CAST(${TABLE}."SALES_WORKING_AT" AS TIMESTAMP_NTZ)
                                                                      when {% parameter date_approach %} in ('funnel') then CAST(${TABLE}."PROSPECT_CREATED_AT" AS TIMESTAMP_NTZ)
                                                                      else ${TABLE}."TOUCHED_AT" end )  ;;
    }

    dimension: mtd_demo_occurred_flag  {
      type: yesno
      hidden: yes
      sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', case when {% parameter date_approach %} in ('action', 'cohort') then CAST(${TABLE}."FIRST_DEMO_OCCURRED_DATE" AS TIMESTAMP_NTZ)
                                                                      when {% parameter date_approach %} in ('funnel') then CAST(${TABLE}."PROSPECT_CREATED_AT" AS TIMESTAMP_NTZ)
                                                                      else ${TABLE}."TOUCHED_AT" end )  ;;
    }

    dimension: mtd_opp_created_flag  {
      type: yesno
      hidden: yes
      sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', case when {% parameter date_approach %} in ('action', 'cohort') then CAST(${TABLE}."OPPORTUNITY_CREATED_AT" AS TIMESTAMP_NTZ)
                                                                      when {% parameter date_approach %} in ('funnel') then CAST(${TABLE}."PROSPECT_CREATED_AT" AS TIMESTAMP_NTZ)
                                                                      else ${TABLE}."TOUCHED_AT" end )  ;;
    }

    dimension: mtd_sqo_flag  {
      type: yesno
      hidden: yes
      sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', case when {% parameter date_approach %} in ('action', 'cohort') then CAST(${TABLE}."SALES_QUALIFIED_DATE" AS TIMESTAMP_NTZ)
                                                                      when {% parameter date_approach %} in ('funnel') then CAST(${TABLE}."PROSPECT_CREATED_AT" AS TIMESTAMP_NTZ)
                                                                      else ${TABLE}."TOUCHED_AT" end )  ;;
    }

    dimension: mtd_closed_won_flag  {
      type: yesno
      hidden: yes
      sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', case when {% parameter date_approach %} in ('action', 'cohort') then CAST(${TABLE}."OPPORTUNITY_CLOSE_DATE" AS TIMESTAMP_NTZ)
                                                                      when {% parameter date_approach %} in ('funnel') then CAST(${TABLE}."PROSPECT_CREATED_AT" AS TIMESTAMP_NTZ)
                                                                      else ${TABLE}."TOUCHED_AT" end )  ;;
    }
#}

#cohort_flags{
    dimension: cohort_mql_flag  {
      type: number
      hidden: yes
      sql: case when date_trunc('month', ${TABLE}."PROSPECT_CREATED_AT") = date_trunc('month', ${TABLE}."MARKETING_QUALIFIED_AT") then 1 end ;;
    }

    dimension: cohort_swl_flag  {
      type: number
      hidden: yes
      sql: case when date_trunc('month', ${TABLE}."PROSPECT_CREATED_AT") = date_trunc('month', ${TABLE}."SALES_WORKING_AT") then 1 end  ;;
    }

    dimension: cohort_demo_occurred_flag  {
      type: number
      hidden: yes
      sql: case when date_trunc('month', ${TABLE}."PROSPECT_CREATED_AT") = date_trunc('month', ${TABLE}."FIRST_DEMO_OCCURRED_DATE") then 1 end  ;;
    }

    dimension: cohort_opp_created_flag  {
      type: number
      hidden: yes
      sql: case when date_trunc('month', ${TABLE}."PROSPECT_CREATED_AT") = date_trunc('month', ${TABLE}."OPPORTUNITY_CREATED_AT") then 1 end  ;;
    }

    dimension: cohort_sqo_flag  {
      type: number
      hidden: yes
      sql: case when date_trunc('month', ${TABLE}."PROSPECT_CREATED_AT") = date_trunc('month', ${TABLE}."SALES_QUALIFIED_DATE") then 1 end  ;;
    }

    dimension: cohort_closed_flag  {
      type: number
      hidden: yes
      sql: case when date_trunc('month', ${TABLE}."PROSPECT_CREATED_AT") = date_trunc('month', ${TABLE}."OPPORTUNITY_CLOSE_DATE") then 1 end  ;;
    }
#}

#parameters{
    parameter: metric_aggregation_level {
      group_label: "Parameters"
      description: "Selection of aggregation level between full month and month to date"
      type: unquoted
      allowed_value: {label: "Full Month" value: "TotalMonth"}
      allowed_value: {label: "Month to Date" value: "MTD"}
    }

    parameter: period_component {
      group_label: "Parameters"
      description: "Selection of granularity of date from day to quarter"
      type: string
      allowed_value: {label: "Date" value: "Date"}
      allowed_value: {label: "Week" value: "Week"}
      allowed_value: {label: "Month" value: "Month"}
      allowed_value: {label: "Quarter" value: "Quarter"}
    }

    parameter: utm_component {
      group_label: "Parameters"
      description: "Selection of granularity of utm parameters"
      type: string
      allowed_value: {label: "Medium Paid-Nonpaid Grouping" value: "medium-paid"}
      allowed_value: {label: "Medium" value: "medium"}
      allowed_value: {label: "Medium & Source" value: "medium-source"}
      allowed_value: {label: "Source P&L Group" value: "source-pl-group"}
      allowed_value: {label: "Source" value: "source"}
    }

    parameter: date_approach {
      group_label: "Parameters"
      description: "Selection of metric counting approaches. Funnel date registers all metrics to prospect creation date. Action date registers all metrics to metric creation date.
      Cohort date filters metric if it happened in the same month of prospect creation. Funnel date is default value"
      type: string
      allowed_value: {label: "Action Date" value: "action"}
      allowed_value: {label: "Funnel Date" value: "funnel"}
      allowed_value: {label: "Cohort Date" value: "cohort"}
    }
#}

#dynamic_dimensions{
    dimension: d_utm_medium_source {
      group_label: "Dynamic Dimension"
      description: "Dynamic UTM grouping. It will be updated with UTM Component parameter."
      sql:
      case
        when {% parameter utm_component %} = 'medium-paid' then  ${utm_medium_paid_nonpaid_group}
        when {% parameter utm_component %} = 'medium' then ${utm_medium}
        when {% parameter utm_component %} = 'medium-source' then ${utm_medium_source}
        when {% parameter utm_component %} = 'source-pl-group' then ${utm_source_pl_group}
        when {% parameter utm_component %} = 'source' then ${utm_source}
      end ;;
    }

    dimension: d_propect_created_date {
      type: date
      group_label: "Dynamic Dimension"
      description: "Dynamic Prospect creation date. It will be updated with Period Component parameter."
      sql:
      case
        when {% parameter period_component %} = 'Date' then  date_trunc(day, ${TABLE}."PROSPECT_CREATED_AT")
        when {% parameter period_component %} = 'Week' then  date_trunc(week, ${TABLE}."PROSPECT_CREATED_AT")
        when {% parameter period_component %} = 'Month' then date_trunc(month, ${TABLE}."PROSPECT_CREATED_AT")
        when {% parameter period_component %} = 'Quarter' then date_trunc(quarter, ${TABLE}."PROSPECT_CREATED_AT")
      end ;;
    }

    dimension: d_mql_date {
      type: date
      group_label: "Dynamic Dimension"
      description: "Dynamic marketing qualified date. It will be updated with Period Component parameter."
      sql:
      case
        when {% parameter period_component %} = 'Date' then  date_trunc(day, ${TABLE}."MARKETING_QUALIFIED_AT")
        when {% parameter period_component %} = 'Week' then  date_trunc(week, ${TABLE}."MARKETING_QUALIFIED_AT")
        when {% parameter period_component %} = 'Month' then date_trunc(month, ${TABLE}."MARKETING_QUALIFIED_AT")
        when {% parameter period_component %} = 'Quarter' then date_trunc(quarter, ${TABLE}."MARKETING_QUALIFIED_AT")
      end ;;
    }

    dimension: d_srl_date {
      type: date
      group_label: "Dynamic Dimension"
      description: "Dynamic sales ready date. It will be updated with Period Component parameter."
      sql:
      case
        when {% parameter period_component %} = 'Date' then  date_trunc(day, ${TABLE}."SALES_READY_DATE")
        when {% parameter period_component %} = 'Week' then  date_trunc(week, ${TABLE}."SALES_READY_DATE")
        when {% parameter period_component %} = 'Month' then date_trunc(month, ${TABLE}."SALES_READY_DATE")
        when {% parameter period_component %} = 'Quarter' then date_trunc(quarter, ${TABLE}."SALES_READY_DATE")
      end ;;
    }


    dimension: d_swl_date {
      type: date
      group_label: "Dynamic Dimension"
      description: "Dynamic sales working date. It will be updated with Period Component parameter."
      sql:
      case
        when {% parameter period_component %} = 'Date' then  date_trunc(day, ${TABLE}."SALES_WORKING_AT")
        when {% parameter period_component %} = 'Week' then  date_trunc(week, ${TABLE}."SALES_WORKING_AT")
        when {% parameter period_component %} = 'Month' then date_trunc(month, ${TABLE}."SALES_WORKING_AT")
        when {% parameter period_component %} = 'Quarter' then date_trunc(quarter, ${TABLE}."SALES_WORKING_AT")
      end ;;
    }

    dimension: d_demo_occurred_date {
      type: date
      group_label: "Dynamic Dimension"
      description: "Dynamic demo occurred date. It will be updated with Period Component parameter."
      sql:
      case
        when {% parameter period_component %} = 'Date' then  date_trunc(day, ${TABLE}."FIRST_DEMO_OCCURRED_DATE")
        when {% parameter period_component %} = 'Week' then  date_trunc(week, ${TABLE}."FIRST_DEMO_OCCURRED_DATE")
        when {% parameter period_component %} = 'Month' then date_trunc(month, ${TABLE}."FIRST_DEMO_OCCURRED_DATE")
        when {% parameter period_component %} = 'Quarter' then date_trunc(quarter, ${TABLE}."FIRST_DEMO_OCCURRED_DATE")
      end ;;
    }

    dimension: d_opp_created_date {
      type: date
      group_label: "Dynamic Dimension"
      description: "Dynamic opportunity creation date. It will be updated with Period Component parameter."
      sql:
      case
        when {% parameter period_component %} = 'Date' then  date_trunc(day, ${TABLE}."OPPORTUNITY_CREATED_AT")
        when {% parameter period_component %} = 'Week' then  date_trunc(week, ${TABLE}."OPPORTUNITY_CREATED_AT")
        when {% parameter period_component %} = 'Month' then date_trunc(month, ${TABLE}."OPPORTUNITY_CREATED_AT")
        when {% parameter period_component %} = 'Quarter' then date_trunc(quarter, ${TABLE}."OPPORTUNITY_CREATED_AT")
      end ;;
    }


    dimension: d_sqo_date {
      type: date
      group_label: "Dynamic Dimension"
      description: "Dynamic sales qualified opportunity date. It will be updated with Period Component parameter."
      sql:
      case
        when {% parameter period_component %} = 'Date' then  date_trunc(day, ${TABLE}."SALES_QUALIFIED_DATE")
        when {% parameter period_component %} = 'Week' then  date_trunc(week, ${TABLE}."SALES_QUALIFIED_DATE")
        when {% parameter period_component %} = 'Month' then date_trunc(month, ${TABLE}."SALES_QUALIFIED_DATE")
        when {% parameter period_component %} = 'Quarter' then date_trunc(quarter, ${TABLE}."SALES_QUALIFIED_DATE")
      end ;;
    }


    dimension: d_opp_closed_date {
      type: date
      group_label: "Dynamic Dimension"
      description: "Dynamic opportunity closed date. It will be updated with Period Component parameter."
      sql:
      case
        when {% parameter period_component %} = 'Date' then  date_trunc(day, ${TABLE}."OPPORTUNITY_CLOSE_DATE")
        when {% parameter period_component %} = 'Week' then  date_trunc(week, ${TABLE}."OPPORTUNITY_CLOSE_DATE")
        when {% parameter period_component %} = 'Month' then date_trunc(month, ${TABLE}."OPPORTUNITY_CLOSE_DATE")
        when {% parameter period_component %} = 'Quarter' then date_trunc(quarter, ${TABLE}."OPPORTUNITY_CLOSE_DATE")
      end ;;
    }

    dimension: d_touched_date {
      type: date
      group_label: "Dynamic Dimension"
      description: "Dynamic touched date. It will be updated with Period Component parameter."
      sql:
      case
        when {% parameter period_component %} = 'Date' then  date_trunc(day, ${TABLE}."TOUCHED_AT")
        when {% parameter period_component %} = 'Week' then  date_trunc(week, ${TABLE}."TOUCHED_AT")
        when {% parameter period_component %} = 'Month' then date_trunc(month, ${TABLE}."TOUCHED_AT")
        when {% parameter period_component %} = 'Quarter' then date_trunc(quarter, ${TABLE}."TOUCHED_AT")
      end ;;
    }
#}
#}

    ##########
    #--SETS--#
    ##########
#{
    set: drill_set {
      fields: [contact_id, lead_id, opportunity_id, prospect_country_name, prospect_company_size, utm_medium, utm_source, marketing_campaigns.campaign_name, utm_content,
        touched_date, marketing_qualified_date, sales_ready_date, demo_occurred_date, sales_qualified_date, opportunity_close_date,
        num_downloads, num_marketing_qualified, num_sales_ready, num_demo, num_sales_qualified, num_closed_won, pipeline_arr_generated]
    }
#}

    ##############
    #--MEASURES--#
    ##############
#{
#conversions{
    measure: count {
      type: count
      drill_fields: [drill_set*]
    }

#download{
    measure: num_downloads {
      hidden: yes
      label: "# Download"
      description: "Count of Gated Asset Downloads"
      type: sum
      sql: ${TABLE}."DOWNLOADS" ;;
    }

    measure: num_downloads_mtd {
      hidden: yes
      description: "Count of Gated Asset Downloads - Month to Date"
      type: sum
      sql: ${TABLE}."DOWNLOADS" ;;
      filters: [mtd_prospect_flag: "yes"]
    }

    measure: d_num_downloads {
      label: "# Download"
      type: number
      group_label: "Conversions"
      description: "Full month or Month to Date count of gated asset downloads. This measure is updated by Metric Aggregation Level parameter."
      label_from_parameter: metric_aggregation_level
      sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_downloads_mtd}
      {% else %}
        ${num_downloads}
      {% endif %};;
      drill_fields: [drill_set*]
    }
#}

#prospect{
    measure: num_prospects {
      hidden: yes
      description: "Count of Prospect created"
      type: sum
      sql: ${prospect_multiplier} ;;
      value_format_name: decimal_1
    }

    measure: num_prospects_mtd {
      hidden: yes
      description: "Count of Prospect created - Month to Date"
      type: sum
      sql: ${prospect_multiplier} ;;
      value_format_name: decimal_1
      filters: [mtd_prospect_flag: "yes"]
    }

    measure: d_num_prospects {
      label: "# Prospect"
      type: number
      group_label: "Conversions"
      description: "Full month or Month to Date count of prospect created. This measure is updated by Metric Aggregation Level parameter."
      label_from_parameter: metric_aggregation_level
      sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_prospects_mtd}
      {% else %}
        ${num_prospects}
      {% endif %};;
      value_format_name: decimal_1
      drill_fields: [drill_set*]
    }
#}

#mql{
    measure: num_marketing_qualified {
      hidden: yes
      label: "# MQL"
      description: "Count of Marketing Qualified Leads"
      type: sum
      sql:
      case
          when {% parameter date_approach %} = 'cohort' then ${TABLE}."MARKETING_QUALIFIED" * ${prospect_multiplier} * ${cohort_mql_flag}
          else ${TABLE}."MARKETING_QUALIFIED" * ${prospect_multiplier}
      end ;;
      value_format_name: decimal_1
    }

    measure: num_marketing_qualified_mtd {
      hidden: yes
      description: "Count of Marketing Qualified Leads - Month to Date"
      type: sum
      sql:
      case
        when {% parameter date_approach %} = 'cohort' then ${TABLE}."MARKETING_QUALIFIED" * ${prospect_multiplier} * ${cohort_mql_flag}
        else ${TABLE}."MARKETING_QUALIFIED" * ${prospect_multiplier}
      end ;;
      value_format_name: decimal_1
      filters: [mtd_mql_flag: "yes"]
    }

    measure: d_num_marketing_qualified {
      label: "# MQL"
      type: number
      group_label: "Conversions"
      description: "Full month or Month to date count of marketing qualified leads. This measure is updated by Metric Aggregation Level parameter."
      label_from_parameter: metric_aggregation_level
      sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_marketing_qualified_mtd}
      {% else %}
        ${num_marketing_qualified}
      {% endif %};;
      value_format_name: decimal_1
      drill_fields: [drill_set*]
    }
#}

#srl{
    measure: num_sales_ready {
      hidden: yes
      label: "# SRL"
      description: "Count of Sales Ready Leads"
      type: sum
      sql:
      case
          when {% parameter date_approach %} = 'cohort' then ${TABLE}."SALES_READY" * ${prospect_multiplier} * ${cohort_mql_flag}
          else ${TABLE}."SALES_READY" * ${prospect_multiplier}
      end ;;
      value_format_name: decimal_1
    }

    measure: num_sales_ready_mtd {
      hidden: yes
      description: "Count of Sales Ready Leads - Month to Date"
      type: sum
      sql:
      case
        when {% parameter date_approach %} = 'cohort' then ${TABLE}."SALES_READY" * ${prospect_multiplier} * ${cohort_mql_flag}
        else ${TABLE}."SALES_READY" * ${prospect_multiplier}
      end ;;
      value_format_name: decimal_1
      filters: [mtd_srl_flag: "yes"]
    }

    measure: d_num_sales_ready {
      label: "# SRL"
      type: number
      group_label: "Conversions"
      description: "Full month or Month to date count of sales ready leads. This measure is updated by Metric Aggregation Level parameter."
      label_from_parameter: metric_aggregation_level
      sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_sales_ready_mtd}
      {% else %}
        ${num_sales_ready}
      {% endif %};;
      value_format_name: decimal_1
      drill_fields: [drill_set*]
    }
#}

#swl{
    measure: num_sales_working {
      hidden: yes
      description: "Count of Sales Working Leads"
      type: sum
      sql:
      case
        when {% parameter date_approach %} = 'cohort' then ${TABLE}."SALES_WORKING" * ${prospect_multiplier} * ${cohort_swl_flag}
        else ${TABLE}."SALES_WORKING" * ${prospect_multiplier}
      end ;;
      value_format_name: decimal_1
    }

    measure: num_sales_working_mtd {
      hidden: yes
      description: "Count of Sales Working Leads - Month to Date"
      type: sum
      sql:
      case
        when {% parameter date_approach %} = 'cohort' then ${TABLE}."SALES_WORKING" * ${prospect_multiplier} * ${cohort_swl_flag}
        else ${TABLE}."SALES_WORKING" * ${prospect_multiplier}
      end ;;
      value_format_name: decimal_1
      filters: [mtd_swl_flag: "yes"]
    }

    measure: d_num_sales_working {
      label: "# SWL"
      type: number
      group_label: "Conversions"
      description: "Full month or Month to date count of sales working leads. This measure is updated by Metric Aggregation Level parameter."
      label_from_parameter: metric_aggregation_level
      sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_sales_working_mtd}
      {% else %}
        ${num_sales_working}
      {% endif %};;
      value_format_name: decimal_1
      drill_fields: [drill_set*]
    }

#}

#demo{
    measure: num_demo {
      hidden: yes
      label: "# Demo"
      description: "Count of Demos Occurred"
      type: sum
      sql:
      case
        when {% parameter date_approach %} = 'cohort' then ${TABLE}."DEMO_OCCURRED" * ${prospect_multiplier} * ${cohort_demo_occurred_flag}
        else ${TABLE}."DEMO_OCCURRED" * ${prospect_multiplier}
      end ;;
      value_format_name: decimal_1
    }

    measure: num_demo_mtd {
      hidden: yes
      description: "Count of Demos Occurred - Month to Date"
      type: sum
      sql:
      case
        when {% parameter date_approach %} = 'cohort' then ${TABLE}."DEMO_OCCURRED" * ${prospect_multiplier} * ${cohort_demo_occurred_flag}
        else ${TABLE}."DEMO_OCCURRED" * ${prospect_multiplier}
      end ;;
      value_format_name: decimal_1
      filters: [mtd_demo_occurred_flag: "yes"]
    }

    measure: d_num_demo {
      label: "# Demo"
      type: number
      group_label: "Conversions"
      description: "Full month or Month to date count of Demos Occurred. This measure is updated by Metric Aggregation Level parameter."
      label_from_parameter: metric_aggregation_level
      sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_demo_mtd}
      {% else %}
        ${num_demo}
      {% endif %};;
      value_format_name: decimal_1
      drill_fields: [drill_set*]
    }

#}

#opportunity{
    measure: num_opportunity {
      hidden: yes
      description: "Count of Opportunities Created"
      type: sum
      sql:
      case
        when {% parameter date_approach %} = 'cohort' then ${opportunity_multiplier} * ${cohort_opp_created_flag}
        else ${opportunity_multiplier}
      end ;;
      value_format_name: decimal_1
    }

    measure: num_opportunity_mtd {
      hidden: yes
      description: "Count of Opportunities Created - Month to Date"
      type: sum
      sql:
      case
        when {% parameter date_approach %} = 'cohort' then ${opportunity_multiplier} * ${cohort_opp_created_flag}
        else ${opportunity_multiplier}
      end ;;
      value_format_name: decimal_1
      filters: [mtd_opp_created_flag: "yes"]
    }

    measure: d_num_opportunity {
      label: "# Opportunity"
      type: number
      group_label: "Conversions"
      description: "Full month or Month to date count of opportunities created. This measure is updated by Metric Aggregation Level parameter."
      label_from_parameter: metric_aggregation_level
      sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_opportunity_mtd}
      {% else %}
        ${num_opportunity}
      {% endif %};;
      value_format_name: decimal_1
      drill_fields: [drill_set*]
    }

#}

#sqo{
    measure: num_sales_qualified {
      hidden: yes
      label: "# SQO"
      description: "Count of Sales Qualified Opportunities"
      type: sum
      sql:
      case
        when {% parameter date_approach %} = 'cohort' then ${TABLE}."SALES_QUALIFIED" * ${opportunity_multiplier} * ${cohort_sqo_flag}
        else ${TABLE}."SALES_QUALIFIED" * ${opportunity_multiplier}
      end ;;
      value_format_name: decimal_1
    }

    measure: num_sales_qualified_mtd {
      hidden: yes
      description: "Count of Sales Qualified Opportunities - Month to Date"
      type: sum
      sql:
      case
        when {% parameter date_approach %} = 'cohort' then ${TABLE}."SALES_QUALIFIED" * ${opportunity_multiplier} * ${cohort_sqo_flag}
        else ${TABLE}."SALES_QUALIFIED" * ${opportunity_multiplier}
      end ;;
      value_format_name: decimal_1
      filters: [mtd_sqo_flag: "yes"]
    }

    measure: d_num_sales_qualified {
      label: "# SQO"
      type: number
      group_label: "Conversions"
      description: "Full month or Month to date count of sales qualified opportunities. This measure is updated by Metric Aggregation Level parameter."
      label_from_parameter: metric_aggregation_level
      sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_sales_qualified_mtd}
      {% else %}
        ${num_sales_qualified}
      {% endif %};;
      value_format_name: decimal_1
      drill_fields: [drill_set*]
    }

#closed_won{
    measure: num_closed_won {
      label: "# Closed Won"
      hidden: yes
      description: "Count of Closed Won Opportunities"
      type: sum
      sql:
      case
        when {% parameter date_approach %} = 'cohort' then ${TABLE}."CLOSED_WON" * ${opportunity_multiplier} * ${cohort_closed_flag}
        else ${TABLE}."CLOSED_WON" * ${opportunity_multiplier}
      end ;;
      value_format_name: decimal_1
    }

    measure: num_closed_won_mtd {
      hidden: yes
      description: "Count of Closed Won Opportunities - Month to Date"
      type: sum
      sql:
          case
            when {% parameter date_approach %} = 'cohort' then ${TABLE}."CLOSED_WON" * ${opportunity_multiplier} * ${cohort_closed_flag}
            else ${TABLE}."CLOSED_WON" * ${opportunity_multiplier}
          end ;;
      value_format_name: decimal_1
      filters: [mtd_closed_won_flag: "yes"]
    }

    measure: d_num_closed_won {
      label: "# Closed Won"
      type: number
      group_label: "Conversions"
      description: "Full month or Month to date count of closed won opportunities. This measure is updated by Metric Aggregation Level parameter."
      label_from_parameter: metric_aggregation_level
      sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_closed_won_mtd}
      {% else %}
        ${num_closed_won}
      {% endif %};;
      value_format_name: decimal_1
      drill_fields: [drill_set*]
    }
#}
#}

#revenues{
#pipeline_arr_generated{
    measure: pipeline_arr_generated {
      hidden: yes
      description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - All opportunities except Pre-qual"
      type: sum
      sql:
          case
            when {% parameter date_approach %} = 'cohort' then ${TABLE}."PIPELINE_ARR_GENERATED" * ${opportunity_multiplier} * ${cohort_sqo_flag}
            else ${TABLE}."PIPELINE_ARR_GENERATED" * ${opportunity_multiplier}
          end ;;
      value_format_name: usd_0
    }

    measure: pipeline_arr_generated_mtd {
      hidden: yes
      description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - All opportunities except Pre-qual"
      type: sum
      sql:
          case
            when {% parameter date_approach %} = 'cohort' then ${TABLE}."PIPELINE_ARR_GENERATED" * ${opportunity_multiplier} * ${cohort_sqo_flag}
            else ${TABLE}."PIPELINE_ARR_GENERATED" * ${opportunity_multiplier}
          end ;;
      value_format_name: usd_0
      filters: [mtd_sqo_flag: "yes"]
    }

    measure: d_pipeline_arr_generated {
      label: "$ Pipeline ARR Generated"
      description: "Full month or Month to date forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - All opportunities except Pre-qual"
      group_label: "Revenues"
      type: number
      sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${pipeline_arr_generated_mtd}
      {% else %}
        ${pipeline_arr_generated}
      {% endif %};;
      value_format_name: usd_0
      drill_fields: [drill_set*]
    }
#}

#pipeline_arr_open{
    measure: pipeline_arr_open {
      hidden: yes
      description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - Open opportunities(not Closed or Pre-qual)"
      type: sum
      sql:
          case
            when {% parameter date_approach %} = 'cohort' then ${TABLE}."PIPELINE_ARR_OPEN" * ${opportunity_multiplier} * ${cohort_sqo_flag}
            else ${TABLE}."PIPELINE_ARR_OPEN" * ${opportunity_multiplier}
          end ;;
      value_format_name: usd_0
    }

    measure: pipeline_arr_open_mtd {
      hidden: yes
      description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - Open opportunities(not Closed or Pre-qual)"
      type: sum
      sql:
          case
            when {% parameter date_approach %} = 'cohort' then ${TABLE}."PIPELINE_ARR_OPEN" * ${opportunity_multiplier} * ${cohort_sqo_flag}
            else ${TABLE}."PIPELINE_ARR_OPEN" * ${opportunity_multiplier}
          end ;;
      value_format_name: usd_0
      filters: [mtd_sqo_flag: "yes"]
    }

    measure: d_pipeline_arr_open {
      label: "$ Pipeline ARR Open"
      description: "Full month or Month to date forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - Open opportunities(not Closed or Pre-qual)"
      group_label: "Revenues"
      type: number
      sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${pipeline_arr_open_mtd}
      {% else %}
        ${pipeline_arr_open}
      {% endif %};;
      value_format_name: usd_0
      drill_fields: [drill_set*]
    }
#}

#closed_won_arr_forecast{
    measure: closed_won_arr_forecast {
      hidden: yes
      description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - Only Closed Won opportunities"
      type: sum
      sql:
          case
            when {% parameter date_approach %} = 'cohort' then ${TABLE}."CLOSED_WON_ARR_FORECAST" * ${opportunity_multiplier} * ${cohort_sqo_flag}
            else ${TABLE}."CLOSED_WON_ARR_FORECAST" * ${opportunity_multiplier}
          end ;;
      value_format_name: usd_0
    }

    measure: closed_won_arr_forecast_mtd {
      hidden: yes
      description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - Only Closed Won opportunities"
      type: sum
      sql:
          case
            when {% parameter date_approach %} = 'cohort' then ${TABLE}."CLOSED_WON_ARR_FORECAST" * ${opportunity_multiplier} * ${cohort_closed_flag}
            else ${TABLE}."CLOSED_WON_ARR_FORECAST" * ${opportunity_multiplier}
          end ;;
      value_format_name: usd_0
      filters: [mtd_closed_won_flag: "yes"]
    }

    measure: d_closed_won_arr_forecast {
      label: "$ Forecasted Closed Won ARR"
      description: "Full month or Month to date forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - Only Closed Won opportunities"
      group_label: "Revenues"
      type: number
      sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${closed_won_arr_forecast_mtd}
      {% else %}
        ${closed_won_arr_forecast}
      {% endif %};;
      value_format_name: usd_0
      drill_fields: [drill_set*]
    }
#}

#pipeline_arr_generated{
    measure: estimated_sqo_arr_forecast {
      hidden: yes
      description: "An estimate for Closed Won ARR Forecast, based on historic values for conversion from SQO to Closed Won"
      type: sum
      sql:
          case
            when {% parameter date_approach %} = 'cohort' then ${TABLE}."ESTIMATED_SQO_ARR_FORECAST" * ${opportunity_multiplier} * ${cohort_sqo_flag}
            else ${TABLE}."ESTIMATED_SQO_ARR_FORECAST" * ${opportunity_multiplier}
          end ;;
      value_format_name: usd_0
    }

    measure: estimated_sqo_arr_forecast_mtd {
      hidden: yes
      description: "An estimate for Closed Won ARR Forecast, based on historic values for conversion from SQO to Closed Won"
      type: sum
      sql:
          case
            when {% parameter date_approach %} = 'cohort' then ${TABLE}."ESTIMATED_SQO_ARR_FORECAST" * ${opportunity_multiplier} * ${cohort_sqo_flag}
            else ${TABLE}."ESTIMATED_SQO_ARR_FORECAST" * ${opportunity_multiplier}
          end ;;
      value_format_name: usd_0
      filters: [mtd_sqo_flag: "yes"]
    }

    measure: d_estimated_sqo_arr_forecast {
      label: "$ Estimated ARR Forecast"
      description: "Full month or Month to date - An estimate for Closed Won ARR Forecast, based on historic values for conversion from SQO to Closed Won"
      group_label: "Revenues"
      type: number
      sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${estimated_sqo_arr_forecast_mtd}
      {% else %}
        ${estimated_sqo_arr_forecast}
      {% endif %};;
      value_format_name: usd_0
      drill_fields: [drill_set*]
    }
#}
#}

#ratios{
    measure: prospect_to_mql {
      label: "% Prospect to MQL"
      group_label: "Ratios"
      type: number
      sql: 1.0 * ${d_num_marketing_qualified} / nullif(${d_num_prospects}, 0) ;;
      value_format_name: percent_2
    }

    measure: mql_to_swl {
      label: "% MQL to SWL"
      group_label: "Ratios"
      type: number
      sql: 1.0 * ${d_num_sales_working} / nullif(${d_num_marketing_qualified}, 0) ;;
      value_format_name: percent_2
    }

    measure: mql_to_srl {
      label: "% MQL to SRL"
      group_label: "Ratios"
      type: number
      sql: 1.0 * ${d_num_sales_ready} / nullif(${d_num_marketing_qualified}, 0) ;;
      value_format_name: percent_2
    }

    measure: mql_to_demo {
      label: "% MQL to Demo"
      group_label: "Ratios"
      type: number
      sql: 1.0 * ${d_num_demo} / nullif(${d_num_marketing_qualified}, 0) ;;
      value_format_name: percent_2
    }

    measure: swl_to_demo {
      label: "% SWL to Demo"
      group_label: "Ratios"
      type: number
      sql: 1.0 * ${d_num_demo} / nullif(${d_num_sales_working}, 0) ;;
      value_format_name: percent_2
    }

    measure: srl_to_swl {
      label: "% SRL to SWL"
      group_label: "Ratios"
      type: number
      sql: 1.0 * ${d_num_sales_working} / nullif(${d_num_sales_ready}, 0) ;;
      value_format_name: percent_2
    }

    measure: srl_to_demo {
      label: "% SRL to Demo"
      group_label: "Ratios"
      type: number
      sql: 1.0 * ${d_num_demo} / nullif(${d_num_sales_ready}, 0) ;;
      value_format_name: percent_2
    }

    measure: demo_to_sqo {
      label: "% Demo to SQO"
      group_label: "Ratios"
      type: number
      sql: 1.0 * ${d_num_sales_qualified} / nullif(${d_num_demo}, 0) ;;
      value_format_name: percent_2
    }

    measure: srl_to_sqo {
      label: "% SRL to SQO"
      group_label: "Ratios"
      type: number
      sql: 1.0 * ${d_num_sales_qualified} / nullif(${d_num_sales_ready}, 0) ;;
      value_format_name: percent_2
    }

    measure: sqo_to_closed_won {
      label: "% SQO to Closed Won"
      group_label: "Ratios"
      type: number
      sql: 1.0 * ${d_num_closed_won} / nullif(${d_num_sales_qualified}, 0) ;;
      value_format_name: percent_2
    }

    measure: mql_to_sqo {
      label: "% MQL to SQO"
      group_label: "Ratios"
      type: number
      sql: 1.0 * ${d_num_sales_qualified} / nullif(${d_num_marketing_qualified}, 0) ;;
      value_format_name: percent_2
    }

    measure: swl_to_sqo {
      label: "% SWL to SQO"
      group_label: "Ratios"
      type: number
      sql: 1.0 * ${d_num_sales_qualified} / nullif(${d_num_sales_working}, 0) ;;
      value_format_name: percent_2
    }

    measure: mql_to_closed_won {
      label: "% MQL to Closed Won"
      group_label: "Ratios"
      type: number
      sql: 1.0 * ${d_num_closed_won} / nullif(${d_num_marketing_qualified}, 0) ;;
      value_format_name: percent_2
    }

    measure: demo_to_closed_won {
      label: "% Demo to Closed Won"
      group_label: "Ratios"
      type: number
      sql: 1.0 * ${d_num_closed_won} / nullif(${d_num_demo}, 0) ;;
      value_format_name: percent_2
    }
#}

#sales_cycle{
    measure: prospect_to_mql_day_diff {
      group_label: "Sales Cycle (duration)"
      label: "Prospect to MQL day diff"
      description: "Average number of days between Prospect Created Date and Marketing Qualified Date."
      type: average
      value_format_name: decimal_1
      sql: DATEDIFF(day, ${prospect_created_date}, ${marketing_qualified_date}) ;;
    }

    measure: mql_to_swl_day_diff {
      group_label: "Sales Cycle (duration)"
      label: "MQL to SWL day diff"
      description: "Average number of days between Marketing Qualified Date and Sales Working Date."
      type: average
      value_format_name: decimal_1
      sql: DATEDIFF(day, ${marketing_qualified_date}, ${sales_working_date}) ;;
    }

    measure: swl_to_demo_day_diff {
      group_label: "Sales Cycle (duration)"
      label: "SWL to First Demo day diff"
      description: "Average number of days between Sales Working Date and First Demo Date."
      type: average
      value_format_name: decimal_1
      sql: DATEDIFF(day, ${sales_working_date}, ${demo_occurred_date}) ;;
    }

    measure: demo_to_sqo_day_diff {
      group_label: "Sales Cycle (duration)"
      label: "First Demo to SQO day diff"
      description: "Average number of days between First Demo Date and Sales Qualified Opp Date."
      type: average
      value_format_name: decimal_1
      sql: DATEDIFF(day, ${demo_occurred_date}, ${sales_qualified_date}) ;;
    }

    measure: sqo_to_closed_day_diff {
      group_label: "Sales Cycle (duration)"
      label: "SQL to Opp Closed day diff"
      description: "Average number of days between Sales Qualified Opportunity Date and Opp Closed Date."
      type: average
      value_format_name: decimal_1
      sql: DATEDIFF(day, ${sales_qualified_date}, ${opportunity_close_date}) ;;
    }

    measure: prospect_to_swl_day_diff {
      group_label: "Sales Cycle (duration)"
      label: "Prospect to SWL day diff"
      description: "Average number of days between Prospect Created Date and Sales Working Date."
      type: average
      value_format_name: decimal_1
      sql: DATEDIFF(day, ${prospect_created_date}, ${sales_working_date}) ;;
    }

    measure: prospect_to_sqo_day_diff {
      group_label: "Sales Cycle (duration)"
      label: "Prospect to SQO day diff"
      description: "Average number of days between Prospect Created Date and Sales Qualified Opp Date."
      type: average
      value_format_name: decimal_1
      sql: DATEDIFF(day, ${prospect_created_date}, ${sales_qualified_date}) ;;
    }

    measure: mql_to_sqo_day_diff {
      group_label: "Sales Cycle (duration)"
      label: "MQL to SQO day diff"
      description: "Average number of days between Marketing Qualified Date and Sales Qualified Opp Date."
      type: average
      value_format_name: decimal_1
      sql: DATEDIFF(day, ${marketing_qualified_date}, ${sales_qualified_date}) ;;
    }

    measure: swl_to_sqo_day_diff {
      group_label: "Sales Cycle (duration)"
      label: "SWL to SQO day diff"
      description: "Average number of days between Sales Working Date and Sales Qualified Opp Date."
      type: average
      value_format_name: decimal_1
      sql: DATEDIFF(day, ${sales_working_date}, ${sales_qualified_date}) ;;
    }
#}
#}
  }
