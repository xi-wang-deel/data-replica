view: paid_marketing_performance {
  sql_table_name:
    -- if dev -- dev_analytics.marketing.paid_marketing_performance
    -- if prod -- analytics.marketing.paid_marketing_performance
    ;;

  #################
  #--DIMENSIONS--#
  #################
#{
  dimension_group: traffic {
    type: time
    timeframes: [day_of_week, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."TRAFFIC_DATE" ;;
  }

#utm_parameters{
  dimension: utm_medium {
    group_label: "UTM Parameters"
    type: string
    sql: LOWER(${TABLE}."UTM_MEDIUM") ;;
  }

  dimension: utm_source {
    group_label: "UTM Parameters"
    type: string
    sql: LOWER(${TABLE}."UTM_SOURCE") ;;
  }

  dimension: utm_medium_source {
    group_label: "UTM Parameters"
    type: string
    sql: CONCAT(${utm_medium}, ' / ', ${utm_source}) ;;
  }

  dimension: utm_campaign {
    group_label: "UTM Parameters"
    type: string
    sql: lower(${TABLE}."UTM_CAMPAIGN");;
  }

  dimension: is_free_spend {
    group_label: "Flags"
    label: "Flag: Is Free Ad-Spend"
    type: yesno
    sql: ${TABLE}."IS_FREE_SPEND" ;;
    description: "Flags whether a marketing spend is free (yes) or paid (no). Set to no to exclude free ad costs from metrics; set to yes to view and analyze free spend ads."
  }

  dimension: utm_content {
    group_label: "UTM Parameters"
    type: string
    sql: LOWER(${TABLE}."UTM_CONTENT") ;;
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
              when ${utm_medium} in ('paid-lead-buy') then 'paid-lead-buy'
              when ${utm_medium} in ('paid-company-listing') then 'paid-company-listing'
              --other_paid
              when ${utm_medium} in ('display','paid-video','podcast') then 'other_paid'
              when ${utm_medium} in ('cpc','cpm') and ${utm_source} in ('partner') then 'other_paid'
              when ${utm_medium} in ('course','organic') and ${utm_source} in ('partner') then 'other_paid'
              when ${utm_medium} in ('paid-content-syndication') then 'other_paid'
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
              --events
              when ${utm_medium} in ('event') and ${utm_source} in ('Partner','event','partnership','partner') then 'events'
              when ${utm_medium} in ('deel-hosted-event','hosted-deel-event','tradeshow-attendance-only','tradeshow-sponsorship') then 'events'
              -- null (no utm_medium/source)
              when ${utm_medium} is null and ${utm_source} is null then null
              -- The rest
              else 'non-growth'
            end ;;
  }

  dimension: utm_medium_inb_mktg_group {
    group_label: "UTM Parameters"
    label: "UTM Medium: Inb. Mktg Group"
    description: "Inbound Marketing Grouping of utm_source_pl_grouping (utm_mediums / utm_sources), where 'non-growth' = 'other', else 'inbound-mktg-all'."
    type: string
    sql: case when ${utm_source_pl_group} = 'non-growth' then 'other' else 'inbound-mktg-all' end;;
  }
#}

  dimension: utm_product_combo {
    label: "UTM Product Combo"
    type: string
    description: "UTM campaign name and UTM ad/content name product combo. It uses product info from ad/content name if possible. If not, it uses product info from campaign name. Else 'General / Other'"
    sql: case when ${utm_ad_product_category} != 'General / Other' then ${utm_ad_product_category} else ${marketing_campaigns.campaign_name_product} end;;
  }

  dimension: primary_product_code_combo {
    label: "Primary Product Code (Combo)"
    type: string
    description: "Primary Product Code taken from Ad Name (if possible), else from the campaign"
    sql: case when (${marketing_ads.ad_primary_product_code} != 'no_primary_product_attributed' and ${marketing_ads.ad_primary_product_code} is not null) then ${marketing_ads.ad_primary_product_code} else ${marketing_campaigns.primary_product_code} end;;
  }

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
    label: "Ad/Content Name: Product"
    description: "Product category extracted from the ad-name (utm_content)."
    type: string
    sql: case when lower(replace(${utm_content},'_','-')) like any ('%gmobil%','%mobility%') then 'MOB'
          when lower(replace(${utm_content},'_','-')) like any ('%ghic%','%contractor%','%-ic-%','%ic-rtgall%') then 'IC / SHD'
            when lower(replace(${utm_content},'_','-')) like any ('%gheor%','%eor%','%countryhire%')  then 'EOR'
              when lower(replace(${utm_content},'_','-')) like any ('%-hr-%','%hris%','%hrms%','%deelhr%','%hcm%','%hr-rtgall%')  then 'DHR'
                when lower(replace(${utm_content},'_','-')) like any ('%-peo-%','%usp%','%ghpeo%','%peo-%','%benefitsadmin%') then 'PEO / USP'
              when lower(replace(${utm_content},'_','-')) like any ('%-gp-%','%payroll%','%gp-rtgall%') then 'GP'
            when lower(replace(${utm_content},'_','-')) like any ('%-it-%','%deelit%','%hofy%','%equipment%') then 'IT'
          else 'General / Other'
        end;;
  }
#}

  dimension: iso_country_code_2 {
    type: string
    sql: ${TABLE}."ISO_COUNTRY_CODE_2" ;;
  }

  dimension: combo_region_tier {
    label: "Region Tier Combo"
    description: "This combo dimension uses prospect region tier for cost by country breakdown provided paid channels and it uses campaign region tier for others."
    type: string
    sql: case
          when ${dim_country.region_tier} is not null then ${dim_country.region_tier}
          when ${marketing_campaigns.campaign_region} = 'ww' then upper(${marketing_campaigns.campaign_region})
          when ${marketing_campaigns.campaign_region} = 'nam' and ${marketing_campaigns.campaign_tier} = 't1' then 'AMS-T1'
          when ${marketing_campaigns.campaign_region} = 'nam' and ${marketing_campaigns.campaign_tier} = 't2' then 'AMS-T3'
          when ${marketing_campaigns.campaign_region} = 'emea' and ${marketing_campaigns.campaign_tier} in ('t1a','t1b') then 'EMEA-T1'
          when ${marketing_campaigns.campaign_region} = 'latam' and ${marketing_campaigns.campaign_tier} = 't1' then 'BRAZIL-T1'
          when ${marketing_campaigns.campaign_region} = 'latam' and ${marketing_campaigns.campaign_tier} = 't2' then 'AMS-T2'
          else upper(concat(${marketing_campaigns.campaign_region}, '-', ${marketing_campaigns.campaign_tier}))
        end ;;
  }

  dimension: region_tier_campaign {
    hidden: yes
    type: string
    sql: case
          when ${marketing_campaigns.campaign_region} = 'ww' then upper(${marketing_campaigns.campaign_region})
          when ${marketing_campaigns.campaign_region} = 'nam' and ${marketing_campaigns.campaign_tier} = 't1' then 'AMS-T1'
          when ${marketing_campaigns.campaign_region} = 'nam' and ${marketing_campaigns.campaign_tier} = 't2' then 'AMS-T3'
          when ${marketing_campaigns.campaign_region} = 'emea' and ${marketing_campaigns.campaign_tier} in ('t1a','t1b') then 'EMEA-T1'
          when ${marketing_campaigns.campaign_region} = 'latam' and ${marketing_campaigns.campaign_tier} = 't1' then 'BRAZIL-T1'
          when ${marketing_campaigns.campaign_region} = 'latam' and ${marketing_campaigns.campaign_tier} = 't2' then 'AMS-T2'
          else upper(concat(${marketing_campaigns.campaign_region}, '-', ${marketing_campaigns.campaign_tier}))
        end ;;
  }

  ##L3 OKR Custom Groupings

  dimension: paid_ads_okr_channel_grouping {
    group_label: "Paid Ads OKRs: Groupings"
    label: "Paid Ads OKR: Channel Grouping"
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
          when ${utm_source} = 'xing' and ${marketing_campaigns.campaign_group} = 'aware' then 'Aware - Test Display'
          when ${utm_source} = 'reddit' and ${marketing_campaigns.campaign_group} = 'aware' then 'Aware - Test Paid Social'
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
          when ${marketing_campaigns.campaign_group} = 'consider' and ${utm_medium} in ('paid-search') then 'Consider - Test Paid-Search'
          when ${marketing_campaigns.campaign_group} = 'consider' and ${utm_medium} in ('paid-social') then 'Consider - Test Paid-Social'
          when ${utm_source} = 'demandbase' and ${marketing_campaigns.campaign_group} = 'engage' then 'Consider - Test Display'
          when ${utm_medium} = 'native-ads' and ${utm_source} = 'bing' and ${marketing_campaigns.campaign_group} = 'engage' then 'Consider - Test Paid-Social'
          when ${marketing_campaigns.campaign_group} = 'consider' then 'Consider - TestChannels'
          else 'other' end ;;
  }

  dimension: paid_ads_okr_region_grouping {
    group_label: "Paid Ads OKRs: Groupings"
    label: "Paid Ads OKR: Region Grouping"
    type: string
    sql: case
        when ${marketing_campaigns.campaign_name} like any ('%^_ind-%','%-ind-%') ESCAPE '^' then 'IND'
        when ${marketing_campaigns.campaign_name} like '%abm%' then 'IND'
        when ${marketing_campaigns.campaign_name} like '%abtest%' then 'WW'
        when ${marketing_campaigns.utm_source} like '%nytimes%' then 'WW'
        when ${marketing_campaigns.utm_medium} like '%paid-content-syndication%' then 'WW'
        when ${marketing_campaigns.utm_source} = 'facebook' AND ${marketing_campaigns.campaign_name} like '%ww%' then 'WW'
        when ${paid_marketing_performance.combo_region_tier} in ('AMS-T1','NAM-T1') then 'AMS-T1'
        when ${paid_marketing_performance.combo_region_tier} in ('AMS-T2','LATAM-T2') then 'AMS-T2'
        when ${paid_marketing_performance.combo_region_tier} in ('AMS-T3','NAM-T2') then 'AMS-T3'
        when ${paid_marketing_performance.combo_region_tier} = 'APAC-T1' then 'APAC-T1'
        when ${paid_marketing_performance.combo_region_tier} = 'APAC-T2' then 'APAC-T2'
        when ${paid_marketing_performance.combo_region_tier} = 'APAC-T3' then 'APAC-T3'
        when ${paid_marketing_performance.combo_region_tier} in ('BRAZIL-T1','LATAM-T1') then 'BRAZIL-T1'
        when ${paid_marketing_performance.combo_region_tier} in ('EMEA-T1','EMEA-T1A','EMEA-T1B','EMEA-T1a','EMEA-T1b') then 'EMEA-T1'
        when ${paid_marketing_performance.combo_region_tier} = 'EMEA-T2' then 'EMEA-T2'
        when ${paid_marketing_performance.combo_region_tier} = 'EMEA-T3' then 'EMEA-T3'
        when ${paid_marketing_performance.combo_region_tier} in ('EMEA-T4','Africa','AFRICA') OR ${paid_marketing_performance.combo_region_tier} like '%AFRICA%' then 'EMEA-T4'
        when ${paid_marketing_performance.combo_region_tier} = 'EMEA-T5' then 'EMEA-T5'
        when ${paid_marketing_performance.combo_region_tier} = 'WW' then 'WW'
        else 'other' end;;
  }

  dimension: paid_ads_okr_region_grouping_comparison {
    group_label: "Paid Ads OKRs: Groupings"
    label: "Paid Ads OKR: Region Grouping (CL)"
    hidden: yes
    type: string
    sql: case
      when ${marketing_campaigns.campaign_name} like any ('%^_ind-%','%-ind-%') ESCAPE '^' then 'IND'
      when ${marketing_campaigns.campaign_name} like '%abm%' then 'IND'
      when ${marketing_campaigns.campaign_name} like '%abtest%' then 'WW'
      when ${marketing_campaigns.utm_source} like '%nytimes%' then 'WW'
      when ${marketing_campaigns.utm_source} = 'facebook' AND ${marketing_campaigns.campaign_name} like '%ww%' then 'WW'
      when ${region_tier_campaign} in ('AMS-T1','NAM-T1') then 'AMS-T1'
      when ${region_tier_campaign} in ('AMS-T2','LATAM-T2') then 'AMS-T2'
      when ${region_tier_campaign} in ('AMS-T3','NAM-T2') then 'AMS-T3'
      when ${region_tier_campaign} = 'APAC-T1' then 'APAC-T1'
      when ${region_tier_campaign} = 'APAC-T2' then 'APAC-T2'
      when ${region_tier_campaign} = 'APAC-T3' then 'APAC-T3'
      when ${region_tier_campaign} in ('BRAZIL-T1','LATAM-T1') then 'BRAZIL-T1'
      when ${region_tier_campaign} in ('EMEA-T1','EMEA-T1A','EMEA-T1B','EMEA-T1a','EMEA-T1b') then 'EMEA-T1'
      when ${region_tier_campaign} = 'EMEA-T2' then 'EMEA-T2'
      when ${region_tier_campaign} = 'EMEA-T3' then 'EMEA-T3'
      when ${region_tier_campaign} in ('EMEA-T4','Africa','AFRICA') OR ${region_tier_campaign} like '%AFRICA%' then 'EMEA-T4'
      when ${region_tier_campaign} = 'EMEA-T5' then 'EMEA-T5'
      when ${region_tier_campaign} = 'WW' then 'WW'
      else 'other' end;;
  }

  dimension: flag_evergreen_campaigns {
    hidden: yes
    type: string
    sql: ${marketing_campaigns.flag_evergreen_campaigns};;
  }

#dynamic_period_over_period_comparison
  parameter: period_comparison_selector {
    group_label: "Parameter"
    label: "Period-over-Period: Selector"
    description: "Select pre-set period-over-period dimensions. (Used together with Current vs Previous Period (Period-over-Period)."
    type: string
    allowed_value: {
      label: "Last 30 Days vs Previous 30 Days"
      value: "Last 30 Days vs Previous 30 Days"
    }
    allowed_value: {
      label: "Current Month vs Last Month (MTD)"
      value: "Current Month vs Last Month (MTD)"
    }
    allowed_value: {
      label: "Current Month vs Last Month (Complete)"
      value: "Current Month vs Last Month (Complete)"
    }
    allowed_value: {
      label: "Last Month vs Previous Month"
      value: "Last Month vs Previous Month"
    }
    allowed_value: {
      label: "Current Quarter vs Last Quarter (QTD)"
      value: "Current Quarter vs Last Quarter (QTD)"
    }
    allowed_value: {
      label: "Current Quarter vs Last Quarter (Complete)"
      value: "Current Quarter vs Last Quarter (Complete)"
    }
    allowed_value: {
      label: "Last Quarter vs Previous Quarter"
      value: "Last Quarter vs Previous Quarter"
    }
  }

  dimension: current_vs_previous_period_advanced {
    group_label: "Period-over-Period"
    label: "Current vs Previous Period"
    description: "Dimension which segments the data into 2 distinctive periods for easy comparison of KPIs. (Used together with Period-over-Period: Selector (Parameter)."
    type: string
    sql:
      case
      --Last 30 days vs previous 30 days
          when {% parameter period_comparison_selector %} = 'Last 30 Days vs Previous 30 Days'
              and ${TABLE}."TRAFFIC_DATE" between dateadd(day, -30, current_date) and dateadd(day, -1, current_date)
            then ' Last 30 Days'
          when {% parameter period_comparison_selector %} = 'Last 30 Days vs Previous 30 Days'
              and ${TABLE}."TRAFFIC_DATE" between dateadd(day, -60, current_date) and dateadd(day, -31, current_date)
            then 'Previous 30 Days'
      --Current Month vs Last Month (MTD)
          when {% parameter period_comparison_selector %} = 'Current Month vs Last Month (MTD)'
              and ${TABLE}."TRAFFIC_DATE" between date_trunc(month, current_date) and current_date()
            then ' Current Month'
          when {% parameter period_comparison_selector %} = 'Current Month vs Last Month (MTD)'
              and ${TABLE}."TRAFFIC_DATE" between date_trunc(month, dateadd(month, -1, current_date())) and dateadd(month, -1, current_date())
            then 'Last Month (MTD)'
      --Current Month vs Last Month (Complete)
          when {% parameter period_comparison_selector %} = 'Current Month vs Last Month (Complete)'
              and ${TABLE}."TRAFFIC_DATE" between date_trunc(month, current_date) and current_date()
            then ' Current Month'
          when {% parameter period_comparison_selector %} = 'Current Month vs Last Month (Complete)'
              and date_trunc(month, ${TABLE}."TRAFFIC_DATE") = date_trunc(month, dateadd(month, -1, current_date))
            then 'Last Month (Complete)'
      --Last Month vs Previous Month (Complete)
          when {% parameter period_comparison_selector %} = 'Last Month vs Previous Month'
              and date_trunc(month, ${TABLE}."TRAFFIC_DATE") = date_trunc(month, dateadd(month, -1, current_date))
            then ' Last Month'
          when {% parameter period_comparison_selector %} = 'Last Month vs Previous Month'
              and date_trunc(month, ${TABLE}."TRAFFIC_DATE") = date_trunc(month, dateadd(month, -2, current_date))
            then 'Previous Month'
            --Current Quarter vs Last Quarter (MTD)
          when {% parameter period_comparison_selector %} = 'Current Quarter vs Last Quarter (QTD)'
              and date_trunc(quarter,${TABLE}."TRAFFIC_DATE") = date_trunc(quarter, current_date)
            then ' Current Quarter'
          when {% parameter period_comparison_selector %} = 'Current Quarter vs Last Quarter (QTD)'
              and ${TABLE}."TRAFFIC_DATE" between date_trunc(quarter, dateadd(quarter, -1, current_date())) and dateadd(quarter, -1, current_date())
            then 'Last Quarter (QTD)'
      --Current Quarter vs Last Quarter (Complete)
          when {% parameter period_comparison_selector %} = 'Current Quarter vs Last Quarter (Complete)'
              and date_trunc(quarter,${TABLE}."TRAFFIC_DATE") = date_trunc(quarter, current_date)
            then ' Current Quarter'
          when {% parameter period_comparison_selector %} = 'Current Quarter vs Last Quarter (Complete)'
              and date_trunc(quarter, ${TABLE}."TRAFFIC_DATE") = date_trunc(quarter, dateadd(quarter, -1, current_date))
            then 'Last Quarter (Complete)'
      --Last Quarter vs Previous Quarter (Complete)
          when {% parameter period_comparison_selector %} = 'Last Quarter vs Previous Quarter'
              and date_trunc(quarter, ${TABLE}."TRAFFIC_DATE") = date_trunc(quarter, dateadd(quarter, -1, current_date))
            then ' Last Quarter'
          when {% parameter period_comparison_selector %} = 'Last Quarter vs Previous Quarter'
              and date_trunc(quarter, ${TABLE}."TRAFFIC_DATE") = date_trunc(quarter, dateadd(quarter, -2, current_date))
            then 'Previous Quarter'
      end;;
  }


#flags_parameters_dynamic_dimensions{
  dimension: mtd_flag  {
    type: yesno
    hidden: yes
    sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${TABLE}."TRAFFIC_DATE" )  ;;
  }

  dimension: acq_camp_flag  {
    type: yesno
    hidden: yes
    sql: iff(${marketing_campaigns.campaign_group} = 'acq', true, false)  ;;
  }

  parameter: metric_aggregation_level {
    group_label: "Parameter"
    description: "Selection of aggregation level between full month and month to date"
    type: unquoted
    allowed_value: {label: "Full Month" value: "TotalMonth"}
    allowed_value: {label: "Month to Date" value: "MTD"}
  }

  parameter: period_component {
    group_label: "Parameter"
    description: "Selection of granularity of date from day to quarter"
    type: string
    allowed_value: {label: "Date" value: "Date"}
    allowed_value: {label: "Week" value: "Week"}
    allowed_value: {label: "Month" value: "Month"}
    allowed_value: {label: "Quarter" value: "Quarter"}
    default_value: "Day"
  }

  parameter: utm_component {
    group_label: "Parameter"
    description: "Selection of granularity of utm parameters"
    type: string
    allowed_value: {label: "Medium" value: "medium"}
    allowed_value: {label: "Medium & Source" value: "medium-source"}
    allowed_value: {label: "Source" value: "source"}
  }

  dimension: d_traffic_date {
    group_label: "Dynamic Dimension"
    type: date
    description: "Dynamic traffic date. It will be updated with Period Component parameter."
    sql:
      case
        when {% parameter period_component %} = 'Date' then date_trunc(day, ${TABLE}."TRAFFIC_DATE")
        when {% parameter period_component %} = 'Week' then date_trunc(week, ${TABLE}."TRAFFIC_DATE")
        when {% parameter period_component %} = 'Month' then date_trunc(month, ${TABLE}."TRAFFIC_DATE")
        when {% parameter period_component %} = 'Quarter' then date_trunc(quarter, ${TABLE}."TRAFFIC_DATE")
      end ;;
  }

  dimension: d_utm_medium_source {
    group_label: "Dynamic Dimension"
    description: "Dynamic UTM grouping. It will be updated with UTM Component parameter."
    sql:
      case
        when {% parameter utm_component %} = 'medium' then ${utm_medium}
        when {% parameter utm_component %} = 'medium-source' then ${utm_medium_source}
        when {% parameter utm_component %} = 'source' then ${utm_source}
      end ;;
  }
