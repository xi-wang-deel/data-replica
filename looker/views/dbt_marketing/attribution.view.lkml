view: attribution {
  sql_table_name: "DBT_MARKETING"."ATTRIBUTION"
    ;;

  dimension: utm_medium {
    group_label: "UTM Parameters"
    type: string
    sql: ${TABLE}."UTM_MEDIUM" ;;
  }

  dimension: utm_medium_group {
    group_label: "UTM Parameters"
    type: string
    sql:case when ${TABLE}."UTM_MEDIUM" = 'article' then 'article'
        when ${TABLE}."UTM_MEDIUM" = 'free-company-profile' then 'free-company-profile'
        when ${TABLE}."UTM_MEDIUM" = 'contributed-content' then 'contributed-content'
        when ${TABLE}."UTM_MEDIUM" = 'display' then 'display'
        when ${TABLE}."UTM_MEDIUM" = 'email-sequence' then 'email sequence'
        when ${TABLE}."UTM_MEDIUM" = 'email' then 'email'
        when ${TABLE}."UTM_MEDIUM" = 'intent-data' then 'intent-data'
        when ${TABLE}."UTM_MEDIUM" = 'native-ads' then 'native-ads'
        when ${TABLE}."UTM_MEDIUM" = 'organic-social' then 'organic-social'
        when ${TABLE}."UTM_MEDIUM" = 'paid-company-listing' then 'paid-company-listing'
        when ${TABLE}."UTM_MEDIUM" = 'paid-content-syndication' then 'paid-content-syndication'
        when ${TABLE}."UTM_MEDIUM" = 'paid-listicle' then 'paid-listicle'
        when ${TABLE}."UTM_MEDIUM" = 'paid-search' then 'paid-search'
        when ${TABLE}."UTM_MEDIUM" = 'paid-social' then 'paid-social'
        when ${TABLE}."UTM_MEDIUM" = 'paid-video' then 'paid-video'
        when ${TABLE}."UTM_MEDIUM" = 'pdf' then 'pdf'
        when ${TABLE}."UTM_MEDIUM" = 'podcast' then 'podcast'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' then 'sponsored-newsletter'
        when ${TABLE}."UTM_MEDIUM" = 'webinar' then 'webinar'
        when ${TABLE}."UTM_MEDIUM" = 'tradeshow' then 'tradeshow'
        when ${TABLE}."UTM_MEDIUM" = 'tradeshow-sponsorship' then 'tradeshow-sponsorship'
        when ${TABLE}."UTM_MEDIUM" = 'tradeshow-attendance-only' then 'tradeshow-attendance-only'
        when ${TABLE}."UTM_MEDIUM" = 'event' then 'event'
        when ${TABLE}."UTM_MEDIUM" = 'hosted-deel-event' then 'hosted-deel-event'
        when ${TABLE}."UTM_MEDIUM" = 'partner' then 'partner'
        when ${TABLE}."UTM_MEDIUM" = 'in-app' then 'in-app'
        when ${TABLE}."UTM_MEDIUM" = 'self-signup' then 'self-signup'
        when ${TABLE}."UTM_MEDIUM" is null then 'not-stamped'
        else 'wrongly-stamped' end;;
  }

  dimension: utm_medium_paid_nonpaid_group {
    group_label: "UTM Parameters"
    description: "Paid mediums are article, display, native-ads, paid-company-listing, paid-content-syndication, paid-listicle, paid-search, paid-social and paid-video, sponsored-newsletter."
    type: string
    sql:case --new mediums
        when ${TABLE}."UTM_MEDIUM" in ('contributed-content', 'email-sequence', 'email', 'intent-data', 'podcast', 'webinar', 'tradeshow', 'tradeshow-sponsorship', 'tradeshow-attendance-only', 'event', 'hosted-deel-event', 'partner', 'in-app', 'self-signup') then 'nonpaid'
        when ${TABLE}."UTM_MEDIUM" in ('free-company-profile', 'organic-social', 'pdf') then 'organic'
        when ${TABLE}."UTM_MEDIUM" in ('article', 'display', 'native-ads', 'paid-company-listing', 'paid-content-syndication', 'paid-listicle', 'paid-search', 'paid-social', 'paid-video', 'sponsored-newsletter') then 'paid'
        --old mediums. They will be supported until 1st of August.
        when ${TABLE}."UTM_MEDIUM" in ('nonpaid', 'referral', 'email sequence', 'email-blast', 'copy_mail', 'survey') then 'nonpaid'
        when ${TABLE}."UTM_MEDIUM" in ('direct', 'organic', 'social', 'content', 'banner') then 'organic'
        when ${TABLE}."UTM_MEDIUM" in ('cpc', 'cpm', 'email-newsletter', 'ppc', 'company_profile') then 'paid'
        when ${TABLE}."UTM_MEDIUM" is null then 'not-stamped'
        else 'other' end;;
  }

  dimension: utm_medium_source_group {
    group_label: "UTM Parameters"
    type: string
    sql:case when ${TABLE}."UTM_MEDIUM" = 'article' and ${TABLE}."UTM_SOURCE" = 'quora' then 'article / quora'
        when ${TABLE}."UTM_MEDIUM" = 'free-company-profile' and ${TABLE}."UTM_SOURCE" = 'capterra' then 'free-company-profile / capterra'
        when ${TABLE}."UTM_MEDIUM" = 'free-company-profile' and ${TABLE}."UTM_SOURCE" = 'g2' then 'free-company-profile / g2'
        when ${TABLE}."UTM_MEDIUM" = 'free-company-profile' and ${TABLE}."UTM_SOURCE" = 'trustpilot' then 'free-company-profile / trustpilot'
        when ${TABLE}."UTM_MEDIUM" = 'free-company-profile' and ${TABLE}."UTM_SOURCE" = 'globalpayrollassociation' then 'free-company-profile / globalpayrollassociation'
        when ${TABLE}."UTM_MEDIUM" = 'free-company-profile' and ${TABLE}."UTM_SOURCE" = 'producthunt' then 'free-company-profile / producthunt'
        when ${TABLE}."UTM_MEDIUM" = 'contributed-content' and ${TABLE}."UTM_SOURCE" = 'hubspot.com' then 'contributed-content / hubspot.com'
        when ${TABLE}."UTM_MEDIUM" = 'display' and ${TABLE}."UTM_SOURCE" = 'google' then 'display / google'
        when ${TABLE}."UTM_MEDIUM" = 'display' and ${TABLE}."UTM_SOURCE" = 'thetradedesk' then 'display / thetradedesk'
        when ${TABLE}."UTM_MEDIUM" = 'display' and ${TABLE}."UTM_SOURCE" = 'yahoo-jp' then 'display / yahoo-jp'
        when ${TABLE}."UTM_MEDIUM" = 'email-sequence' and ${TABLE}."UTM_SOURCE" = 'outreach' then 'email-sequence / outreach'
        when ${TABLE}."UTM_MEDIUM" = 'email' and ${TABLE}."UTM_SOURCE" = 'hs_automation' then 'email / hs_automation'
        when ${TABLE}."UTM_MEDIUM" = 'email' and ${TABLE}."UTM_SOURCE" = 'hs_email' then 'email / hs_email'
        when ${TABLE}."UTM_MEDIUM" = 'email' and ${TABLE}."UTM_SOURCE" = 'sendgrid' then 'email / sendgrid'
        when ${TABLE}."UTM_MEDIUM" = 'intent-data' and ${TABLE}."UTM_SOURCE" = 'g2' then 'intent-data / g2'
        when ${TABLE}."UTM_MEDIUM" = 'intent-data' and ${TABLE}."UTM_SOURCE" = 'clearbit' then 'intent-data / clearbit'
        when ${TABLE}."UTM_MEDIUM" = 'native-ads' and ${TABLE}."UTM_SOURCE" = 'outbrain' then 'native-ads / outbrain'
        when ${TABLE}."UTM_MEDIUM" = 'native-ads' and ${TABLE}."UTM_SOURCE" = 'taboola' then 'native-ads / taboola'
        when ${TABLE}."UTM_MEDIUM" = 'native-ads' and ${TABLE}."UTM_SOURCE" = 'yahoo-ads' then 'native-ads / yahoo-ads'
        when ${TABLE}."UTM_MEDIUM" = 'organic-social' and ${TABLE}."UTM_SOURCE" = 'facebook' then 'organic-social / facebook'
        when ${TABLE}."UTM_MEDIUM" = 'organic-social' and ${TABLE}."UTM_SOURCE" = 'instagram' then 'organic-social / instagram'
        when ${TABLE}."UTM_MEDIUM" = 'organic-social' and ${TABLE}."UTM_SOURCE" = 'linkedin' then 'organic-social / linkedin'
        when ${TABLE}."UTM_MEDIUM" = 'organic-social' and ${TABLE}."UTM_SOURCE" = 'reddit' then 'organic-social / reddit'
        when ${TABLE}."UTM_MEDIUM" = 'organic-social' and ${TABLE}."UTM_SOURCE" = 'tiktok' then 'organic-social / tiktok'
        when ${TABLE}."UTM_MEDIUM" = 'organic-social' and ${TABLE}."UTM_SOURCE" = 'twitter' then 'organic-social / twitter'
        when ${TABLE}."UTM_MEDIUM" = 'organic-social' and ${TABLE}."UTM_SOURCE" = 'youtube' then 'organic-social / youtube'
        when ${TABLE}."UTM_MEDIUM" = 'organic-social' and ${TABLE}."UTM_SOURCE" = 'quora' then 'organic-social / quora'
        when ${TABLE}."UTM_MEDIUM" = 'organic-social' and ${TABLE}."UTM_SOURCE" = 'threads' then 'organic-social / threads'
        when ${TABLE}."UTM_MEDIUM" = 'paid-company-listing' and ${TABLE}."UTM_SOURCE" = 'capterra' then 'paid-company-listing / capterra'
        when ${TABLE}."UTM_MEDIUM" = 'paid-company-listing' and ${TABLE}."UTM_SOURCE" = 'g2' then 'paid-company-listing / g2'
        when ${TABLE}."UTM_MEDIUM" = 'paid-company-listing' and ${TABLE}."UTM_SOURCE" = 'sourceforge' then 'paid-company-listing / sourceforge'
        when ${TABLE}."UTM_MEDIUM" = 'paid-company-listing' and ${TABLE}."UTM_SOURCE" = 'trustpilot' then 'paid-company-listing / trustpilot'
        when ${TABLE}."UTM_MEDIUM" = 'paid-content-syndication' and ${TABLE}."UTM_SOURCE" = 'madison-logic' then 'paid-content-syndication / madison-logic'
        when ${TABLE}."UTM_MEDIUM" = 'paid-listicle' and ${TABLE}."UTM_SOURCE" = 'matchr' then 'paid-listicle / matchr'
        when ${TABLE}."UTM_MEDIUM" = 'paid-listicle' and ${TABLE}."UTM_SOURCE" = 'mvf-global' then 'paid-listicle / mvf-global'
        when ${TABLE}."UTM_MEDIUM" = 'paid-listicle' and ${TABLE}."UTM_SOURCE" = 'natural_intelligence' then 'paid-listicle / natural_intelligence'
        when ${TABLE}."UTM_MEDIUM" = 'paid-listicle' and ${TABLE}."UTM_SOURCE" = 'peoplemanagingpeople' then 'paid-listicle / peoplemanagingpeople'
        when ${TABLE}."UTM_MEDIUM" = 'paid-listicle' and ${TABLE}."UTM_SOURCE" = 'selectsoftwarereviews' then 'paid-listicle / selectsoftwarereviews'
        when ${TABLE}."UTM_MEDIUM" = 'paid-listicle' and ${TABLE}."UTM_SOURCE" = 'shortlister' then 'paid-listicle / shortlister'
        when ${TABLE}."UTM_MEDIUM" = 'paid-listicle' and ${TABLE}."UTM_SOURCE" = 'hrlineup' then 'paid-listicle / hrlineup'
        when ${TABLE}."UTM_MEDIUM" = 'paid-listicle' and ${TABLE}."UTM_SOURCE" = 'recruiterslineup' then 'paid-listicle / recruiterslineup'
        when ${TABLE}."UTM_MEDIUM" = 'paid-search' and ${TABLE}."UTM_SOURCE" = 'bing' then 'paid-search / bing'
        when ${TABLE}."UTM_MEDIUM" = 'paid-search' and ${TABLE}."UTM_SOURCE" = 'google' then 'paid-search / google'
        when ${TABLE}."UTM_MEDIUM" = 'paid-social' and ${TABLE}."UTM_SOURCE" = 'blind-ads' then 'paid-social / blind-ads'
        when ${TABLE}."UTM_MEDIUM" = 'paid-social' and ${TABLE}."UTM_SOURCE" = 'facebook' then 'paid-social / facebook'
        when ${TABLE}."UTM_MEDIUM" = 'paid-social' and ${TABLE}."UTM_SOURCE" = 'linkedin' then 'paid-social / linkedin'
        when ${TABLE}."UTM_MEDIUM" = 'paid-social' and ${TABLE}."UTM_SOURCE" = 'quora' then 'paid-social / quora'
        when ${TABLE}."UTM_MEDIUM" = 'paid-social' and ${TABLE}."UTM_SOURCE" = 'reddit' then 'paid-social / reddit'
        when ${TABLE}."UTM_MEDIUM" = 'paid-social' and ${TABLE}."UTM_SOURCE" = 'tiktok' then 'paid-social / tiktok'
        when ${TABLE}."UTM_MEDIUM" = 'paid-social' and ${TABLE}."UTM_SOURCE" = 'twitter' then 'paid-social / twitter'
        when ${TABLE}."UTM_MEDIUM" = 'paid-video' and ${TABLE}."UTM_SOURCE" = 'youtube' then 'paid-video / youtube'
        when ${TABLE}."UTM_MEDIUM" = 'pdf' and ${TABLE}."UTM_SOURCE" = 'gated_assets' then 'pdf / gated_assets'
        when ${TABLE}."UTM_MEDIUM" = 'pdf' and ${TABLE}."UTM_SOURCE" = 'external_invoice' then 'pdf / external_invoice'
        when ${TABLE}."UTM_MEDIUM" = 'podcast' and ${TABLE}."UTM_SOURCE" = '20vc' then 'podcast / 20vc'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'cfotrends' then 'sponsored-newsletter / cfotrends'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'cooupdate' then 'sponsored-newsletter / cooupdate'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'digitalworkplacetrends' then 'sponsored-newsletter / digitalworkplacetrends'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'hitechedge' then 'sponsored-newsletter / hitechedge'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'hr-morning' then 'sponsored-newsletter / hr-morning'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'hrpronews' then 'sponsored-newsletter / hrpronews'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'inside.com' then 'sponsored-newsletter / inside.com'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'insideoffice' then 'sponsored-newsletter / insideoffice'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'owler' then 'sponsored-newsletter / owler'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'paved' then 'sponsored-newsletter / paved'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'personnel-today' then 'sponsored-newsletter / personnel-today'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'slidebean' then 'sponsored-newsletter / slidebean'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'smartbriefcfos' then 'sponsored-newsletter / smartbriefcfos'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'trendsvc' then 'sponsored-newsletter / trendsvc'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'hrbrew' then 'sponsored-newsletter / hrbrew'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'ceotrends' then 'sponsored-newsletter / ceotrends'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'enterprisewebpro' then 'sponsored-newsletter / enterprisewebpro'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'ere' then 'sponsored-newsletter / ere'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'eemagazine' then 'sponsored-newsletter / eemagazine'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'dch' then 'sponsored-newsletter / dch'
        when ${TABLE}."UTM_MEDIUM" = 'webinar' and ${TABLE}."UTM_SOURCE" = 'webinar' then 'webinar / webinar'
        when ${TABLE}."UTM_MEDIUM" = 'tradeshow' and ${TABLE}."UTM_SOURCE" = 'tradeshow' then 'tradeshow / tradeshow'
        when ${TABLE}."UTM_MEDIUM" = 'tradeshow-sponsorship' and ${TABLE}."UTM_SOURCE" = 'tradeshow-sponsorship' then 'tradeshow-sponsorship / tradeshow-sponsorship'
        when ${TABLE}."UTM_MEDIUM" = 'tradeshow-attendance-only' and ${TABLE}."UTM_SOURCE" = 'tradeshow-attendance-only' then 'tradeshow-attendance-only / tradeshow-attendance-only'
        when ${TABLE}."UTM_MEDIUM" = 'event' and ${TABLE}."UTM_SOURCE" = 'event' then 'event / event'
        when ${TABLE}."UTM_MEDIUM" = 'hosted-deel-event' and ${TABLE}."UTM_SOURCE" = 'hosted-deel-event' then 'hosted-deel-event / hosted-deel-event'
        when ${TABLE}."UTM_MEDIUM" = 'partner' and ${TABLE}."UTM_SOURCE" = 'partner' then 'partner / partner'
        when ${TABLE}."UTM_MEDIUM" = 'in-app' and ${TABLE}."UTM_SOURCE" = 'in-app' then 'in-app / in-app'
        when ${TABLE}."UTM_MEDIUM" = 'self-signup' and ${TABLE}."UTM_SOURCE" = 'self-signup' then 'self-signup / self-signup'
        when ${TABLE}."UTM_MEDIUM" is null and ${TABLE}."UTM_SOURCE" is null then 'not-stamped'
        else 'wrongly-stamped' end;;
  }

  dimension: utm_medium_source {
    group_label: "UTM Parameters"
    type: string
    sql: CONCAT(${TABLE}."UTM_MEDIUM", ' / ', ${TABLE}."UTM_SOURCE") ;;
  }

  dimension: utm_source_pl_group {
    group_label: "UTM Parameters"
    description: "facebook, linkedin, google,bing, paid listicles, review sites, newsletters, content syndication, all other paid sources are grouped for P&L analysis."
    type: string
    sql:case --new utm sources
        when ${TABLE}."UTM_MEDIUM" = 'paid-social' and ${TABLE}."UTM_SOURCE" = 'facebook' then 'paid-social / facebook'
        when ${TABLE}."UTM_MEDIUM" = 'paid-social' and ${TABLE}."UTM_SOURCE" = 'linkedin' then 'paid-social / linkedin'
        when ${TABLE}."UTM_MEDIUM" = 'paid-social' then 'other_paid-social'
        when ${TABLE}."UTM_MEDIUM" = 'paid-search' and ${TABLE}."UTM_SOURCE" = 'google' then 'paid-search / google'
        when ${TABLE}."UTM_MEDIUM" = 'paid-search' and ${TABLE}."UTM_SOURCE" = 'bing' then 'paid-search / bing'
        when ${TABLE}."UTM_MEDIUM" = 'paid-listicle' and ${TABLE}."UTM_SOURCE" = 'matchr' then 'paid-listicle'
        when ${TABLE}."UTM_MEDIUM" = 'paid-company-listing' then 'paid-company-listing'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' then 'sponsored-newsletter'
        when ${TABLE}."UTM_MEDIUM" = 'paid-content-syndication' then 'paid-content-syndication'
        when ${TABLE}."UTM_MEDIUM" in ('paid-video', 'article', 'display', 'native-ads') then 'other_paid'
        --old utm sources. They will be supported until 1st of August.
        when ${TABLE}."UTM_MEDIUM" = 'cpc' and ${TABLE}."UTM_SOURCE" = 'google' then 'paid-search / google'
        when (${TABLE}."UTM_MEDIUM" = 'cpc' or ${TABLE}."UTM_MEDIUM" = 'cpm') and ${TABLE}."UTM_SOURCE" = 'facebook' then 'paid-social / facebook'
        when ${TABLE}."UTM_MEDIUM" = 'cpc' and ${TABLE}."UTM_SOURCE" = 'bing' then 'paid-search / bing'
        when (${TABLE}."UTM_MEDIUM" = 'cpc' or ${TABLE}."UTM_MEDIUM" = 'cpm') and ${TABLE}."UTM_SOURCE" = 'linkedin' then 'paid-social / linkedin'
        when ${TABLE}."UTM_SOURCE" in ('selectsoftwarereviews', 'mvf-global', 'peoplemanagingpeople', 'naturalint', 'recruiterslineup') then 'paid-listicle'
        when ${TABLE}."UTM_MEDIUM" = 'cpc' and ${TABLE}."UTM_SOURCE" = 'capterra' then 'paid-company-listing'
        when ${TABLE}."UTM_MEDIUM" = 'email-newsletter' then 'sponsored-newsletter'
        when ${TABLE}."UTM_MEDIUM" = 'company_profile' then 'paid-company-listing'
        else 'other' end;;
  }

  dimension: utm_source {
    group_label: "UTM Parameters"
    type: string
    sql: ${TABLE}."UTM_SOURCE" ;;
  }

  dimension: utm_campaign {
    group_label: "UTM Parameters"
    type: string
    sql: ${TABLE}."UTM_CAMPAIGN" ;;
  }

  dimension: utm_content {
    group_label: "UTM Parameters"
    type: string
    sql: ${TABLE}."UTM_CONTENT" ;;
  }

  dimension: utm_term {
    group_label: "UTM Parameters"
    type: string
    sql: ${TABLE}."UTM_TERM" ;;
  }

  dimension: lead_source_type {
    type: string
    sql: ${TABLE}."LEAD_SOURCE_TYPE" ;;
  }

  dimension: lead_source {
    type: string
    sql: ${TABLE}."LEAD_SOURCE" ;;
  }

  dimension: lead_source_details {
    type: string
    sql: ${TABLE}."LEAD_SOURCE_DETAILS" ;;
  }

  dimension: prospect_country_name {
    type: string
    sql: ${TABLE}."PROSPECT_COUNTRY_NAME" ;;
  }

  dimension: prospect_company_size {
    type: string
    sql: ${TABLE}."PROSPECT_COMPANY_SIZE" ;;
  }

  dimension: prospect_company_size_group {
    type: string
    sql: case when ${TABLE}."PROSPECT_COMPANY_SIZE" in ('1-50', '51-200', '201-2000', '2000+') then ${TABLE}."PROSPECT_COMPANY_SIZE"
         else 'wrongly-populated' end;;
  }

  dimension: touchpoint_source {
    type: string
    sql: ${TABLE}."TOUCHPOINT_SOURCE" ;;
  }

  dimension: touchpoint_category {
    type: string
    sql: ${TABLE}."TOUCHPOINT_CATEGORY" ;;
  }

  dimension: sf_campaign_name {
    type: string
    sql: ${TABLE}."SF_CAMPAIGN_NAME" ;;
  }

  dimension: prospect_fifty_fifty_multiplier {
    hidden: yes
    type: number
    sql: ${TABLE}."PROSPECT_FIFTY_FIFTY_MULTIPLIER" ;;
  }

  dimension: prospect_multiplier {
    hidden: yes
    type: number
    sql: ${TABLE}."PROSPECT_MULTIPLIER" ;;
  }

  dimension: opportunity_fifty_fifty_multiplier {
    hidden: yes
    type: number
    sql: ${TABLE}."OPPORTUNITY_FIFTY_FIFTY_MULTIPLIER" ;;
  }

  dimension: opportunity_multiplier {
    hidden: yes
    type: number
    sql: ${TABLE}."OPPORTUNITY_MULTIPLIER" ;;
  }

  ###############
  #--MTD Flags--#
  ###############

  dimension: mtd_prospect_flag  {
    type: yesno
    hidden: yes
    sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${TABLE}."PROSPECT_CREATED_AT" )  ;;
  }

  dimension: mtd_mql_flag  {
    type: yesno
    hidden: yes
    sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', case when {% parameter date_approach %} in ('action', 'cohort') then CAST(${TABLE}."MARKETING_QUALIFIED_AT" AS TIMESTAMP_NTZ)
                                                                      else ${TABLE}."PROSPECT_CREATED_AT" end )  ;;
  }

  dimension: mtd_swl_flag  {
    type: yesno
    hidden: yes
    sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', case when {% parameter date_approach %} in ('action', 'cohort') then CAST(${TABLE}."SALES_WORKING_AT" AS TIMESTAMP_NTZ)
                                                                      else ${TABLE}."PROSPECT_CREATED_AT" end)  ;;
  }

  dimension: mtd_demo_booked_flag  {
    type: yesno
    hidden: yes
    sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', case when {% parameter date_approach %} in ('action', 'cohort') then CAST(${TABLE}."FIRST_DEMO_DATE" AS TIMESTAMP_NTZ)
                                                                      else ${TABLE}."PROSPECT_CREATED_AT" end)  ;;
  }

  dimension: mtd_sqo_flag  {
    type: yesno
    hidden: yes
    sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', case when {% parameter date_approach %} in ('action', 'cohort') then CAST(${TABLE}."SALES_QUALIFIED_DATE" AS TIMESTAMP_NTZ)
                                                                      else ${TABLE}."PROSPECT_CREATED_AT" end)  ;;
  }

  dimension: mtd_closed_won_flag  {
    type: yesno
    hidden: yes
    sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', case when {% parameter date_approach %} in ('action', 'cohort') then CAST(${TABLE}."OPPORTUNITY_CLOSE_DATE" AS TIMESTAMP_NTZ)
                                                                      else ${TABLE}."PROSPECT_CREATED_AT" end)  ;;
  }

  ##################
  #--Cohort Flags--#
  ##################

  dimension: cohort_mql_flag  {
    type: number
    hidden: yes
    sql: case when date_trunc('month', ${TABLE}."PROSPECT_CREATED_AT") = date_trunc('month', ${TABLE}."MARKETING_QUALIFIED_AT") then 1 else 0 end ;;
  }

  dimension: cohort_swl_flag  {
    type: number
    hidden: yes
    sql: case when date_trunc('month', ${TABLE}."PROSPECT_CREATED_AT") = date_trunc('month', ${TABLE}."SALES_WORKING_AT") then 1 else 0 end  ;;
  }

  dimension: cohort_demo_booked_flag  {
    type: number
    hidden: yes
    sql: case when date_trunc('month', ${TABLE}."PROSPECT_CREATED_AT") = date_trunc('month', ${TABLE}."FIRST_DEMO_DATE") then 1 else 0 end  ;;
  }

  dimension: cohort_sqo_flag  {
    type: number
    hidden: yes
    sql: case when date_trunc('month', ${TABLE}."PROSPECT_CREATED_AT") = date_trunc('month', ${TABLE}."SALES_QUALIFIED_DATE") then 1 else 0 end  ;;
  }

  dimension: cohort_closed_won_flag  {
    type: number
    hidden: yes
    sql: case when date_trunc('month', ${TABLE}."PROSPECT_CREATED_AT") = date_trunc('month', ${TABLE}."OPPORTUNITY_CLOSE_DATE") then 1 else 0 end  ;;
  }

  #########
  #--IDS--#
  #########

  dimension: touchpoint_id {
    primary_key: yes
    group_label: "IDs"
    type: string
    sql: ${TABLE}."TOUCHPOINT_ID" ;;
  }

  dimension: surrogate_campaign_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."SURROGATE_CAMPAIGN_ID" ;;
  }

  dimension: sf_campaign_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."SF_CAMPAIGN_ID" ;;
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
  }

  dimension: contact_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."CONTACT_ID" ;;
  }

  dimension: heap_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."HEAP_ID" ;;
  }

  dimension: opportunity_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."OPPORTUNITY_ID" ;;
  }

  ################
  #--TIMESTAMPS--#
  ################

  dimension_group: prospect_created {
    view_label: "Milestones"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."PROSPECT_CREATED_AT" ;;
  }

  dimension_group: marketing_qualified {
    view_label: "Milestones"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."MARKETING_QUALIFIED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: sales_working {
    view_label: "Milestones"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."SALES_WORKING_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: demo_booked {
    view_label: "Milestones"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."FIRST_DEMO_DATE" ;;
  }

  dimension_group: sales_qualified {
    view_label: "Milestones"
    description: "The date the prospect's furthest advanced opportunity reached Sales Qualified status, if it did"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."SALES_QUALIFIED_DATE";;
  }

  dimension_group: opportunity_close {
    view_label: "Milestones"
    description: "The date when the prospect's furthest advanced opportunity was closed"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."OPPORTUNITY_CLOSE_DATE";;
  }

  dimension_group: touched {
    view_label: "Milestones"
    description: "The time when the prospect is exposed to marketing activity"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."TOUCHED_AT";;
  }

  ################
  #--PARAMETERS--#
  ################

  parameter: attribution_model {
    group_label: "Parameters"
    description: "Selection of attribution model between old (50-50) and new (weighted position decay). New attribution model is default value. Only select if you want to use old attribution model"
    type: string
    allowed_value: {value: "50-50"}
    allowed_value: {value: "Weighted Position Decay"}
  }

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
    allowed_value: {label: "Day" value: "Day"}
    allowed_value: {label: "Week" value: "Week"}
    allowed_value: {label: "Month" value: "Month"}
    allowed_value: {label: "Quarter" value: "Quarter"}
  }

  parameter: utm_component {
    group_label: "Parameters"
    description: "Selection of granularity of utm parameters"
    type: string
    allowed_value: {label: "Medium Paid-Nonpaid Grouping" value: "medium-paid"}
    allowed_value: {label: "Medium Group" value: "medium-group"}
    allowed_value: {label: "Medium" value: "medium"}
    allowed_value: {label: "Medium & Source Group" value: "medium-source-group"}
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

  ########################
  #--DYNAMIC DIMENSIONS--#
  ########################

  dimension: prospect_attribution_model {
    hidden: yes
    type: number
    sql:case when {% parameter attribution_model %} = '50-50' then ${prospect_fifty_fifty_multiplier}
        else ${prospect_multiplier}
    end;;
  }

  dimension: opportunity_attribution_model {
    hidden: yes
    type: number
    sql:case when {% parameter attribution_model %} = '50-50' then ${opportunity_fifty_fifty_multiplier}
        else ${opportunity_multiplier}
    end;;
  }

  dimension: d_utm_medium_source {
    group_label: "Dynamic Dimension"
    description: "Dynamic UTM grouping. It will be updated with UTM Component parameter."
    sql:
      case
        when {% parameter utm_component %} = 'medium-paid' then  ${utm_medium_paid_nonpaid_group}
        when {% parameter utm_component %} = 'medium-group' then  ${utm_medium_group}
        when {% parameter utm_component %} = 'medium' then ${utm_medium}
        when {% parameter utm_component %} = 'medium-source-group' then ${utm_medium_source_group}
        when {% parameter utm_component %} = 'medium-source' then ${utm_medium_source}
        when {% parameter utm_component %} = 'source-pl-group' then ${utm_source_pl_group}
        when {% parameter utm_component %} = 'source' then ${utm_source}
      end ;;
  }

  dimension: d_propect_created_date {
    group_label: "Dynamic Dimension"
    description: "Dynamic Prospect creation date. It will be updated with Period Component parameter."
    sql:
      case
        when {% parameter period_component %} = 'Day' then  to_char(${prospect_created_date})
        when {% parameter period_component %} = 'Week' then  to_char(${prospect_created_week})
        when {% parameter period_component %} = 'Month' then to_char(${prospect_created_month})
        when {% parameter period_component %} = 'Quarter' then to_char(${prospect_created_quarter})
      end ;;
  }

  dimension: d_mql_date {
    group_label: "Dynamic Dimension"
    description: "Dynamic marketing qualified date. It will be updated with Period Component parameter."
    sql:
      case
        when {% parameter period_component %} = 'Day' then  to_char(${marketing_qualified_date})
        when {% parameter period_component %} = 'Week' then  to_char(${marketing_qualified_week})
        when {% parameter period_component %} = 'Month' then to_char(${marketing_qualified_month})
        when {% parameter period_component %} = 'Quarter' then to_char(${marketing_qualified_quarter})
      end ;;
  }

  dimension: d_swl_date {
    group_label: "Dynamic Dimension"
    description: "Dynamic sales working date. It will be updated with Period Component parameter."
    sql:
      case
        when {% parameter period_component %} = 'Day' then  to_char(${sales_working_date})
        when {% parameter period_component %} = 'Week' then  to_char(${sales_working_week})
        when {% parameter period_component %} = 'Month' then to_char(${sales_working_month})
        when {% parameter period_component %} = 'Quarter' then to_char(${sales_working_quarter})
      end ;;
  }

  dimension: d_demo_booked_date {
    group_label: "Dynamic Dimension"
    description: "Dynamic demo booked date. It will be updated with Period Component parameter."
    sql:
      case
        when {% parameter period_component %} = 'Day' then  to_char(${demo_booked_date})
        when {% parameter period_component %} = 'Week' then  to_char(${demo_booked_week})
        when {% parameter period_component %} = 'Month' then to_char(${demo_booked_month})
        when {% parameter period_component %} = 'Quarter' then to_char(${demo_booked_quarter})
      end ;;
  }

  dimension: d_sqo_date {
    group_label: "Dynamic Dimension"
    description: "Dynamic sales qualified opportunity date. It will be updated with Period Component parameter."
    sql:
      case
        when {% parameter period_component %} = 'Day' then  to_char(${sales_qualified_date})
        when {% parameter period_component %} = 'Week' then  to_char(${sales_qualified_week})
        when {% parameter period_component %} = 'Month' then to_char(${sales_qualified_month})
        when {% parameter period_component %} = 'Quarter' then to_char(${sales_qualified_quarter})
      end ;;
  }

  dimension: d_opp_closed_date {
    group_label: "Dynamic Dimension"
    description: "Dynamic opportunity closed date. It will be updated with Period Component parameter."
    sql:
      case
        when {% parameter period_component %} = 'Day' then  to_char(${opportunity_close_date})
        when {% parameter period_component %} = 'Week' then  to_char(${opportunity_close_week})
        when {% parameter period_component %} = 'Month' then to_char(${opportunity_close_month})
        when {% parameter period_component %} = 'Quarter' then to_char(${opportunity_close_quarter})
      end ;;
  }

  ##############
  #--MEASURES--#
  ##############

  measure: count {
    type: count
    drill_fields: []
  }

  measure: num_dowloads {
    label: "# Downloads"
    description: "Count of Gated Asset Downloads"
    group_label: "Prospect Conversions"
    type: sum
    sql: ${TABLE}."DOWNLOADS" ;;
  }

  measure: num_prospects {
    label: "# Prospect"
    description: "Count of Prospect created"
    group_label: "Prospect Conversions"
    type: sum
    sql: ${prospect_attribution_model} ;;
    value_format_name: decimal_1
  }

  measure: num_marketing_qualified {
    label: "# MQL"
    description: "Count of Marketing Qualified Leads"
    group_label: "Prospect Conversions"
    type: sum
    sql:
      case
          when {% parameter date_approach %} = 'cohort' then ${TABLE}."MARKETING_QUALIFIED" * ${prospect_attribution_model} * ${cohort_mql_flag}
          else ${TABLE}."MARKETING_QUALIFIED" * ${prospect_attribution_model}
      end ;;
    value_format_name: decimal_1
    }

  measure: num_sales_working {
    label: "# SWL"
    description: "Count of Sales Working Leads"
    group_label: "Prospect Conversions"
    type: sum
    sql:
      case
        when {% parameter date_approach %} = 'cohort' then ${TABLE}."SALES_WORKING" * ${prospect_attribution_model} * ${cohort_swl_flag}
        else ${TABLE}."SALES_WORKING" * ${prospect_attribution_model}
      end ;;
    value_format_name: decimal_1
  }

  measure: num_demo_booked {
    label: "# Demo Booked"
    description: "Count of Demos Booked"
    group_label: "Prospect Conversions"
    type: sum
    sql:
      case
        when {% parameter date_approach %} = 'cohort' then ${TABLE}."DEMO_BOOKED" * ${prospect_attribution_model} * ${cohort_demo_booked_flag}
        else ${TABLE}."DEMO_BOOKED" * ${prospect_attribution_model}
      end ;;
    value_format_name: decimal_1
  }

  measure: num_sales_qualified {
    label: "# SQO"
    description: "Count of Sales Qualified Opportunities"
    group_label: "Opportunity Conversions"
    type: sum
    sql:
      case
        when {% parameter date_approach %} = 'cohort' then ${TABLE}."SALES_QUALIFIED" * ${opportunity_attribution_model} * ${cohort_sqo_flag}
        else ${TABLE}."SALES_QUALIFIED" * ${opportunity_attribution_model}
      end ;;
    value_format_name: decimal_1
  }

  measure: num_closed_won {
    label: "# Closed Won"
    description: "Count of Closed Won Opportunities"
    group_label: "Opportunity Conversions"
    type: sum
    sql:
      case
        when {% parameter date_approach %} = 'cohort' then ${TABLE}."CLOSED_WON" * ${opportunity_attribution_model} * ${cohort_closed_won_flag}
        else ${TABLE}."CLOSED_WON" * ${opportunity_attribution_model}
      end ;;
    value_format_name: decimal_1
  }

  measure: num_prospects_mtd {
    label: "# Prospect MtD"
    description: "Count of Prospect created - Month to Date"
    group_label: "Prospect Conversions"
    type: sum
    sql: ${prospect_attribution_model} ;;
    value_format_name: decimal_1
    filters: [mtd_prospect_flag: "yes"]
  }

  measure: num_marketing_qualified_mtd {
    label: "# MQL MtD"
    description: "Count of Marketing Qualified Leads - Month to Date"
    group_label: "Prospect Conversions"
    type: sum
    sql:
      case
        when {% parameter date_approach %} = 'cohort' then ${TABLE}."MARKETING_QUALIFIED" * ${prospect_attribution_model} * ${cohort_mql_flag}
        else ${TABLE}."MARKETING_QUALIFIED" * ${prospect_attribution_model}
      end ;;
    value_format_name: decimal_1
    filters: [mtd_mql_flag: "yes"]
  }

  measure: num_sales_working_mtd {
    label: "# SWL MtD"
    description: "Count of Sales Working Leads - Month to Date"
    group_label: "Prospect Conversions"
    type: sum
    sql:
      case
        when {% parameter date_approach %} = 'cohort' then ${TABLE}."SALES_WORKING" * ${prospect_attribution_model} * ${cohort_swl_flag}
        else ${TABLE}."SALES_WORKING" * ${prospect_attribution_model}
      end ;;
    value_format_name: decimal_1
    filters: [mtd_swl_flag: "yes"]
  }

  measure: num_demo_booked_mtd {
    label: "# Demo Booked MtD"
    description: "Count of Demos Booked - Month to Date"
    group_label: "Prospect Conversions"
    type: sum
    sql:
      case
        when {% parameter date_approach %} = 'cohort' then ${TABLE}."DEMO_BOOKED" * ${prospect_attribution_model} * ${cohort_demo_booked_flag}
        else ${TABLE}."DEMO_BOOKED" * ${prospect_attribution_model}
      end ;;
    value_format_name: decimal_1
    filters: [mtd_demo_booked_flag: "yes"]
  }

  measure: num_sales_qualified_mtd {
    label: "# SQO MtD"
    description: "Count of Sales Qualified Opportunities - Month to Date"
    group_label: "Opportunity Conversions"
    type: sum
    sql:
      case
        when {% parameter date_approach %} = 'cohort' then ${TABLE}."SALES_QUALIFIED" * ${opportunity_attribution_model} * ${cohort_sqo_flag}
        else ${TABLE}."SALES_QUALIFIED" * ${opportunity_attribution_model}
      end ;;
    value_format_name: decimal_1
    filters: [mtd_sqo_flag: "yes"]
  }

  measure: num_closed_won_mtd {
    label: "# Closed Won MtD"
    description: "Count of Closed Won Opportunities - Month to Date"
    group_label: "Opportunity Conversions"
    type: sum
    sql:
    case
      when {% parameter date_approach %} = 'cohort' then ${TABLE}."CLOSED_WON" * ${opportunity_attribution_model} * ${cohort_closed_won_flag}
      else ${TABLE}."CLOSED_WON" * ${opportunity_attribution_model}
    end ;;
    value_format_name: decimal_1
    filters: [mtd_closed_won_flag: "yes"]
  }

  ######################
  #--DYNAMIC MEASURES--#
  ######################

  measure: d_num_prospects {
    label: "# D Prospect"
    type: number
    group_label: "Dynamic Measures"
    description: "Dynamic count of prospect created. This measure is updated by Period Component parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_prospects_mtd}
      {% else %}
        ${num_prospects}
      {% endif %};;
    value_format_name: decimal_1
  }

  measure: d_num_marketing_qualified {
    label: "# D MQL"
    type: number
    description: "Dynamic count of marketing qualified leads. This measure is updated by Period Component parameter."
    group_label: "Dynamic Measures"
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_marketing_qualified_mtd}
      {% else %}
        ${num_marketing_qualified}
      {% endif %};;
    value_format_name: decimal_1
  }

  measure: d_num_sales_working {
    label: "# D SWL"
    type: number
    description: "Dynamic count of sales working leads. This measure is updated by Period Component parameter."
    group_label: "Dynamic Measures"
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_sales_working_mtd}
      {% else %}
        ${num_sales_working}
      {% endif %};;
    value_format_name: decimal_1
  }

  measure: d_num_demo_booked {
    label: "# D Demo Booked"
    type: number
    description: "Dynamic count of demos booked. This measure is updated by Period Component parameter."
    group_label: "Dynamic Measures"
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_demo_booked_mtd}
      {% else %}
        ${num_demo_booked}
      {% endif %};;
    value_format_name: decimal_1
  }

  measure: d_num_sales_qualified {
    label: "# D SQO"
    type: number
    description: "Dynamic count of sales qualified opportunities. This measure is updated by Period Component parameter."
    group_label: "Dynamic Measures"
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_sales_qualified_mtd}
      {% else %}
        ${num_sales_qualified}
      {% endif %};;
    value_format_name: decimal_1
  }

  measure: d_num_closed_won {
    label: "# D Closed Won"
    type: number
    description: "Dynamic count of closed won opportunities. This measure is updated by Period Component parameter."
    group_label: "Dynamic Measures"
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_closed_won_mtd}
      {% else %}
        ${num_closed_won}
      {% endif %};;
    value_format_name: decimal_1
  }

  ############
  #--RATIOS--#
  ############

  measure: prospect_created_to_mql {
    label: "% Prospects Created to MQL"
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

  measure: swl_to_demo_booked {
    label: "% SWL to Demo Booked"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_demo_booked} / nullif(${d_num_sales_working}, 0) ;;
    value_format_name: percent_2
  }

  measure: demo_booked_to_sqo {
    label: "% Demo Booked to SQO"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_sales_qualified} / nullif(${d_num_demo_booked}, 0) ;;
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
}
