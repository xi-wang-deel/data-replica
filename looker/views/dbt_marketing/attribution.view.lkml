view: attribution {
  sql_table_name: "DBT_MARKETING"."ATTRIBUTION"
    ;;

#{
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
    sql: ${utm_medium} in ('article','free-company-profile','contributed-content','display','email-sequence','email','event-sponsored-ad','intent-data','native-ads','ooh','social','paid-company-listing','paid-content-syndication','paid-listicle','paid-lead-buy','paid-search','paid-social','paid-video','pdf','podcast','print-ad','sponsored-newsletter','sponsored-post','webinar','tradeshow','tradeshow-sponsorship','tradeshow-attendance-only','event','hosted-deel-event','partner','in-app','self-signup','organic-community') ;;
  }

  dimension: is_acceptable_source {
    group_label: "UTM Parameters"
    description: "Filter to check if source is one of mediums that are defined in campaign name generator"
    type: yesno
    sql: ${utm_source} in ('quora','capterra','g2','trustpilot','globalpayrollassociation','producthunt','hubspot.com','google','thetradedesk','yahoo-jp','producthunt','outreach','hs_automation','hs_email','sendgrid','sales_gmail','braze','zigzaghr','mtsprout','hrpraktijk','chronl','paperjam','thenextweb','g2','clearbit','outbrain','taboola','yahoo-ads','ooh','facebook','instagram','linkedin','reddit','tiktok','twitter','youtube','quora','threads','capterra','g2','sourceforge','trustpilot','madison-logic','demand-works','matchr','mvf-global','natural_intelligence','peoplemanagingpeople','selectsoftwarereviews','shortlister','hrlineup','recruiterslineup','selecthub','techno-advice','selecthub','peoplemanagingpeople','prospectpath','techno-advice','mvf-global','bing','google','blind-ads','facebook','linkedin','quora','reddit','tiktok','twitter','youtube','gated_assets','external_invoice','raconteur','20vc','thestartuppodcast','hemispheres','accountingtoday','build-raise-scale','caliberhr','caotrends','cashnut','ceotrends','cfotrends','cfobrew','cooupdate','future-of-work-essentials','dch','digitalworkplacetrends','eemagazine','employeeexperiencepro','entbusinessnews','enterprisewebpro','ere','failory','hitechedge','houcks','hrci','hrdive','hr-morning','hr-nz','hr-brew','hr-grapevine','hrm','hrpronews','hrreview','human-times','inside.com','insideoffice','internalcommspro','owler','paved','personnel-today','pitch-club','pitchwall','remoteworkingtrends','sifted','slidebean','smartbriefcfos','techround','trendsvc','eemagazine','entrepreneur','fintechnext','founderspass','hrcom','nedonboard','planetcompliance','webinar','tradeshow','tradeshow-sponsorship','tradeshow-attendance-only','event','hosted-deel-event','partner','in-app','self-signup','slack') ;;
  }

  dimension: is_paid_medium_source {
    group_label: "UTM Parameters"
    description: "Filter to check if medium is reported on paid marketing performance explore. Please use that explore for this kind of medium"
    type: yesno
    sql: ${utm_medium} in ('article','display','native-ads','paid-company-listing','paid-content-syndication','paid-listicle','paid-lead-buy','paid-search','paid-social','paid-video','podcast','sponsored-newsletter','sponsored-post') ;;
  }

  dimension: utm_medium_group {
    group_label: "UTM Parameters"
    type: string
    sql:case when ${utm_medium} is null then 'not-stamped'
             when not ${is_acceptable_medium} then 'wrongly-stamped'
             else ${utm_medium}
        end ;;
  }

  dimension: utm_medium_paid_nonpaid_group {
    group_label: "UTM Parameters"
    description: "Paid mediums are article, display, native-ads, paid-company-listing, paid-content-syndication, paid-listicle, paid-lead-buy, paid-search, paid-social and paid-video, sponsored-newsletter."
    type: string
    sql:case --paid properly stamped mediums
        when ${TABLE}."UTM_MEDIUM" in ('article','display','native-ads','paid-company-listing','paid-content-syndication','paid-listicle','paid-lead-buy','paid-search','paid-social','paid-video','podcast','print-ad','sponsored-newsletter','sponsored-post') then 'paid'
        --paid old or wrongly stamped mediums
        when ${TABLE}."UTM_MEDIUM" in ('cpc','cpm','email-newsletter','ppc','company_profile','paidsocial','paid','paid social') then 'paid'
        when regexp_like(${TABLE}."UTM_MEDIUM", '^[0-9]{11}$') and ${TABLE}."UTM_SOURCE" = 'google' then 'paid'
        --nonpaid properly stamped mediums
        when ${TABLE}."UTM_MEDIUM" in ('free-company-profile','contributed-content','email-sequence','email','event-sponsored-ad','intent-data','ooh','social','pdf','webinar','tradeshow','tradeshow-sponsorship','tradeshow-attendance-only','event','hosted-deel-event','in-app','self-signup','organic-community') then 'nonpaid'
        --nonpaid old or wrongly stamped mediums
        when ${TABLE}."UTM_MEDIUM" in ('nonpaid','referral','email-blast','copy_mail','survey','Tradeshow','mql-email','deel-hosted-event','Webinar','direct-referral','direct','organic','social','content','banner') then 'nonpaid'
        --else
        else 'other' end;;
  }

  dimension: utm_medium_source_group {
    group_label: "UTM Parameters"
    type: string
    sql:case when ${utm_medium} is null and ${utm_source} is null then 'not-stamped'
             when not ${is_acceptable_medium} or not ${is_acceptable_source} then 'wrongly-stamped'
             else CONCAT(${utm_medium}, ' / ', ${utm_source})
        end ;;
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
        when ${TABLE}."UTM_MEDIUM" = 'paid-search' then 'paid-search / google'
        when ${TABLE}."UTM_MEDIUM" = 'paid-listicle' then 'paid-listicle'
        when ${TABLE}."UTM_MEDIUM" = 'paid-lead-buy' then 'paid-lead-buy'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-post' then 'sponsored-post'
        when ${TABLE}."UTM_MEDIUM" = 'paid-company-listing' then 'paid-company-listing'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' then 'sponsored-newsletter'
        when ${TABLE}."UTM_MEDIUM" = 'paid-content-syndication' then 'paid-content-syndication'
        when ${TABLE}."UTM_MEDIUM" in ('article','display','native-ads','paid-video','podcast','print-ad') then 'other_paid'
        --old utm sources. They will be supported until 1st of August.
        when ${TABLE}."UTM_MEDIUM" in ('tradeshow-sponsorship', 'hosted-deel-event', 'Tradeshow', 'webinar', 'email', 'mql-email', 'referral', 'in-app', 'tradeshow-attendance-only', 'self-signup', 'deel-hosted-event', 'event', 'Event', 'direct-referral', 'free-company-profile') then 'nonpaid'
        when ${TABLE}."UTM_MEDIUM" in ('organic', 'pdf') or ${TABLE}."UTM_SOURCE" = 'organic' then 'organic'
        when ${TABLE}."UTM_MEDIUM" = 'cpc' and ${TABLE}."UTM_SOURCE" = 'google' then 'paid-search / google'
        when ${TABLE}."UTM_MEDIUM" in ('cpc', 'cpm', 'paid', 'paidsocial', 'paid social') and ${TABLE}."UTM_SOURCE" in ('facebook', 'Facebook') then 'paid-social / facebook'
        when ${TABLE}."UTM_MEDIUM" = 'facebook' and ${TABLE}."UTM_SOURCE" = 'paid-social' then 'paid-social / facebook'
        when ${TABLE}."UTM_MEDIUM" = 'cpc' and ${TABLE}."UTM_SOURCE" = 'bing' then 'paid-search / bing'
        when ${TABLE}."UTM_MEDIUM" in ('cpc', 'cpm', 'paid') and ${TABLE}."UTM_SOURCE" = 'linkedin' then 'paid-social / linkedin'
        when ${TABLE}."UTM_SOURCE" in ('selectsoftwarereviews', 'mvf-global', 'peoplemanagingpeople', 'naturalint', 'recruiterslineup') then 'paid-listicle'
        when ${TABLE}."UTM_MEDIUM" = 'cpc' and ${TABLE}."UTM_SOURCE" = 'capterra' then 'paid-company-listing'
        when ${TABLE}."UTM_MEDIUM" = 'email-newsletter' or ${TABLE}."UTM_SOURCE" = 'hrgrapevine' then 'sponsored-newsletter'
        when ${TABLE}."UTM_MEDIUM" = 'company_profile' then 'paid-company-listing'
        when ${TABLE}."UTM_MEDIUM" in ('cpc', 'cpm', 'paid-search', 'other_paid') or ${TABLE}."UTM_SOURCE" in ('BuiltToSellNews') then 'other_paid'
        when ${TABLE}."UTM_SOURCE" = 'direct' then 'organic'
        when regexp_like(${TABLE}."UTM_MEDIUM", '^[0-9]{11}$') and ${TABLE}."UTM_SOURCE" = 'google' then 'paid-search / google'
        else 'non-growth' end;;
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
#}

#{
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
#}

  dimension: lead_source_type {
    group_label: "Prospect Lead Source"
    type: string
    sql: ${TABLE}."LEAD_SOURCE_TYPE" ;;
  }

  dimension: lead_source {
    group_label: "Prospect Lead Source"
    type: string
    sql: ${TABLE}."LEAD_SOURCE" ;;
  }

  dimension: lead_source_details {
    group_label: "Prospect Lead Source"
    type: string
    sql: ${TABLE}."LEAD_SOURCE_DETAILS" ;;
  }

  dimension: lead_source_assets {
    group_label: "Prospect Lead Source"
    type: string
    sql: ${TABLE}."LEAD_SOURCE_ASSETS" ;;
  }

  dimension: prospect_status {
    type: string
    sql: ${TABLE}."PROSPECT_STATUS" ;;
  }

  dimension: prospect_country_name {
    map_layer_name: countries
    type: string
    sql: ${TABLE}."PROSPECT_COUNTRY_NAME" ;;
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

  ###############
  #--MTD Flags--#
  ###############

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

  ##################
  #--Cohort Flags--#
  ##################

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

  #########
  #--IDS--#
  #########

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

  dimension: hubspot_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."HUBSPOT_ID" ;;
  }

  dimension: opportunity_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."OPPORTUNITY_ID" ;;
  }

  dimension: opportunity_name {
    type: string
    sql: ${TABLE}."OPPORTUNITY_NAME" ;;
  }

  dimension: opportunity_type {
    type: string
    sql: ${TABLE}."OPPORTUNITY_TYPE" ;;
  }

  dimension: salesforce_campaign_id {
    group_label: "Salesforce Campaign Details"
    type: string
    sql: ${TABLE}."SALESFORCE_CAMPAIGN_ID" ;;
  }

  dimension: salesforce_campaign_name {
    group_label: "Salesforce Campaign Details"
    type: string
    sql: LOWER(${TABLE}."SALESFORCE_CAMPAIGN_NAME") ;;
  }

  dimension: salesforce_campaign_group {
    group_label: "Salesforce Campaign Details"
    type: string
    sql: case when ${TABLE}."SALESFORCE_CAMPAIGN_NAME" ilike '%^_global^_%' escape '^' and ${TABLE}."SALESFORCE_CAMPAIGN_NAME" ilike '%webinar%' then 'Global Webinar'
             when ${TABLE}."SALESFORCE_CAMPAIGN_NAME" ilike '%webinar%' then 'Regional Webinar'
             when ${TABLE}."SALESFORCE_CAMPAIGN_NAME" ilike '%event%' then 'Event'
             when ${TABLE}."SALESFORCE_CAMPAIGN_NAME" ilike '%^_tss' escape '^' then 'Tradeshow - Sponsorship'
             when ${TABLE}."SALESFORCE_CAMPAIGN_NAME" ilike '%^_tsa' escape '^' then 'Tradeshow - Attendee'
             when ${TABLE}."SALESFORCE_CAMPAIGN_NAME" ilike '%^_dhe' escape '^' then 'Hosted Deel Event'
             when ${TABLE}."SALESFORCE_CAMPAIGN_NAME" ilike '%^_pse' escape '^' then 'Partner Sponsored Event'
        end ;;
  }

  dimension: gated_content_name {
    group_label: "Salesforce Campaign Details"
    type: string
    sql: SPLIT_PART(${salesforce_campaign_name}, '_', 3) ;;
    description: "Gated content name is extracted from salesforce campaign name. Third element of campaign name by underscore indicates content name."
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
      hour_of_day,
      date,
      day_of_week,
      day_of_month,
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

  dimension_group: demo_occurred {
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
    sql: ${TABLE}."FIRST_DEMO_OCCURRED_DATE" ;;
  }

  dimension_group: opportunity_created {
    view_label: "Milestones"
    type: time
    timeframes: [
      raw,
      time,
      hour_of_day,
      date,
      day_of_week,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."OPPORTUNITY_CREATED_AT" ;;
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

  dimension: d_demo_occurred_date {
    group_label: "Dynamic Dimension"
    description: "Dynamic demo occurred date. It will be updated with Period Component parameter."
    sql:
      case
        when {% parameter period_component %} = 'Day' then  to_char(${demo_occurred_date})
        when {% parameter period_component %} = 'Week' then  to_char(${demo_occurred_week})
        when {% parameter period_component %} = 'Month' then to_char(${demo_occurred_month})
        when {% parameter period_component %} = 'Quarter' then to_char(${demo_occurred_quarter})
      end ;;
  }

  dimension: d_opp_created_date {
    group_label: "Dynamic Dimension"
    description: "Dynamic opportunity creation date. It will be updated with Period Component parameter."
    sql:
      case
        when {% parameter period_component %} = 'Day' then  to_char(${opportunity_created_date})
        when {% parameter period_component %} = 'Week' then  to_char(${opportunity_created_week})
        when {% parameter period_component %} = 'Month' then to_char(${opportunity_created_month})
        when {% parameter period_component %} = 'Quarter' then to_char(${opportunity_created_quarter})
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

  dimension: d_touched_date {
    group_label: "Dynamic Dimension"
    description: "Dynamic touched date. It will be updated with Period Component parameter."
    sql:
      case
        when {% parameter period_component %} = 'Day' then  to_char(${touched_date})
        when {% parameter period_component %} = 'Week' then  to_char(${touched_week})
        when {% parameter period_component %} = 'Month' then to_char(${touched_month})
        when {% parameter period_component %} = 'Quarter' then to_char(${touched_quarter})
      end ;;
  }

  ##############
  #--MEASURES--#
  ##############

  set: drill_set {
    fields: [touchpoint_id, prospect_id, contact_id, lead_id, opportunity_id, utm_medium, utm_source, marketing_campaigns.campaign_name, lead_source, lead_source_details, prospect_country_name, prospect_company_size,
      prospect_multiplier, opportunity_multiplier, touched_date,  prospect_created_date, marketing_qualified_date, demo_occurred_date, sales_working_date, sales_qualified_date, opportunity_close_date]
  }

  measure: count {
    type: count
    drill_fields: [drill_set*]
  }

  measure: num_dowloads {
    label: "# Downloads"
    description: "Count of Gated Asset Downloads"
    group_label: "Prospect Conversions"
    type: sum
    sql: ${TABLE}."DOWNLOADS" ;;
    drill_fields: [drill_set*]
  }

  measure: num_prospects {
    label: "# Prospect"
    description: "Count of Prospect created"
    group_label: "Prospect Conversions"
    type: sum
    sql: ${prospect_multiplier} ;;
    value_format_name: decimal_1
    drill_fields: [drill_set*]
  }

  measure: num_marketing_qualified {
    label: "# MQL"
    description: "Count of Marketing Qualified Leads"
    group_label: "Prospect Conversions"
    type: sum
    sql:
      case
          when {% parameter date_approach %} = 'cohort' then ${TABLE}."MARKETING_QUALIFIED" * ${prospect_multiplier} * ${cohort_mql_flag}
          else ${TABLE}."MARKETING_QUALIFIED" * ${prospect_multiplier}
      end ;;
    value_format_name: decimal_1
    drill_fields: [drill_set*]
    }

  measure: num_sales_working {
    label: "# SWL"
    description: "Count of Sales Working Leads"
    group_label: "Prospect Conversions"
    type: sum
    sql:
      case
        when {% parameter date_approach %} = 'cohort' then ${TABLE}."SALES_WORKING" * ${prospect_multiplier} * ${cohort_swl_flag}
        else ${TABLE}."SALES_WORKING" * ${prospect_multiplier}
      end ;;
    value_format_name: decimal_1
    drill_fields: [drill_set*]
  }

  measure: num_demo_occurred {
    label: "# Demo Occurred"
    description: "Count of Demos Occurred"
    group_label: "Prospect Conversions"
    type: sum
    sql:
      case
        when {% parameter date_approach %} = 'cohort' then ${TABLE}."DEMO_OCCURRED" * ${prospect_multiplier} * ${cohort_demo_occurred_flag}
        else ${TABLE}."DEMO_OCCURRED" * ${prospect_multiplier}
      end ;;
    value_format_name: decimal_1
    drill_fields: [drill_set*]
  }

  measure: num_opp_created {
    label: "# Opp Created"
    description: "Count of Opportunities Created"
    group_label: "Opportunity Conversions"
    type: sum
    sql:
      case
        when {% parameter date_approach %} = 'cohort' then ${opportunity_multiplier} * ${cohort_opp_created_flag}
        else ${opportunity_multiplier}
      end ;;
    value_format_name: decimal_1
    drill_fields: [drill_set*]
  }

  measure: num_sales_qualified {
    label: "# SQO"
    description: "Count of Sales Qualified Opportunities"
    group_label: "Opportunity Conversions"
    type: sum
    sql:
      case
        when {% parameter date_approach %} = 'cohort' then ${TABLE}."SALES_QUALIFIED" * ${opportunity_multiplier} * ${cohort_sqo_flag}
        else ${TABLE}."SALES_QUALIFIED" * ${opportunity_multiplier}
      end ;;
    value_format_name: decimal_1
    drill_fields: [drill_set*]
  }

  measure: num_closed_won {
    label: "# Closed Won"
    description: "Count of Closed Won Opportunities"
    group_label: "Opportunity Conversions"
    type: sum
    sql:
      case
        when {% parameter date_approach %} = 'cohort' then ${TABLE}."CLOSED_WON" * ${opportunity_multiplier} * ${cohort_closed_flag}
        else ${TABLE}."CLOSED_WON" * ${opportunity_multiplier}
      end ;;
    value_format_name: decimal_1
    drill_fields: [drill_set*]
  }

  measure: pipeline_arr_generated {
    label: "$ Pipeline ARR Generated"
    description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - All opportunities except Pre-qual"
    group_label: "Revenues"
    type: sum
    sql:${TABLE}."PIPELINE_ARR_GENERATED" * ${opportunity_multiplier} ;;
    value_format_name: usd_0
    drill_fields: [drill_set*]
  }

  measure: pipeline_arr_open {
    label: "$ Pipeline ARR Open"
    description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - Open opportunities(not Closed or Pre-qual)"
    group_label: "Revenues"
    type: sum
    sql:${TABLE}."PIPELINE_ARR_OPEN" * ${opportunity_multiplier} ;;
    value_format_name: usd_0
    drill_fields: [drill_set*]
  }

  measure: closed_won_arr_forecast {
    label: "$ Forecasted Closed Won ARR"
    description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - Only Closed Won opportunities"
    group_label: "Revenues"
    type: sum
    sql:${TABLE}."CLOSED_WON_ARR_FORECAST" * ${opportunity_multiplier} ;;
    value_format_name: usd_0
    drill_fields: [drill_set*]
  }

  measure: estimated_sqo_arr_forecast {
    label: "$ Estimated ARR Forecast"
    description: "An estimate for Closed Won ARR Forecast, based on historic values for conversion from SQO to Closed Won"
    group_label: "Revenues"
    type: sum
    sql: ${TABLE}."ESTIMATED_SQO_ARR_FORECAST" * ${opportunity_multiplier} ;;
    value_format_name: usd_0
  }

  measure: num_prospects_mtd {
    label: "# Prospect MtD"
    description: "Count of Prospect created - Month to Date"
    group_label: "Prospect Conversions"
    type: sum
    sql: ${prospect_multiplier} ;;
    value_format_name: decimal_1
    filters: [mtd_prospect_flag: "yes"]
    drill_fields: [drill_set*]
  }

  measure: num_marketing_qualified_mtd {
    label: "# MQL MtD"
    description: "Count of Marketing Qualified Leads - Month to Date"
    group_label: "Prospect Conversions"
    type: sum
    sql:
      case
        when {% parameter date_approach %} = 'cohort' then ${TABLE}."MARKETING_QUALIFIED" * ${prospect_multiplier} * ${cohort_mql_flag}
        else ${TABLE}."MARKETING_QUALIFIED" * ${prospect_multiplier}
      end ;;
    value_format_name: decimal_1
    filters: [mtd_mql_flag: "yes"]
    drill_fields: [drill_set*]
  }

  measure: num_sales_working_mtd {
    label: "# SWL MtD"
    description: "Count of Sales Working Leads - Month to Date"
    group_label: "Prospect Conversions"
    type: sum
    sql:
      case
        when {% parameter date_approach %} = 'cohort' then ${TABLE}."SALES_WORKING" * ${prospect_multiplier} * ${cohort_swl_flag}
        else ${TABLE}."SALES_WORKING" * ${prospect_multiplier}
      end ;;
    value_format_name: decimal_1
    filters: [mtd_swl_flag: "yes"]
    drill_fields: [drill_set*]
  }

  measure: num_demo_occurred_mtd {
    label: "# Demo Occurred MtD"
    description: "Count of Demos Occurred - Month to Date"
    group_label: "Prospect Conversions"
    type: sum
    sql:
      case
        when {% parameter date_approach %} = 'cohort' then ${TABLE}."DEMO_OCCURRED" * ${prospect_multiplier} * ${cohort_demo_occurred_flag}
        else ${TABLE}."DEMO_OCCURRED" * ${prospect_multiplier}
      end ;;
    value_format_name: decimal_1
    filters: [mtd_demo_occurred_flag: "yes"]
    drill_fields: [drill_set*]
  }

  measure: num_opp_created_mtd {
    label: "# Opp Created MtD"
    description: "Count of Opportunities Created - Month to Date"
    group_label: "Opportunity Conversions"
    type: sum
    sql:
      case
        when {% parameter date_approach %} = 'cohort' then ${opportunity_multiplier} * ${cohort_opp_created_flag}
        else ${opportunity_multiplier}
      end ;;
    value_format_name: decimal_1
    filters: [mtd_opp_created_flag: "yes"]
    drill_fields: [drill_set*]
  }

  measure: num_sales_qualified_mtd {
    label: "# SQO MtD"
    description: "Count of Sales Qualified Opportunities - Month to Date"
    group_label: "Opportunity Conversions"
    type: sum
    sql:
      case
        when {% parameter date_approach %} = 'cohort' then ${TABLE}."SALES_QUALIFIED" * ${opportunity_multiplier} * ${cohort_sqo_flag}
        else ${TABLE}."SALES_QUALIFIED" * ${opportunity_multiplier}
      end ;;
    value_format_name: decimal_1
    filters: [mtd_sqo_flag: "yes"]
    drill_fields: [drill_set*]
  }

  measure: num_closed_won_mtd {
    label: "# Closed Won MtD"
    description: "Count of Closed Won Opportunities - Month to Date"
    group_label: "Opportunity Conversions"
    type: sum
    sql:
    case
      when {% parameter date_approach %} = 'cohort' then ${TABLE}."CLOSED_WON" * ${opportunity_multiplier} * ${cohort_closed_flag}
      else ${TABLE}."CLOSED_WON" * ${opportunity_multiplier}
    end ;;
    value_format_name: decimal_1
    filters: [mtd_closed_won_flag: "yes"]
    drill_fields: [drill_set*]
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
    drill_fields: [drill_set*]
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
    drill_fields: [drill_set*]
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
    drill_fields: [drill_set*]
  }

  measure: d_num_demo_occurred {
    label: "# D Demo Occurred"
    type: number
    description: "Dynamic Count of Demos Occurred. This measure is updated by Period Component parameter."
    group_label: "Dynamic Measures"
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_demo_occurred_mtd}
      {% else %}
        ${num_demo_occurred}
      {% endif %};;
    value_format_name: decimal_1
    drill_fields: [drill_set*]
  }

  measure: d_num_opp_created {
    label: "# D Opp Created"
    type: number
    description: "Dynamic count of opportunities created. This measure is updated by Period Component parameter."
    group_label: "Dynamic Measures"
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_opp_created_mtd}
      {% else %}
        ${num_opp_created}
      {% endif %};;
    value_format_name: decimal_1
    drill_fields: [drill_set*]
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
    drill_fields: [drill_set*]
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
    drill_fields: [drill_set*]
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

  measure: mql_to_demo_occurred {
    label: "% MQL to Demo Occurred"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_demo_occurred} / nullif(${d_num_marketing_qualified}, 0) ;;
    value_format_name: percent_2
  }

  measure: swl_to_demo_occurred {
    label: "% SWL to Demo Occurred"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_demo_occurred} / nullif(${d_num_sales_working}, 0) ;;
    value_format_name: percent_2
  }

  measure: demo_occurred_to_sqo {
    label: "% Demo Occurred to SQO"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_sales_qualified} / nullif(${d_num_demo_occurred}, 0) ;;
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

  measure: demo_occurred_to_closed_won {
    label: "% Demo Occurred to Closed Won"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_closed_won} / nullif(${d_num_demo_occurred}, 0) ;;
    value_format_name: percent_2
  }

  ##############
  #--AVERAGES--#
  ##############

  measure: prospect_to_mql_day_diff {
    group_label: "Averages"
    label: "Prospect to MQL day diff"
    description: "Average Number of days between Prospect Created Date and Marketing Qualified Date. Only prospects that are created and mql'ed in the same month are taken into consideration."
    type: average
    value_format_name: decimal_1
    sql: DATEDIFF(day, ${prospect_created_date}, ${marketing_qualified_date}) ;;
    filters: [cohort_mql_flag: "1"]
  }

  measure: mql_to_swl_day_diff {
    group_label: "Averages"
    label: "MQL to SWL day diff"
    description: "Average Number of days between Marketing Qualified Date and Sales Working Date. Only prospects that are mql'ed and swl'ed in the same month are taken into consideration."
    type: average
    value_format_name: decimal_1
    sql: DATEDIFF(day, ${marketing_qualified_date}, ${sales_working_date}) ;;
    filters: [cohort_swl_flag: "1"]
  }

  measure: swl_to_demo_day_diff {
    group_label: "Averages"
    label: "SWL to First Demo day diff"
    description: "Average Number of days between Sales Working Date and First Demo Date. Only prospects that are swl'ed and had demo in the same month are taken into consideration."
    type: average
    value_format_name: decimal_1
    sql: DATEDIFF(day, ${sales_working_date}, ${demo_occurred_date}) ;;
    filters: [cohort_demo_occurred_flag: "1"]
  }

  measure: demo_to_sqo_day_diff {
    group_label: "Averages"
    label: "First Demo to SQO day diff"
    description: "Average Number of days between First Demo Date and Sales Qualified Opp Date. Only prospects that had demo and sqo'ed in the same month are taken into consideration."
    type: average
    value_format_name: decimal_1
    sql: DATEDIFF(day, ${demo_occurred_date}, ${sales_qualified_date}) ;;
    filters: [cohort_sqo_flag: "1"]
  }

  measure: sqo_to_closed_day_diff {
    group_label: "Averages"
    label: "SQL to Opp Closed day diff"
    description: "Average Number of days between Sales Qualified Opportunity Date and Opp Closed Date. Only prospects that are sqo'ed and closed in the same month are taken into consideration."
    type: average
    value_format_name: decimal_1
    sql: DATEDIFF(day, ${sales_qualified_date}, ${opportunity_close_date}) ;;
    filters: [cohort_closed_flag: "1"]
  }

  measure: prospect_to_swl_day_diff {
    group_label: "Averages"
    label: "Prospect to SWL day diff"
    description: "Average Number of days between Prospect Created Date and Sales Working Date. Only prospects that are created and swl'ed in the same month are taken into consideration."
    type: average
    value_format_name: decimal_1
    sql: DATEDIFF(day, ${prospect_created_date}, ${sales_working_date}) ;;
    filters: [cohort_swl_flag: "1"]
  }

  measure: prospect_to_sqo_day_diff {
    group_label: "Averages"
    label: "Prospect to SQO day diff"
    description: "Average Number of days between Prospect Created Date and Sales Qualified Opp Date. Only prospects that are created and sqo'ed in the same month are taken into consideration."
    type: average
    value_format_name: decimal_1
    sql: DATEDIFF(day, ${prospect_created_date}, ${sales_qualified_date}) ;;
    filters: [cohort_sqo_flag: "1"]
  }

  measure: mql_to_sqo_day_diff {
    group_label: "Averages"
    label: "MQL to SQO day diff"
    description: "Average Number of days between Marketing Qualified Date and Sales Qualified Opp Date. Only prospects that are mql'ed and sqo'ed in the same month are taken into consideration."
    type: average
    value_format_name: decimal_1
    sql: DATEDIFF(day, ${marketing_qualified_date}, ${sales_qualified_date}) ;;
    filters: [cohort_sqo_flag: "1"]
  }

  measure: swl_to_sqo_day_diff {
    group_label: "Averages"
    label: "SWL to SQO day diff"
    description: "Average Number of days between Sales Working Date and Sales Qualified Opp Date. Only prospects that are swl'ed and sqo'ed in the same month are taken into consideration."
    type: average
    value_format_name: decimal_1
    sql: DATEDIFF(day, ${sales_working_date}, ${sales_qualified_date}) ;;
    filters: [cohort_sqo_flag: "1"]
  }
}