#}
#}

  ##############
  #--MEASURES--#
  ##############
#{
  measure: count {
    type: count
  }

#impression{
  measure: impressions {
    hidden: yes
    description: "Sum of Impressions"
    type: sum
    sql: ${TABLE}."NUM_IMPRESSIONS" ;;
  }

  measure: impressions_mtd {
    hidden: yes
    description: "Sum of Impressions - Month to Date"
    type: sum
    sql: ${TABLE}."NUM_IMPRESSIONS" ;;
    filters: [mtd_flag: "yes"]
  }

  measure: d_impressions {
    label: "# Impression"
    type: number
    group_label: "Platform Metrics"
    description: "Dynamic sum of impressions. This measure is updated by Metric Aggregation Level parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${impressions_mtd}
      {% else %}
        ${impressions}
      {% endif %};;
  }
#}

#click{
  measure: clicks {
    hidden: yes
    description: "Sum of Clicks"
    type: sum
    sql: ${TABLE}."NUM_CLICKS" ;;
  }

  measure: clicks_mtd {
    hidden: yes
    description: "Sum of Clicks - Month to Date"
    type: sum
    sql: ${TABLE}."NUM_CLICKS" ;;
    filters: [mtd_flag: "yes"]
  }

  measure: d_clicks {
    label: "# Click"
    type: number
    group_label: "Platform Metrics"
    description: "Dynamic sum of clicks. This measure is updated by Metric Aggregation Level parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${clicks_mtd}
      {% else %}
        ${clicks}
      {% endif %};;
  }
