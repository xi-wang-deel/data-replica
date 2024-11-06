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
    timeframes: [date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."REPORT_DATE" ;;
  }

  dimension: marketing_program {
    type: string
    sql: ${TABLE}."MARKETING_PROGRAM" ;;
  }

  dimension: date_campaign_country_product_id {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}."DATE_CAMPAIGN_COUNTRY_PRODUCT_ID" ;;
  }

  dimension: marketing_team {
    type: string
    sql: ${TABLE}."MARKETING_TEAM" ;;
  }

  dimension: utm_campaign {
    type: string
    sql: ${TABLE}."UTM_CAMPAIGN" ;;
  }

  dimension: iso_country_code_2 {
    type: string
    label: "Country Code"
    sql: ${TABLE}."ISO_COUNTRY_CODE_2" ;;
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

  dimension: primary_product_code {
    type: string
    sql: ${TABLE}."PRIMARY_PRODUCT_CODE" ;;
    description: " The main product identifier derived from the line items associated with opportunity."
  }

##################
#---MEASURES---#
##################

  measure: cost {
    type: sum
    sql: ${TABLE}."COST" ;;
    description: "The total amount spent"
    value_format_name: decimal_1
  }

  measure: num_attendees {
    type: sum
    label: "# Attendees"
    sql: ${TABLE}."NUM_ATTENDEES" ;;
    description: "The number of event attendees."
    value_format_name: decimal_1
  }

  measure: num_clicks {
    type: sum
    label: "# Clicks"
    sql: ${TABLE}."NUM_CLICKS" ;;
    description: "The total number of clicks."
    value_format_name: decimal_1
  }

  measure: num_events {
    type: sum
    label: "# Events"
    sql: ${TABLE}."NUM_EVENTS" ;;
    description: "The number of unique events."
    value_format_name: decimal_1
  }
  measure: num_impressions {
    type: sum
    label: "# Impressions"
    sql: ${TABLE}."NUM_IMPRESSIONS" ;;
    description: "The total number of impressions."
    value_format_name: decimal_1
  }

  measure: num_closed_won_non_additive {
    hidden: yes
    type: sum
    group_label: "Conversions"
    label: "# Opportunities Closed Won"
    sql: ${TABLE}."NUM_CLOSED_WON" ;;
    description: "The number of new logo opportunities that have closed as won."
    value_format_name: decimal_1
  }

  measure: num_marketing_direct_closed_won_non_additive {
    hidden: yes
    type: sum
    group_label: "Conversions"
    label: "# Opportunities Closed Won - Marketing Direct"
    sql: ${TABLE}."NUM_MARKETING_DIRECT_CLOSED_WON" ;;
    description: "The number of new logo opportunities qualified through direct marketing, that have closed as won."
    value_format_name: decimal_1
  }

  measure: num_marketing_influenced_closed_won_non_additive {
    hidden: yes
    type: sum
    group_label: "Conversions"
    label: "# Opportunities Closed Won - Marketing Influenced"
    sql: ${TABLE}."NUM_MARKETING_INFLUENCED_CLOSED_WON" ;;
    description: "The number of new logo opportunities qualified through marketing influence, that have closed as won."
    value_format_name: decimal_1
  }

  measure: num_sales_qualified_non_additive {
    hidden: yes
    type: sum
    group_label: "Conversions"
    label: "# SQO"
    sql: ${TABLE}."NUM_SALES_QUALIFIED" ;;
    description: "The number of new logo opportunities stamped with sales qualified date."
    value_format_name: decimal_1
  }

  measure: num_marketing_direct_sqo_non_additive {
    hidden: yes
    type: sum
    group_label: "Conversions"
    label: "# SQO - Marketing Direct"
    sql: ${TABLE}."NUM_MARKETING_DIRECT_SQO" ;;
    description: "The number of new logo opportunities qualified through direct marketing and stamped with sales qualified date."
    value_format_name: decimal_1
  }

  measure: num_marketing_influenced_sqo_non_additive {
    hidden: yes
    type: sum
    group_label: "Conversions"
    label: "# SQO - Marketing Influenced"
    sql: ${TABLE}."NUM_MARKETING_INFLUENCED_SQO" ;;
    description: "The number of new logo opportunities qualified through marketing influence and stamped with sales qualified date."
    value_format_name: decimal_1
  }

## ACCOUNT METRICS TBD ##
  # measure: num_sales_ready_accounts {
  #   type: sum
  #   group_label: "Conversions"
  #   label: "# Accounts Sales Ready"
  #   sql: ${TABLE}."NUM_SALES_READY_ACCOUNTS" ;;
  #   description: "The number of accounts with at least one sales ready contact."
  # }

  # measure: num_marketing_qualified_accounts {
  #   type: sum
  #   group_label: "Conversions"
  #   label: "# Accounts Marketing Qualified"
  #   sql: ${TABLE}."NUM_MARKETING_QUALIFIED_ACCOUNTS" ;;
  #   description: "The number of accounts with at least one marketing qualified contact."
  # }

  # measure: num_sales_working_accounts {
  #   type: sum
  #   group_label: "Conversions"
  #   label: "# Accounts Sales Working"
  #   sql: ${TABLE}."NUM_SALES_WORKING_ACCOUNTS" ;;
  #   description: "The number of accounts with at least one sales working contact."
  # }

  # measure: num_demo_occurred_accounts {
  #   type: sum
  #   group_label: "Conversions"
  #   label: "# Accounts Demo Occured"
  #   sql: ${TABLE}."NUM_DEMO_OCCURRED_ACCOUNTS" ;;
  #   description: "The number of accounts with at least one demo occurred contact."
  # }

  measure: pipeline_mrr_marketing_direct_sqo {
    type: sum
    group_label: "MRR / ARR"
    label: "$ MRR - Marketing Direct"
    sql: ${TABLE}."PIPELINE_MRR_MARKETING_DIRECT_SQO" ;;
    description: "MRR [$] of new logo SQOs qualified through direct marketing."
    value_format_name: usd
  }

  measure: pipeline_mrr_marketing_influenced_sqo{
    type: sum
    group_label: "MRR / ARR"
    label: "$ MRR - Marketing Inluenced "
    sql: ${TABLE}."PIPELINE_MRR_MARKETING_INFLUENCED_SQO" ;;
    description: "MRR [$] of new logo SQOs qualified through marketing influence."
    value_format_name: usd
  }

  measure: pipeline_mrr_sales_qualified {
    type: sum
    group_label: "MRR / ARR"
    label: "$ MRR"
    sql: ${TABLE}."PIPELINE_MRR_SALES_QUALIFIED" ;;
    description: "MRR [$] of new logo SQOs"
    value_format_name: usd
  }

  measure: estimated_arr_forecast_marketing_direct_sqo {
    type: sum
    group_label: "MRR / ARR"
    label: "$ Estimated ARR Forecast - Marketing Direct"
    sql: ${TABLE}."ESTIMATED_ARR_FORECAST_MARKETING_DIRECT_SQO" ;;
    description: "Estimated ARR [$] forecast of new logo SQOs qualified through direct marketing, based on the win rate from the last 30 days."
    value_format_name: usd
  }

  measure: estimated_arr_forecast_marketing_influenced_sqo {
    type: sum
    group_label: "MRR / ARR"
    label: "$ Estimated ARR Forecast - Marketing Influenced"
    sql: ${TABLE}."ESTIMATED_ARR_FORECAST_MARKETING_INFLUENCED_SQO" ;;
    description: "Estimated ARR [$] forecast of new logo SQOs qualified through marketing influence, based on the win rate from the last 30 days."
    value_format_name: usd
  }

  measure: estimated_arr_forecast_sales_qualified {
    type: sum
    group_label: "MRR / ARR"
    label: "$ Estimated ARR Forecast"
    sql: ${TABLE}."ESTIMATED_ARR_FORECAST_SALES_QUALIFIED" ;;
    description: "Estimated ARR [$] forecast of new logo SQOs, based on the win rate from the last 30 days."
    value_format_name: usd
  }

}
