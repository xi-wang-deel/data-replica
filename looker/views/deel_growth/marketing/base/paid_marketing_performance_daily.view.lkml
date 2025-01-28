view: paid_marketing_performance_daily {
  sql_table_name:
   -- if dev -- dev_analytics.marketing.paid_marketing_performance_daily
   -- if prod -- analytics.marketing.paid_marketing_performance_daily
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PETTER_PREMBERG' ;;
## Created date:01/27/25;;
## Updated date:01/27/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    hidden: yes
    sql: ${TABLE}.unique_key ;;
    description: "Surrogate key of touched_date, funnel_stage, marketing_program, traffic_source, country, campaign_join_key, ad_name"
  }

  dimension_group: reporting_date {
    type: time
    timeframes: [date, week, month, quarter, day_of_week, day_of_month]
    sql: ${TABLE}.reporting_date ;;
    description: "The time the user was influenced by the campaign in question"
  }

  dimension: funnel_stage {
    type: string
    sql: ${TABLE}.funnel_stage ;;
    description: "Lifecycle stage the campaign is targeting, e.g. 'awareness', 'conversion'"
  }

  dimension: marketing_program {
    type: string
    sql: ${TABLE}.marketing_program ;;
    description: "The program the marketing campaign belongs to, see https://docs.google.com/spreadsheets/d/1h0k6xhrMPNZnaJ1224e5o0F6zC1OnvtUlVo7Efidl3w/edit?gid=1488863523#gid=1488863523"
  }

  dimension: traffic_source {
    type: string
    sql: ${TABLE}.traffic_source ;;
    description: "UTM source for the traffic based on ad URL"
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}.country_code ;;
    description: "The ISO alpha-2 country code of the account"
  }

  dimension: campaign_join_key {
    hidden: yes
    type: string
    sql: ${TABLE}.campaign_join_key ;;
    description: "The field used to join different traffic sources to marketing_campaigns. This will match the entity sent as utm_campaign
    for each networks, either the name or ID of the campaign"
  }

  dimension: ad_name {
    hidden: yes
    type: string
    sql: ${TABLE}.ad_name ;;
    description: "The name of the ads used to identify and join. This corresponds to the entity sent as `utm_content` across networks.     "
  }

  measure: impressions {
    type: sum
    label: "# Impressions"
    sql: ${TABLE}.impressions ;;
    description: "Number of impressions based on the ad network traffic is from"
    value_format_name: decimal_0
  }

  measure: clicks {
    type: sum
    label: "# Clicks"
    sql: ${TABLE}.clicks ;;
    description: "Number of clicks based on the ad network traffic is from"
    value_format_name: decimal_0
  }

  measure: cost {
    type: sum
    label: "$ Cost"
    sql: ${TABLE}.cost ;;
    description: "The cost of paid advertising, based on the platform's API"
    value_format_name: usd_0
  }

  measure: platform_engagements {
    type: sum
    label: "# Platform Engagements"
    sql: ${TABLE}.platform_engagements ;;
    description: "Number of engagements based on the ad network traffic is from"
    value_format_name: decimal_0
  }

  measure: platform_form_submissions {
    type: sum
    label: "# Platform Form Submissions"
    sql: ${TABLE}.platform_form_submissions ;;
    description: "Number of form submissions based on the ad network traffic is from"
    value_format_name: decimal_0
  }

  measure: platform_calculate_conversions {
    type: sum
    label: "# Platform Calculate Conversions"
    sql: ${TABLE}.platform_calculate_conversions ;;
    description: "Number of conversions based on the ad network traffic is from (note - separate from conversions tracked internally based on Salesforce / Hubspot data)"
    value_format_name: decimal_0
  }

  measure: platform_video_views {
    type: sum
    label: "# Platform Video Views"
    sql: ${TABLE}.platform_video_views ;;
    description: "Number of video views based on the ad network traffic is from"
    value_format_name: decimal_0
  }

  measure: platform_video_views_75 {
    type: sum
    label: "# Platform Video Views - 75% Viewed"
    sql: ${TABLE}.platform_video_views_75 ;;
    description: "Number of video views where the user watched at least 75% of the ad, based on the ad network traffic is from"
    value_format_name: decimal_0
  }

  measure: prospects {
    type: sum
    label: "# Prospects"
    sql: ${TABLE}.prospects ;;
    description: "Number of prospects created"
    value_format_name: decimal_1
  }

  measure: prospects_sales_ready {
    type: sum
    label: "# SRL"
    sql: ${TABLE}.prospects_sales_ready ;;
    description: "Number of prospects reaching a Sales Ready stage"
    value_format_name: decimal_1
  }

  measure: prospects_sales_working {
    type: sum
    label: "# SWL"
    sql: ${TABLE}.prospects_sales_working ;;
    description: "Number of prospects our Sales team starts working on"
    value_format_name: decimal_1
  }

  measure: prospects_demo_occurred {
    type: sum
    label: "# Demo Occurred"
    sql: ${TABLE}.prospects_demo_occurred ;;
    description: "Number of prospects having a demo with our sales team"
    value_format_name: decimal_1
  }

  measure: opportunities_sales_qualified {
    type: sum
    label: "# SQO"
    sql: ${TABLE}.opportunities_sales_qualified ;;
    description: "Number of opportunities being qualified by our sales teams"
    value_format_name: decimal_1
  }

  measure: opportunities_closed_won {
    type: sum
    label: "# CW"
    sql: ${TABLE}.opportunities_closed_won ;;
    description: "Number of closed won opportunities"
    value_format_name: decimal_1
  }

  measure: pipeline_mrr {
    type: sum
    label: "$ Pipeline MRR"
    sql: ${TABLE}.pipeline_mrr ;;
    description: "Total $ pipeline generated"
    value_format_name: usd_0
  }

  measure: estimated_arr_forecast {
    type: sum
    label: "$ Estimated ARR CW"
    sql: ${TABLE}.estimated_arr_forecast ;;
    description: "Estimated Closed Won ARR based on pipeline and probability to close"
    value_format_name: usd_0
  }

  measure: estimated_roi {
    type: number
    label: "% Estimated ROI"
    sql: ${estimated_arr_forecast} / nullif(${cost}, 0) ;;
    description: "Estimated Closed Won ARR / Cost"
    value_format_name: percent_0
  }

  measure: cost_per_sqo {
    type: number
    label: "$ Cost per SQO"
    sql: ${cost} / nullif(${opportunities_sales_qualified}, 0) ;;
    description: "Estimated Closed Won ARR / Cost"
    value_format_name: percent_0
  }

#}

}