#}

#amound_spend{
  measure: amound_spend_usd {
    hidden: yes
    description: "Sum of Amount Spent"
    type: sum
    sql: ${TABLE}."COST";;
    value_format_name: usd
    filters: [is_free_spend: "false"]
  }

  measure: amound_spend_usd_mtd {
    hidden: yes
    description: "Sum of Amount Spent - Month to Date"
    type: sum
    sql: ${TABLE}."COST" ;;
    filters: [mtd_flag: "yes", is_free_spend: "false"]
  }

  measure: d_amount_spend_usd {
    label: "$ Cost"
    type: number
    group_label: "Platform Metrics"
    description: "Dynamic sum of amount spent. This measure is updated by Metric Aggregation Level parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${amound_spend_usd_mtd}
      {% else %}
        ${amound_spend_usd}
      {% endif %};;
    value_format_name: usd_0
  }
#}

#amound_spend_acq{
  measure: amound_spend_usd_acq {
    hidden: yes
    description: "Sum of Amount Spend of Acq camps"
    type: sum
    sql: ${TABLE}."COST" ;;
    filters: [acq_camp_flag: "yes", is_free_spend: "false"]
  }

  measure: amound_spend_usd_acq_mtd {
    hidden: yes
    description: "Sum of Amount Spend of Acq camps - Month to Date"
    type: sum
    sql: ${TABLE}."COST" ;;
    filters: [acq_camp_flag: "yes", mtd_flag: "yes", is_free_spend: "false"]
  }

  measure: d_amount_spend_usd_acq {
    label: "$ Cost Acq"
    type: number
    group_label: "Platform Metrics"
    description: "Dynamic sum of amount spent of Acquisition campaigns. This measure is updated by Metric Aggregation Level parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${amound_spend_usd_acq_mtd}
      {% else %}
        ${amound_spend_usd_acq}
      {% endif %};;
    value_format_name: usd_0
  }
