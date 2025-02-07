view: acquisition_marketing_performance_product_daily {
  sql_table_name:
  -- if dev -- dev_analytics.marketing.acquisition_marketing_performance_product_daily
  -- if prod -- analytics.marketing.acquisition_marketing_performance_product_daily
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NILAY TURMEN' ;;
## Created date:04/11/24;;
## Updated date:04/11/24;;
## Description:'Model that integrates cost, click, and impression data from paid platform APIs with conversions attributed to acquisition marketing efforts.';;

#}

##################
#---DIMENSIONS---#
##################

  dimension_group: reporting {
    type: time
    timeframes: [date, day_of_month, week, month, quarter, year, raw]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."REPORTING_DATE" ;;
    description: "Date the traffic was accrued, or SQO date for oportunity conversion metrics"
  }

  measure: month_multiplier {
    type: min
    sql: case when date_trunc('month', current_date) = date_trunc('month', ${reporting_raw}) then 1 else (extract(day from current_date) - 1) / 30.5 end ;;
  }

  dimension: funnel_stage {
    type: string
    sql: ${TABLE}."FUNNEL_STAGE" ;;
    description: "Lifecycle stage the campaign is targeting, e.g. 'awareness', 'conversion'"
  }

  dimension: marketing_program {
    type: string
    sql: ${TABLE}."MARKETING_PROGRAM" ;;
    description: "Marketing program the campaign belongs to"
  }

  dimension: unique_key {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
  }

  dimension: unique_key_wo_product {
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key_wo_product ;;
  }

  dimension: marketing_team {
    type: string
    sql: ${TABLE}."MARKETING_TEAM" ;;
    description: "Marketing team responsible for the campaign's budget"
  }

  dimension: traffic_source {
    type: string
    sql: ${TABLE}.traffic_source ;;
    description: "Source / provider generating the traffic, e.g. Google"
  }

  dimension: campaign_join_key {
    type: string
    sql: ${TABLE}.campaign_join_key ;;
    description: "Join key to Marketing Campaigns"
  }

  dimension: ad_name {
    type: string
    sql: ${TABLE}.ad_name ;;
    description: "Ad the traffic came from"
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}.country_code ;;
    description: "ISO country code 2 from traffic in platforms and account in Salesforce."
  }

  dimension: segment {
    type: string
    sql: ${TABLE}."SEGMENT" ;;
    description: "Segment based on Opportunity Owner, Account Owner, or Campaign, depending on the relevant metric."
  }

  dimension: sub_region {
    type: string
    sql: ${TABLE}."SUB_REGION" ;;
    description: "Sub-region based on Opportunity Owner, Account Owner, or Campaign, depending on the relevant metric."
  }

  dimension: region {
    type: string
    sql: ${TABLE}."REGION" ;;
    description: "Region based on Opportunity Owner, Account Owner, or Campaign, depending on the relevant metric."
  }

  dimension: region_tier {
    label: "Region Tier"
    description: "This dimension combines region-tier values based on context: it uses prospect region-tier for cost by country breakdown provided paid channels and fallbacks on campaign region-tier for others."
    type: string
    sql: coalesce(${dim_country.region_tier}, ${tmp_marketing_campaigns.campaign_region_tier});;
  }

  dimension: business_unit {
    type: string
    sql: ${TABLE}.business_unit ;;
    description: "Business unit associated with the opportunity's products"
  }

  dimension: primary_product_code {
    type: string
    sql: ${TABLE}."PRIMARY_PRODUCT_CODE" ;;
    description: " The main product identifier derived from the line items associated with opportunity."
  }

  dimension: mtd_flag  {
    label: "Flag: Is Month To Date"
    type: yesno
    sql: date_part('day', current_timestamp) >= date_part('day', ${TABLE}.reporting_date)  ;;
  }

