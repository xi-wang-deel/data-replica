view: lifecycle_marketing_performance_product_daily {
  sql_table_name:
  -- if dev -- dev_analytics.marketing.lifecycle_marketing_performance_product_daily
  -- if prod -- analytics.marketing.lifecycle_marketing_performance_product_daily
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NILAY TURMEN' ;;
## Created date:30/12/24;;
## Updated date:30/12/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

  dimension_group: reporting {
    type: time
    timeframes: [date, day_of_month, week, month, quarter, year, raw]
    convert_tz: no
    datatype: date
    sql: ${TABLE}.reporting_date ;;
    description: "Date the traffic was accrued, or SQO date for oportunity conversion metrics"
  }

  dimension: funnel_stage {
    type: string
    sql: ${TABLE}.funnel_stage ;;
    description: "Lifecycle stage the campaign is targeting, e.g. 'awareness'"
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

  dimension: marketing_program {
    type: string
    sql: ${TABLE}.marketing_program ;;
    description: "Marketing program the campaign belongs to"
  }

  dimension: marketing_team {
    type: string
    sql: ${TABLE}.marketing_team ;;
    description: "Marketing team responsible for the campaign's budget"
  }

  dimension: traffic_source {
    type: string
    sql: ${TABLE}.traffic_source ;;
    description: "Source / provider generating the traffic, e.g. Google"
  }

  dimension: campaign_join_key {
    hidden: yes
    type: string
    sql: ${TABLE}.campaign_join_key ;;
    description: "Join key to Marketing Campaigns"
  }

  dimension: opportunity_type_gtm {
    type: string
    sql: ${TABLE}.opportunity_type_gtm ;;
    description: "Opportunity type e.g cross-sell, expansion etc"
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}.country_code ;;
    description: "ISO country code 2 from traffic in platforms and account in Salesforce."
  }

  dimension: sub_region {
    type: string
    sql: ${TABLE}.sub_region ;;
    description: "Sub-region based on Opportunity Owner, Account Owner, or Campaign, depending on the relevant metric."
  }

  dimension: region {
    type: string
    sql: ${TABLE}.region ;;
    description: "Region based on Opportunity Owner, Account Owner, or Campaign, depending on the relevant metric."
  }

  dimension: segment {
    type: string
    sql: ${TABLE}.segment ;;
    description: "Segment based on Opportunity Owner, Account Owner, or Campaign, depending on the relevant metric."
  }

  dimension: business_unit {
    type: string
    sql: ${TABLE}.business_unit ;;
    description: "Business unit associated with the opportunity's products"
  }

  dimension: primary_product_code {
    type: string
    sql: ${TABLE}.primary_product_code ;;
    description: " The main product identifier derived from the line items associated with opportunity."
  }

  measure: month_multiplier {
    type: min
    sql: case when date_trunc('month', current_date) = date_trunc('month', ${reporting_raw}) then 1 else (extract(day from current_date) - 1) / 30.5 end ;;
    description: "Helper to compare the performance of current month with others based on how many days in the current month has passed"
  }

##################
#---MEASURES---#
##################

  measure: emails_sent {
    type: sum
    group_label: "Email Metrics"
    label: "# Emails Sent"
    sql: ${TABLE}.emails_sent ;;
    description: "The total number of marketing emails sent in the campaign."
    value_format_name: decimal_0
  }

  measure: emails_opened {
    type: sum
    group_label: "Email Metrics"
    label: "# Emails Opened"
    sql: ${TABLE}.emails_opened ;;
    description: "The number of marketing emails opened by recipients."
    value_format_name: decimal_0
  }

  measure: emails_clicked {
    type: sum
    group_label: "Email Metrics"
    label: "# Emails Clicked"
    sql: ${TABLE}.emails_clicked ;;
    description: "The number of recipients who clicked on links within the marketing email."
    value_format_name: decimal_0
  }

  measure: emails_delivered {
    type: sum
    group_label: "Email Metrics"
    label: "# Emails Delivered"
    sql: ${TABLE}.emails_delivered ;;
    description: "The total number of marketing emails successfully delivered to recipients."
    value_format_name: decimal_0
  }

  measure: emails_unsubscribed {
    type: sum
    group_label: "Email Metrics"
    label: "# Emails Unsubscribed"
    sql: ${TABLE}.emails_unsubscribed ;;
    description: "The number of recipients who unsubscribed after receiving the marketing email."
    value_format_name: decimal_0
  }

  measure: banners_sent {
    type: sum
    group_label: "Banner Metrics"
    label: "# Banners Sent"
    sql: ${TABLE}.banners_sent ;;
    description: "The total number of banners sent during the campaign."
    value_format_name: decimal_0
  }

  measure: banners_clicked {
    type: sum
    group_label: "Banner Metrics"
    label: "# Banners Clicked"
    sql: ${TABLE}.banners_clicked ;;
    description: "The total number of banners clicked during the campaign."
    value_format_name: decimal_0
  }

  measure: banners_unsubscribed {
    type: sum
    group_label: "Banner Metrics"
    label: "# Banners Unsubscribed"
    sql: ${TABLE}.banners_unsubscribed ;;
    description: "The total number of unsubscribes attributed to banners in the campaign."
    value_format_name: decimal_0
  }

  measure: banners_viewed {
    type: sum
    group_label: "Banner Metrics"
    label: "# Banners Viewed"
    sql: ${TABLE}.banners_viewed ;;
    description: "The total number of banners viewed during the campaign."
    value_format_name: decimal_0
  }

  measure: opportunities_won_non_additive {
    hidden: yes
    type: sum
    group_label: "Conversions"
    label: "# Opportunities Won "
    sql: ${TABLE}.opportunities_won ;;
    description: "The number of non-new logo opportunities that have been won."
    value_format_name: decimal_1
  }

  measure: opportunities_won_marketing_direct_non_additive {
    hidden: yes
    type: sum
    group_label: "Conversions"
    label: "# Opportunities Won - Marketing Direct"
    sql: ${TABLE}.opportunities_won_marketing_direct ;;
    description: "The number of non-new logo opportunities qualified through direct marketing, that have been won."
    value_format_name: decimal_1
  }

  measure: opportunities_sales_qualified_non_additive {
    hidden: yes
    type: sum
    group_label: "Conversions"
    label: "# SQO"
    sql: ${TABLE}.opportunities_sales_qualified ;;
    description: "The number of non-new logo opportunities stamped with sales qualified date."
    value_format_name: decimal_1
  }

  measure: opportunities_sales_qualified_marketing_direct_non_additive {
    hidden: yes
    type: sum
    group_label: "Conversions"
    label: "# SQO - Marketing Direct"
    sql: ${TABLE}.opportunities_sales_qualified_marketing_direct ;;
    description: "The number of non-new logo opportunities qualified through direct marketing and stamped with sales qualified date."
    value_format_name: decimal_1
  }

  measure: pipeline_mrr {
    type: sum
    group_label: "MRR / ARR"
    label: "$ MRR"
    sql: ${TABLE}.pipeline_mrr_marketing_direct ;;
    description: "MRR [$] of non-new logo SQOs."
    value_format_name: usd_0
  }

  measure: pipeline_mrr_marketing_direct {
    type: sum
    group_label: "MRR / ARR"
    label: "$ MRR - Marketing Direct"
    sql: ${TABLE}.pipeline_mrr_marketing_direct ;;
    description: "MRR [$] of non-new logo SQOs qualified through direct marketing."
    value_format_name: usd_0
  }

  measure: estimated_arr_forecast {
    type: sum
    group_label: "MRR / ARR"
    label: "$ Est. ARR"
    sql: ${TABLE}.estimated_arr_forecast_marketing_direct ;;
    description: "Estimated ARR [$] forecast of non-new logo SQOs based on the win rate from the last 30 days."
    value_format_name: usd_0
  }

  measure: estimated_arr_forecast_marketing_direct {
    type: sum
    group_label: "MRR / ARR"
    label: "$ Est. ARR: Marketing Direct"
    sql: ${TABLE}.estimated_arr_forecast_marketing_direct ;;
    description: "Estimated ARR [$] forecast of non-new logo SQOs qualified through direct marketing, based on the win rate from the last 30 days."
    value_format_name: usd_0
  }

  measure: prospects_non_additive {
    hidden: yes
    type: sum
    group_label: "Conversions"
    label: "# Prospect"
    sql: ${TABLE}.prospects_sales_ready ;;
    description: "The number of existing business contacts"
    value_format_name: decimal_1
  }

  measure: prospects_sales_ready_non_additive {
    hidden: yes
    type: sum
    group_label: "Conversions"
    label: "# SRL"
    sql: ${TABLE}.prospects_sales_ready ;;
    description: "The number of existing business contacts that have been stamped as sales ready leads"
    value_format_name: decimal_1
  }

  measure: prospects_demo_occured_non_additive {
    hidden: yes
    type: sum
    group_label: "Conversions"
    label: "# Demos"
    sql: ${TABLE}.prospects_demo_occurred ;;
    description: "The number of existing business contacts for which a demo has occured."
    value_format_name: decimal_1
  }

}