#}

#engagement{
  measure: num_platform_engagements {
    hidden: yes
    description: "Number of engagements with our ads on ad platform pages"
    type: sum
    sql: ${TABLE}."NUM_PLATFORM_ENGAGEMENTS" ;;
  }

  measure: num_platform_engagements_mtd {
    hidden: yes
    description: "Number of engagements with our ads on ad platform pages - Month to Date"
    type: sum
    sql: ${TABLE}."NUM_PLATFORM_ENGAGEMENTS" ;;
    filters: [mtd_flag: "yes"]
  }

  measure: d_platform_engagements {
    label: "# Engagement"
    type: number
    group_label: "Platform Metrics"
    description: "Dynamic sum of platform engagements. This measure is updated by Metric Aggregation Level parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_platform_engagements_mtd}
      {% else %}
        ${num_platform_engagements}
      {% endif %};;
  }
#}

#calculate{
  measure: num_platform_calculate_conversions {
    hidden: yes
    description: "Number of calculate conversions on our ads on ad platform pages"
    type: sum
    sql: ${TABLE}."NUM_PLATFORM_CALCULATE_CONVERSIONS" ;;
  }

  measure: num_platform_calculate_conversions_mtd {
    hidden: yes
    description: "Number of engagements with our ads on ad platform pages - Month to Date"
    type: sum
    sql: ${TABLE}."NUM_PLATFORM_CALCULATE_CONVERSIONS" ;;
    filters: [mtd_flag: "yes"]
  }

  measure: d_platform_calculate_conversions {
    label: "# Calculate Conversion"
    type: number
    group_label: "Platform Metrics"
    description: "Dynamic sum of platform calculate conversions. This measure is updated by Metric Aggregation Level parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_platform_calculate_conversions_mtd}
      {% else %}
        ${num_platform_calculate_conversions}
      {% endif %};;
    value_format_name: decimal_0
  }