#parameters {
  parameter: period_component {
    group_label: "Parameters"
    description: "Selection of granularity of date from day to quarter"
    type: string
    allowed_value: {label: "Date" value: "Date"}
    allowed_value: {label: "Week" value: "Week"}
    allowed_value: {label: "Month" value: "Month"}
    allowed_value: {label: "Quarter" value: "Quarter"}
    default_value: "Date"
  }

  parameter: utm_component {
    group_label: "Parameters"
    description: "Selection of granularity of utm parameters"
    type: string
    allowed_value: {label: "Marketing Team" value: "marketing_team"}
    allowed_value: {label: "Marketing Program" value: "marketing_program"}
    allowed_value: {label: "Traffic Source" value: "traffic_source"}
  }

  parameter: geo_component {
    group_label: "Parameters"
    description: "Selection of geo breakdown"
    type: string
    allowed_value: {label: "Region" value: "region"}
    allowed_value: {label: "Sub Region" value: "sub_region"}
    allowed_value: {label: "Region Tier" value: "region_tier"}
    allowed_value: {label: "Country" value: "country"}
    default_value: "Region"
  }
#}

#dynamic_dimensions {
  dimension: d_report_date {
    group_label: "Dynamic Dimension"
    type: date
    description: "Dynamic report date. It will be updated with Period Component parameter."
    sql:
      case
        when {% parameter period_component %} = 'Date' then date_trunc(day, ${TABLE}."REPORTING_DATE")
        when {% parameter period_component %} = 'Week' then date_trunc(week, ${TABLE}."REPORTING_DATE")
        when {% parameter period_component %} = 'Month' then date_trunc(month, ${TABLE}."REPORTING_DATE")
        when {% parameter period_component %} = 'Quarter' then date_trunc(quarter, ${TABLE}."REPORTING_DATE")
      end ;;
  }

  dimension: dynamic_utm_component {
    group_label: "Dynamic Dimension"
    description: "Dynamic UTM grouping. It will be updated with UTM Component parameter (Marketing Program / Traffic Source)."
    sql:
      case
        when {% parameter utm_component %} = 'marketing_team' then ${marketing_team}
        when {% parameter utm_component %} = 'marketing_program' then ${marketing_program}
        when {% parameter utm_component %} = 'traffic_source' then ${traffic_source}
      end ;;
  }

  dimension: dynamic_geo_component {
    group_label: "Dynamic Dimension"
    description: "Dynamic Geo grouping. It will be updated with Geo Component parameter (Deel Region / Sub Region / Region Tier / Country)."
    sql:
      case
        when {% parameter geo_component %} = 'region' then ${region}
        when {% parameter geo_component %} = 'sub_region' then ${sub_region}
        when {% parameter geo_component %} = 'region_tier' then ${region_tier}
        when {% parameter geo_component %} = 'country' then ${dim_country.country}
      end ;;
  }
#}