#}

#platform_form_submission{
  measure: num_platform_form_submissions {
    hidden: yes
    description: "Number of times a user submitted a Deel owned form on an ad platform"
    type: sum
    sql: ${TABLE}."NUM_PLATFORM_FORM_SUBMISSIONS" ;;
  }

  measure: num_platform_form_submissions_mtd {
    hidden: yes
    description: "Number of times a user submitted a Deel owned form on an ad platform - Month to Date"
    type: sum
    sql: ${TABLE}."NUM_PLATFORM_FORM_SUBMISSIONS" ;;
    filters: [mtd_flag: "yes"]
  }

  measure: d_platform_form_submissions {
    label: "# Platform Form Submission"
    type: number
    group_label: "Platform Metrics"
    description: "Dynamic sum of platform form submissions. This measure is updated by Metric Aggregation Level parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_platform_form_submissions_mtd}
      {% else %}
        ${num_platform_form_submissions}
      {% endif %};;
  }
#}

#video_view{
  measure: num_platform_video_views {
    hidden: yes
    description: "Number of times a video is viewed"
    type: sum
    sql: ${TABLE}."NUM_PLATFORM_VIDEO_VIEWS" ;;
  }

  measure: num_platform_video_views_mtd {
    hidden: yes
    description: "Number of times a video is viewed - Month to Date"
    type: sum
    sql: ${TABLE}."NUM_PLATFORM_VIDEO_VIEWS" ;;
    filters: [mtd_flag: "yes"]
  }

  measure: d_platform_video_views {
    label: "# Video View"
    type: number
    group_label: "Platform Metrics"
    description: "Dynamic sum of platform video views. This measure is updated by Metric Aggregation Level parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_platform_video_views_mtd}
      {% else %}
        ${num_platform_video_views}
      {% endif %};;
  }
#}

#video_view_75{
  measure: num_platform_video_views_75 {
    hidden: yes
    description: "Number of times a video is 75% viewed"
    type: sum
    sql: ${TABLE}."NUM_PLATFORM_VIDEO_VIEWS_75" ;;
  }

  measure: num_platform_video_views_75_mtd {
    hidden: yes
    description: "Number of times a video is 75% viewed - Month to Date"
    type: sum
    sql: ${TABLE}."NUM_PLATFORM_VIDEO_VIEWS_75" ;;
    filters: [mtd_flag: "yes"]
  }

  measure: d_platform_video_views_75 {
    label: "# 75% Video View"
    type: number
    group_label: "Platform Metrics"
    description: "Dynamic sum of platform 75% video views. This measure is updated by Metric Aggregation Level parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_platform_video_views_75_mtd}
      {% else %}
        ${num_platform_video_views_75}
      {% endif %};;
  }
#}

#touchpoint{
  measure: touchpoints {
    hidden: yes
    description: "Sum of Touchpoints"
    type: sum
    sql: ${TABLE}."NUM_TOUCHPOINTS" ;;
    value_format_name: decimal_1
  }

  measure: touchpoints_mtd {
    hidden: yes
    description: "Sum of Touchpoints - Month to Date"
    type: sum
    sql: ${TABLE}."NUM_TOUCHPOINTS" ;;
    filters: [mtd_flag: "yes"]
    value_format_name: decimal_1
  }

  measure: d_touchpoints {
    label: "# Touchpoint"
    type: number
    group_label: "Conversions"
    description: "Dynamic sum of touchpoints. This measure is updated by Metric Aggregation Level parameter.
    This metric can be used to define webinar or event registrants."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${touchpoints_mtd}
      {% else %}
        ${touchpoints}
      {% endif %};;
    value_format_name: decimal_1
  }
#}

#download{
  measure: downloads {
    hidden: yes
    description: "Sum of Downloads"
    type: sum
    sql: ${TABLE}."NUM_DOWNLOADS" ;;
    value_format_name: decimal_1
  }

  measure: downloads_mtd {
    hidden: yes
    description: "Sum of Downloads - Month to Date"
    type: sum
    sql: ${TABLE}."NUM_DOWNLOADS" ;;
    filters: [mtd_flag: "yes"]
    value_format_name: decimal_1
  }

  measure: d_downloads {
    label: "# Download"
    type: number
    group_label: "Conversions"
    description: "Dynamic count of download. This measure is updated by Metric Aggregation Level parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${downloads_mtd}
      {% else %}
        ${downloads}
      {% endif %};;
    value_format_name: decimal_1
  }
#}

#prospect{
  measure: num_prospects {
    hidden: yes
    description: "Count of Prospect created"
    type: sum
    sql: ${TABLE}."NUM_PROSPECTS" ;;
    value_format_name: decimal_1
  }

  measure: num_prospects_mtd {
    hidden: yes
    description: "Count of Prospect created - Month to Date"
    type: sum
    sql: ${TABLE}."NUM_PROSPECTS" ;;
    filters: [mtd_flag: "yes"]
    value_format_name: decimal_1
  }

  measure: d_num_prospects {
    label: "# Prospect"
    type: number
    group_label: "Conversions"
    description: "Dynamic count of prospect created. This measure is updated by Metric Aggregation Level parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_prospects_mtd}
      {% else %}
        ${num_prospects}
      {% endif %};;
    value_format_name: decimal_1
  }
#}

#mql{
  measure: num_marketing_qualified {
    hidden: yes
    description: "Count of Marketing Qualified Leads"
    type: sum
    sql: ${TABLE}."NUM_MARKETING_QUALIFIED" ;;
    value_format_name: decimal_1
  }

  measure: num_marketing_qualified_mtd {
    hidden: yes
    description: "Count of Marketing Qualified Leads - Month to Date"
    type: sum
    sql: ${TABLE}."NUM_MARKETING_QUALIFIED" ;;
    filters: [mtd_flag: "yes"]
    value_format_name: decimal_1
  }

  measure: d_num_marketing_qualified {
    label: "# MQL"
    type: number
    group_label: "Conversions"
    description: "Dynamic count of marketing qualified leads. This measure is updated by Metric Aggregation Level parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_marketing_qualified_mtd}
      {% else %}
        ${num_marketing_qualified}
      {% endif %};;
    value_format_name: decimal_1
  }
#}

#srl{
  measure: num_sales_ready {
    hidden: yes
    description: "Count of Sales Ready Leads"
    type: sum
    sql: ${TABLE}."NUM_SALES_READY" ;;
    value_format_name: decimal_1
  }

  measure: num_sales_ready_mtd {
    hidden: yes
    description: "Count of Sales Ready Leads - Month to Date"
    type: sum
    sql: ${TABLE}."NUM_SALES_READY" ;;
    filters: [mtd_flag: "yes"]
    value_format_name: decimal_1
  }

  measure: d_num_sales_ready {
    label: "# SRL"
    type: number
    group_label: "Conversions"
    description: "Dynamic count of Sales Ready leads. This measure is updated by Metric Aggregation Level parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_sales_ready_mtd}
      {% else %}
        ${num_sales_ready}
      {% endif %};;
    value_format_name: decimal_1
  }
#}

#demo{
  measure: num_demo_occurred {
    hidden: yes
    description: "Count of Demos Occurred"
    type: sum
    sql: ${TABLE}."NUM_DEMO_OCCURRED" ;;
    value_format_name: decimal_1
  }

  measure: num_demo_occurred_mtd {
    hidden: yes
    description: "Count of Demos Occurred - Month to Date"
    type: sum
    sql: ${TABLE}."NUM_DEMO_OCCURRED" ;;
    filters: [mtd_flag: "yes"]
    value_format_name: decimal_1
  }

  measure: d_num_demo_occurred {
    label: "# Demo"
    type: number
    group_label: "Conversions"
    description: "Dynamic count of demos Occurred. This measure is updated by Metric Aggregation Level parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_demo_occurred_mtd}
      {% else %}
        ${num_demo_occurred}
      {% endif %};;
    value_format_name: decimal_1
  }
#}

#swl{
  measure: num_sales_working {
    hidden: yes
    description: "Count of Sales Working Leads"
    type: sum
    sql: ${TABLE}."NUM_SALES_WORKING" ;;
    value_format_name: decimal_1
  }

  measure: num_sales_working_mtd {
    hidden: yes
    description: "Count of Sales Working Leads - Month to Date"
    type: sum
    sql: ${TABLE}."NUM_SALES_WORKING" ;;
    filters: [mtd_flag: "yes"]
    value_format_name: decimal_1
  }

  measure: d_num_sales_working {
    label: "# SWL"
    type: number
    group_label: "Conversions"
    description: "Dynamic count of sales working leads. This measure is updated by Metric Aggregation Level parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_sales_working_mtd}
      {% else %}
        ${num_sales_working}
      {% endif %};;
    value_format_name: decimal_1
  }
#}

#sqo{
  measure: num_sales_qualified {
    hidden: yes
    description: "Count of Sales Qualified Opportunities"
    type: sum
    sql: ${TABLE}."NUM_SALES_QUALIFIED" ;;
    value_format_name: decimal_1
  }

  measure: num_sales_qualified_mtd {
    hidden: yes
    description: "Count of Sales Qualified Opportunities - Month to Date"
    type: sum
    sql: ${TABLE}."NUM_SALES_QUALIFIED" ;;
    filters: [mtd_flag: "yes"]
    value_format_name: decimal_1
  }

  measure: d_num_sales_qualified {
    label: "# SQO"
    type: number
    group_label: "Conversions"
    description: "Dynamic count of sales qualified opportunities. This measure is updated by Metric Aggregation Level parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_sales_qualified_mtd}
      {% else %}
        ${num_sales_qualified}
      {% endif %};;
    value_format_name: decimal_1
  }
#}

#closed_won{
  measure: num_closed_won {
    hidden: yes
    description: "Count of Closed Won Opportunities"
    type: sum
    sql: ${TABLE}."NUM_CLOSED_WON" ;;
    value_format_name: decimal_1
  }

  measure: num_closed_won_mtd {
    hidden: yes
    description: "Count of Closed Won Opportunities - Month to Date"
    type: sum
    sql: ${TABLE}."NUM_CLOSED_WON" ;;
    filters: [mtd_flag: "yes"]
    value_format_name: decimal_1
  }

  measure: d_num_closed_won {
    label: "# Closed Won"
    type: number
    group_label: "Conversions"
    description: "Dynamic count of closed won opportunities. This measure is updated by Metric Aggregation Level parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_closed_won_mtd}
      {% else %}
        ${num_closed_won}
      {% endif %};;
    value_format_name: decimal_1
  }

  measure: num_closed_won_d90 {
    hidden: yes
    description: "Count of Closed Won Opportunities, within 90-Days of SQO Date"
    type: sum
    sql: ${TABLE}."NUM_CLOSED_WON_D90" ;;
    value_format_name: decimal_1
  }

  measure: num_closed_won_d90_mtd {
    hidden: yes
    description: "Count of Closed Won Opportunities, within 90-Days of SQO Date - Month to Date"
    type: sum
    sql: ${TABLE}."NUM_CLOSED_WON_D90" ;;
    filters: [mtd_flag: "yes"]
    value_format_name: decimal_1
  }

  measure: d_num_closed_won_d90 {
    label: "# Closed Won (D90)"
    hidden: yes
    type: number
    group_label: "Conversions [Cohorted]"
    description: "Dynamic count of closed won opportunities (D90). This measure is updated by Metric Aggregation Level parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_closed_won_d90_mtd}
      {% else %}
        ${num_closed_won_d90}
      {% endif %};;
    value_format_name: decimal_1
  }