##################
#---MEASURES---#
##################

  measure: cost {
    type: sum
    group_label: "Platform Metrics"
    label: "$ Cost"
    sql: ${TABLE}."COST" ;;
    description: "The total amount spent"
    value_format_name: usd_0
  }

  measure: attendees {
    type: sum
    group_label: "Platform Metrics"
    label: "# Attendees"
    sql: ${TABLE}.attendees ;;
    description: "The number of event attendees."
    value_format_name: decimal_0
  }

  measure: clicks {
    type: sum
    group_label: "Platform Metrics"
    label: "# Clicks"
    sql: ${TABLE}."CLICKS" ;;
    description: "The total number of clicks from ad platforms."
    value_format_name: decimal_0
  }

  measure: events {
    type: sum
    group_label: "Platform Metrics"
    label: "# Events"
    sql: ${TABLE}."EVENTS" ;;
    description: "The number of unique events."
    value_format_name: decimal_0
  }

  measure: impressions {
    type: sum
    group_label: "Platform Metrics"
    label: "# Impressions"
    sql: ${TABLE}."IMPRESSIONS" ;;
    description: "The total number of impressions from ad platforms."
    value_format_name: decimal_0
  }

  measure: platform_engagements {
    type: sum
    group_label: "Platform Metrics"
    label: "# Engagements"
    sql: ${TABLE}."PLATFORM_ENGAGEMENTS" ;;
    description: "The total number of engagements from ad platforms."
    value_format_name: decimal_0
  }

  measure: platform_calculate_conversions {
    type: sum
    group_label: "Platform Metrics"
    label: "# Platform Conversions"
    sql: ${TABLE}.platform_calculate_conversions ;;
    description: "The total number of conversions on ad platform like Calculate conversion, event registrations, form submissions."
    value_format_name: decimal_0
  }

  measure: platform_video_views {
    type: sum
    group_label: "Platform Metrics"
    label: "# Video Views"
    sql: ${TABLE}."PLATFORM_VIDEO_VIEWS";;
    description: "The total number of video views on ad platform."
    value_format_name: decimal_0
  }

  measure: platform_video_views_75 {
    type: sum
    group_label: "Platform Metrics"
    label: "# Video Views (75%)"
    sql: ${TABLE}."PLATFORM_VIDEO_VIEWS_75";;
    description: "The total number of video views - reaching 75% of video duration - on ad platform."
    value_format_name: decimal_0
  }

  measure: organic_keyword_clicks {
    type: sum
    group_label: "GSC Metrics"
    label: "# Organic Keyword Clicks"
    sql: ${TABLE}."ORGANIC_CLICKS" ;;
    description: "The total number of organic clicks on google organic search results."
    value_format_name: decimal_0
  }

  measure: organic_keyword_impressions {
    type: sum
    group_label: "GSC Metrics"
    label: "# Organic Keyword Impressions"
    sql: ${TABLE}."ORGANIC_IMPRESSIONS" ;;
    description: "The total number of organic impressions on google organic search results."
    value_format_name: decimal_0
  }

  measure: emails_sent {
    type: sum
    group_label: "Email Metrics"
    label: "# Emails Sent"
    sql: ${TABLE}."EMAILS_SENT" ;;
    description: "The total number of marketing emails sent in the campaign."
    value_format_name: decimal_0
  }

  measure: emails_opened {
    type: sum
    group_label: "Email Metrics"
    label: "# Emails Opened"
    sql: ${TABLE}."EMAILS_OPENED" ;;
    description: "The number of marketing emails opened by recipients."
    value_format_name: decimal_0
  }

  measure: emails_clicked {
    type: sum
    group_label: "Email Metrics"
    label: "# Emails Clicked"
    sql: ${TABLE}."EMAILS_CLICKED" ;;
    description: "The number of recipients who clicked on links within the marketing email."
    value_format_name: decimal_0
  }

  measure: emails_delivered {
    type: sum
    group_label: "Email Metrics"
    label: "# Emails Delivered"
    sql: ${TABLE}."EMAILS_DELIVERED" ;;
    description: "The total number of marketing emails successfully delivered to recipients."
    value_format_name: decimal_0
  }

  measure: emails_unsubscribed {
    type: sum
    group_label: "Email Metrics"
    label: "# Emails Unsubscribed"
    sql: ${TABLE}."EMAILS_UNSUBSCRIBED" ;;
    description: "The number of recipients who unsubscribed after receiving the marketing email."
    value_format_name: decimal_0
  }

  measure: downloads {
    type: sum
    group_label: "Platform Metrics"
    label: "# Downloads"
    sql: ${TABLE}."DOWNLOADS" ;;
    description: "The total count of gated asset downloads."
    value_format_name: decimal_0
  }

  measure: website_sessions_non_additive {
    type: sum
    hidden: yes
    group_label: "Platform Metrics"
    label: "# Sessions"
    sql: ${TABLE}.website_sessions ;;
    description: "The total number of website sessions."
    value_format_name: decimal_0
  }

  measure: user_sessions_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.user_sessions ;;
  }

  measure: demo_booked_sessions_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.demo_booked_sessions ;;
  }

  measure: call_booked_sessions_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.call_booked_sessions ;;
  }

  measure: resource_download_sessions_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.resource_download_sessions ;;
  }

  measure: opportunities_closed_won_marketing_direct_non_additive {
    hidden: yes
    type: sum
    group_label: "Conversions"
    label: "# Opportunities Closed Won - Marketing Direct"
    sql: ${TABLE}.opportunities_closed_won_marketing_direct ;;
    description: "The number of new logo opportunities qualified through direct marketing, that have closed as won."
    value_format_name: decimal_1
  }

  measure: opportunities_closed_won_non_additive {
    hidden: yes
    type: sum
    group_label: "Conversions"
    label: "# Opportunities Closed Won"
    sql: ${TABLE}.opportunities_closed_won ;;
    description: "The number of new logo opportunities qualified through marketing influence, that have closed as won."
    value_format_name: decimal_1
  }

  measure: opportunities_sales_qualified_marketing_direct_non_additive {
    hidden: yes
    type: sum
    group_label: "Conversions"
    label: "# SQO - Marketing Direct"
    sql: ${TABLE}.opportunities_sales_qualified_marketing_direct ;;
    description: "The number of new logo opportunities qualified through direct marketing and stamped with sales qualified date."
    value_format_name: decimal_1
  }

  measure: opportunities_sales_qualified_non_additive {
    hidden: yes
    type: sum
    group_label: "Conversions"
    label: "# SQO"
    sql: ${TABLE}.opportunities_sales_qualified ;;
    description: "The number of new logo opportunities qualified through marketing influence and stamped with sales qualified date."
    value_format_name: decimal_1
  }

  measure: pipeline_mrr_marketing_direct {
    type: sum
    group_label: "MRR / ARR"
    label: "$ MRR - Marketing Direct"
    sql: ${TABLE}.pipeline_mrr_marketing_direct ;;
    description: "MRR [$] of new logo SQOs qualified through direct marketing."
    value_format_name: usd_0
  }

  measure: pipeline_mrr {
    type: sum
    group_label: "MRR / ARR"
    label: "$ MRR"
    sql: ${TABLE}.pipeline_mrr ;;
    description: "MRR [$] of new logo SQOs qualified through marketing influence."
    value_format_name: usd_0
  }

  measure: estimated_arr_forecast_marketing_direct {
    type: sum
    group_label: "MRR / ARR"
    label: "$ Est. ARR: Marketing Direct"
    sql: ${TABLE}.estimated_arr_forecast_marketing_direct ;;
    description: "Estimated ARR [$] forecast of new logo SQOs qualified through direct marketing, based on the win rate from the last 30 days."
    value_format_name: usd_0
  }

  measure: estimated_arr_forecast {
    type: sum
    group_label: "MRR / ARR"
    label: "$ Est. ARR"
    sql: ${TABLE}.estimated_arr_forecast ;;
    description: "Estimated ARR [$] forecast of new logo SQOs qualified through marketing influence, based on the win rate from the last 30 days."
    value_format_name: usd_0
  }


  measure: prospects {
    type: sum
    group_label: "Conversions"
    label: "# Prospects"
    sql: ${TABLE}.prospects ;;
    description: "Total number of prospects."
    value_format_name: decimal_0
  }

  measure: prospects_sales_working {
    type: sum
    group_label: "Conversions"
    label: "# Prospects Sales Working"
    sql: ${TABLE}.prospects_sales_working ;;
    description: "The number of prospects stamped with sales working date."
    value_format_name: decimal_0
  }

  measure: prospects_demo_occurred {
    type: sum
    group_label: "Conversions"
    label: "# Prospects Demo Occured"
    sql: ${TABLE}.prospects_demo_occurred ;;
    description: "The number of prospects stamped with first demo date."
    value_format_name: decimal_0
  }

  measure: prospects_sales_ready {
    type: sum
    group_label: "Conversions"
    label: "# Prospects Sales Ready"
    sql: ${TABLE}.prospects_sales_ready ;;
    description: "The number of prospects stamped with sales ready date."
    value_format_name: decimal_0
  }
}