#}

#pipeline_arr_generated{
  measure: pipeline_arr_generated {
    hidden: yes
    description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - All opportunities except Pre-qual"
    type: sum
    sql:${TABLE}."PIPELINE_ARR_GENERATED" ;;
  }

  measure: pipeline_arr_generated_mtd {
    hidden: yes
    description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - All opportunities except Pre-qual"
    type: sum
    sql:${TABLE}."PIPELINE_ARR_GENERATED" ;;
    filters: [mtd_flag: "yes"]
  }

  measure: d_pipeline_arr_generated {
    label: "$ Pipeline ARR Generated"
    description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - All opportunities except Pre-qual. This measure is updated by Metric Aggregation Level parameter."
    group_label: "Revenues"
    type: number
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${pipeline_arr_generated_mtd}
      {% else %}
        ${pipeline_arr_generated}
      {% endif %};;
    value_format_name: usd_0
  }
#}

#pipeline_arr_open{
  measure: pipeline_arr_open {
    hidden: yes
    description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - Open opportunities(not Closed or Pre-qual)"
    type: sum
    sql:${TABLE}."PIPELINE_ARR_OPEN" ;;
  }

  measure: pipeline_arr_open_mtd {
    hidden: yes
    description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - Open opportunities(not Closed or Pre-qual)"
    type: sum
    sql:${TABLE}."PIPELINE_ARR_OPEN" ;;
    filters: [mtd_flag: "yes"]
  }

  measure: d_pipeline_arr_open {
    label: "$ Pipeline ARR Open"
    description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - Open opportunities(not Closed or Pre-qual). This measure is updated by Metric Aggregation Level parameter."
    group_label: "Revenues"
    type: number
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${pipeline_arr_open_mtd}
      {% else %}
        ${pipeline_arr_open}
      {% endif %};;
    value_format_name: usd_0
  }
#}

#closed_won_arr_forecast{
  measure: closed_won_arr_forecast {
    hidden: yes
    description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - Only Closed Won opportunities"
    type: sum
    sql:${TABLE}."CLOSED_WON_ARR_FORECAST" ;;
  }

  measure: closed_won_arr_forecast_mtd {
    hidden: yes
    description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - Only Closed Won opportunities"
    type: sum
    sql:${TABLE}."CLOSED_WON_ARR_FORECAST" ;;
    filters: [mtd_flag: "yes"]
  }

  measure: d_closed_won_arr_forecast {
    label: "$ Forecasted Closed Won ARR"
    description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - Only Closed Won opportunities This measure is updated by Metric Aggregation Level parameter."
    group_label: "Revenues"
    type: number
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${closed_won_arr_forecast_mtd}
      {% else %}
        ${closed_won_arr_forecast}
      {% endif %};;
    value_format_name: usd_0
  }
#}

#estimated_sqo_arr_forecast{
  measure: estimated_sqo_arr_forecast {
    hidden: yes
    description: "An estimate for Closed Won ARR Forecast, based on historic values for conversion from SQO to Closed Won"
    type: sum
    sql:${TABLE}."ESTIMATED_SQO_ARR_FORECAST" ;;
  }

  measure: estimated_sqo_arr_forecast_mtd {
    hidden: yes
    description: "An estimate for Closed Won ARR Forecast, based on historic values for conversion from SQO to Closed Won"
    type: sum
    sql:${TABLE}."ESTIMATED_SQO_ARR_FORECAST" ;;
    filters: [mtd_flag: "yes"]
  }

  measure: d_estimated_sqo_arr_forecast {
    label: "$ Estimated ARR Forecast"
    description: "An estimate for Closed Won ARR Forecast, based on historic values for conversion from SQO to Closed Won. This measure is updated by Metric Aggregation Level parameter."
    group_label: "Revenues"
    type: number
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${estimated_sqo_arr_forecast_mtd}
      {% else %}
        ${estimated_sqo_arr_forecast}
      {% endif %};;
    value_format_name: usd_0
  }
#}


## Efficiency Metrics
  measure: roi {
    type:  number
    group_label: "Efficiency"
    label: "ROI [%]"
    description: "Estimated ARR [$] / Total Marketing Cost [$]"
    sql:  ${d_estimated_sqo_arr_forecast} / nullif(${d_amount_spend_usd},0);;
    value_format_name: percent_0
  }

  measure: roi_acq {
    type:  number
    group_label: "Efficiency"
    label: "ROI [%]: Acq"
    description: "Estimated ARR [$] / Total Marketing Cost [$] (Acqusition Campaigns)"
    sql:  ${d_estimated_sqo_arr_forecast} / nullif(${d_amount_spend_usd_acq},0);;
    value_format_name: percent_0
  }

## est_arr_per_metrics
  measure: est_arr_per_sqo {
    group_label: "Revenue per Metrics"
    label: "Est. ARR per SQO [$]"
    type:  number
    sql: ${d_estimated_sqo_arr_forecast} / NULLIF(${d_num_sales_qualified},0) ;;
    value_format_name: usd_0
  }


#cost_per_metrics

  measure: CPC {
    type:  number
    group_label: "Cost per Metric"
    sql: ${d_amount_spend_usd}/NULLIF(${d_clicks},0) ;;
    value_format_name: usd
  }

  measure: CPM {
    type:  number
    group_label: "Cost per Metric"
    sql: ${d_amount_spend_usd}/NULLIF((${d_impressions}/1000),0) ;;
    value_format_name: usd
  }

  measure: cost_per_engagement {
    type:  number
    group_label: "Cost per Metric"
    sql: ${d_amount_spend_usd}/NULLIF(${d_platform_engagements},0) ;;
    value_format_name: usd
  }

  measure: cost_per_platform_form_submission {
    type:  number
    group_label: "Cost per Metric"
    sql: ${d_amount_spend_usd}/NULLIF(${d_platform_form_submissions},0) ;;
    value_format_name: usd
  }

  measure: cost_per_video_view {
    type:  number
    group_label: "Cost per Metric"
    sql: ${d_amount_spend_usd}/NULLIF(${d_platform_video_views},0) ;;
    value_format_name: usd
  }

  measure: cost_per_video_view_75 {
    label: "Cost per 75% Video View"
    type:  number
    group_label: "Cost per Metric"
    sql: ${d_amount_spend_usd}/NULLIF(${d_platform_video_views_75},0) ;;
    value_format_name: usd
  }

  measure: cost_per_download {
    type:  number
    group_label: "Cost per Metric"
    sql: ${d_amount_spend_usd}/NULLIF(${d_downloads},0) ;;
    value_format: "$#,##0.0"
  }

  measure: cost_per_prospect {
    type:  number
    group_label: "Cost per Metric"
    sql: ${d_amount_spend_usd}/NULLIF(${d_num_prospects},0) ;;
    value_format: "$#,##0.0"
  }

  measure: cost_per_mql {
    label: "Cost per MQL"
    type:  number
    group_label: "Cost per Metric"
    sql: ${d_amount_spend_usd}/NULLIF(${d_num_marketing_qualified},0) ;;
    value_format: "$#,##0.0"
  }

  measure: cost_per_srl {
    label: "Cost per SRL"
    type:  number
    group_label: "Cost per Metric"
    sql: ${d_amount_spend_usd}/NULLIF(${d_num_sales_ready},0) ;;
    value_format: "$#,##0.0"
  }

  measure: cost_per_demo {
    type:  number
    group_label: "Cost per Metric"
    sql: ${d_amount_spend_usd}/NULLIF(${d_num_demo_occurred},0) ;;
    value_format: "$#,##0.0"
  }

  measure: cost_per_swl {
    label: "Cost per SWL"
    type:  number
    group_label: "Cost per Metric"
    sql: ${d_amount_spend_usd}/NULLIF(${d_num_sales_working},0) ;;
    value_format: "$#,##0.0"
  }

  measure: cost_per_sqo {
    label: "Cost per SQO"
    type:  number
    group_label: "Cost per Metric"
    sql: ${d_amount_spend_usd}/NULLIF(${d_num_sales_qualified},0) ;;
    value_format_name: usd_0
  }

  measure: acq_cost_per_sqo {
    label: "Cost per SQO: Acq "
    type:  number
    group_label: "Cost per Metric"
    sql: ${d_amount_spend_usd_acq}/NULLIF(${d_num_sales_qualified},0) ;;
    value_format_name: usd_0
  }

  measure: cost_per_closed_won {
    type:  number
    group_label: "Cost per Metric"
    sql: ${d_amount_spend_usd}/NULLIF(${d_num_closed_won},0) ;;
    value_format: "$#,##0.0"
  }
#}


#ratios{
  measure: CTR {
    type:  number
    group_label: "Ratios"
    value_format_name: percent_2
    sql: ${d_clicks}/NULLIF(${d_impressions},0) ;;
  }

  measure: engagement_rate {
    type:  number
    group_label: "Ratios"
    value_format_name: percent_2
    sql: ${d_platform_engagements}/NULLIF(${d_impressions},0) ;;
  }

  measure: video_view_rate {
    type:  number
    group_label: "Ratios"
    value_format_name: percent_2
    sql: ${d_platform_video_views}/NULLIF(${d_impressions},0) ;;
  }
  measure: 75_video_view_rate {
    label: "75% Video View Rate"
    type:  number
    group_label: "Ratios"
    value_format_name: percent_2
    sql: ${d_platform_video_views_75}/NULLIF(${d_impressions},0) ;;
  }

  measure: click_to_prospect {
    label: "% Click to Prospect"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_prospects} / nullif(${d_clicks}, 0) ;;
    value_format_name: percent_2
  }

  measure: click_to_mql {
    label: "% Click to MQL"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_marketing_qualified} / nullif(${d_clicks}, 0) ;;
    value_format_name: percent_2
  }

  measure: click_to_demo_occurred {
    label: "% Click to Demo"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_demo_occurred} / nullif(${d_clicks}, 0) ;;
    value_format_name: percent_2
  }

  measure: click_to_swl {
    label: "% Click to SWL"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_sales_working} / nullif(${d_clicks}, 0) ;;
    value_format_name: percent_2
  }

  measure: click_to_sqo {
    label: "% Click to SQO"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_sales_qualified} / nullif(${d_clicks}, 0) ;;
    value_format_name: percent_2
  }

  measure: click_to_closed_won {
    label: "% Click to Closed Won"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_closed_won} / nullif(${d_clicks}, 0) ;;
    value_format_name: percent_2
  }

  measure: prospect_created_to_mql {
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

  measure: mql_to_demo_occurred {
    label: "% MQL to Demo"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_demo_occurred} / nullif(${d_num_marketing_qualified}, 0) ;;
    value_format_name: percent_2
  }

  measure: srl_to_demo_occurred {
    label: "% SRL to Demo"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_demo_occurred} / nullif(${d_num_sales_ready}, 0) ;;
    value_format_name: percent_2
  }

  measure: sqo_to_closed_won {
    label: "% SQO to Closed Won"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_closed_won} / nullif(${d_num_sales_qualified}, 0) ;;
    value_format_name: percent_2
  }

  measure: sqo_to_closed_won_d90 {
    label: "% SQO to Closed Won (D90)"
    group_label: "Ratios"
    hidden: yes
    type: number
    sql: 1.0 * ${d_num_closed_won_d90} / nullif(${d_num_sales_qualified}, 0) ;;
    value_format_name: percent_2
  }

  measure: mql_to_sqo {
    label: "% MQL to SQO"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_sales_qualified} / nullif(${d_num_marketing_qualified}, 0) ;;
    value_format_name: percent_2
  }

  measure: srl_to_sqo {
    label: "% SRL to SQO"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_sales_qualified} / nullif(${d_num_sales_ready}, 0) ;;
    value_format_name: percent_2
  }

  measure: demo_occurred_to_sqo {
    label: "% Demo to SQO"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_sales_qualified} / nullif(${d_num_demo_occurred}, 0) ;;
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

  measure: demo_occurred_to_closed_won {
    label: "% Demo to Closed Won"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_closed_won} / nullif(${d_num_demo_occurred}, 0) ;;
    value_format_name: percent_2
  }

  measure: touchpoint_to_swl {
    label: "% Touchpoint to SWL"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_sales_working} / nullif(${d_touchpoints}, 0) ;;
    value_format_name: percent_2
  }

  measure: touchpoint_to_sqo {
    label: "% Touchpoint to SQO"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_sales_qualified} / nullif(${d_touchpoints}, 0) ;;
    value_format_name: percent_2
  }

  measure: download_to_swl {
    label: "% Download to SWL"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_sales_working} / nullif(${d_downloads}, 0) ;;
    value_format_name: percent_2
  }

  measure: download_to_sqo {
    label: "% Download to SQO"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_sales_qualified} / nullif(${d_downloads}, 0) ;;
    value_format_name: percent_2
  }
#}
}
