view: rpt_paid_marketing_abm_performance {
  sql_table_name:
    -- if dev -- dev_analytics.rpt_marketing.rpt_paid_marketing_abm_performance
    -- if prod -- analytics.rpt_marketing.rpt_paid_marketing_abm_performance
    ;;

  dimension_group: reporting {
    type: time
    group_label: "Date: Reporting"
    timeframes: [raw,date,week,month,quarter,year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}.reporting_date ;;
  }

  dimension: unique_key {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
  }

  dimension: marketing_program {
    group_label: "Campaign Identifiers"
    type: string
    sql: ${TABLE}.marketing_program ;;
  }

  dimension: traffic_source {
    group_label: "Campaign Identifiers"
    type: string
    sql: ${TABLE}.traffic_source ;;
  }

  dimension: campaign_join_key {
    group_label: "Campaign Identifiers"
    label: "Campaign Name"
    type: string
    sql: ${TABLE}.campaign_join_key ;;
  }

  dimension: company_name {
    group_label: "Account Details"
    hidden: yes
    type: string
    sql: ${TABLE}.account_name ;;
  }

  dimension: account_company_size_segment {
    group_label: "Account Details"
    label: "Account: Company Size Segment"
    type: string
    sql: ${salesforce_accounts.account_company_size_segment} ;;
  }

  dimension: salesforce_users_name {
    group_label: "Account Details"
    label: "Account: AE Name"
    type: string
    sql: ${salesforce_users.name} ;;
  }

  dimension: salesforce_users_manager_name {
    group_label: "Account Details"
    label: "Account: Manager Name"
    type: string
    sql: ${salesforce_users.manager_name} ;;
  }

  dimension: salesforce_users_region {
    group_label: "Account Details"
    label: "Account: Region"
    type: string
    sql: ${salesforce_users.region} ;;
  }


  dimension: account_name_merged {
    group_label: "Account Details"
    label: "Account: Name"
    type: string
    sql: coalesce(${company_name}, ${rpt_d_abm_target_accounts.account_name}) ;;
  }

  dimension: is_paid_abm_account {
    hidden: yes
    type: yesno
    sql: ${rpt_d_abm_target_accounts.is_paid_abm_account} ;;
  }

  dimension: num_impressions_d {
    hidden: yes
    type: number
    sql: ${TABLE}."NUM_IMPRESSIONS" ;;
  }

  dimension: num_clicks_d {
    hidden: yes
    type: number
    sql: ${TABLE}."NUM_CLICKS" ;;
  }

  dimension: num_clicks_and_engagement_d {
    hidden: yes
    type: number
    sql: ${TABLE}."NUM_CLICKS" + ${TABLE}."NUM_ENGAGEMENTS" ;;
  }

  dimension: prospects_d {
    hidden: yes
    type: number
    sql: ${TABLE}.prospects ;;
  }

  dimension: prospects_demo_occurred_d {
    hidden: yes
    type: number
    sql: ${TABLE}.prospects_demo_occurred ;;
  }

  dimension: opportunities_sales_qualified_d {
    hidden: yes
    type: number
    sql: ${TABLE}.opportunities_sales_qualified ;;
  }

  ################
  #---MEASURES---#
  ################

  measure: num_impressions {
    group_label: "Platform Metrics"
    description: "Impressions per keyword"
    type: sum
    sql: ${TABLE}."NUM_IMPRESSIONS" ;;
  }

  measure: num_clicks {
    group_label: "Platform Metrics"
    description: "Clicks per keyword"
    type: sum
    sql: ${TABLE}."NUM_CLICKS" ;;
    drill_fields: []
  }

  measure: num_engagements {
    group_label: "Platform Metrics"
    description: "Engagements per keyword"
    type: sum
    sql: ${TABLE}."NUM_ENGAGEMENTS" ;;
    drill_fields: []
  }

  measure: cost {
    group_label: "Platform Metrics"
    description: "Total cost [$]"
    label: "Cost [$]"
    type: sum
    sql: ${TABLE}."COST" ;;
    value_format_name: usd_0
  }

  measure: prospects {
    group_label: "Conversion KPIs"
    label: "# Prospects"
    type: sum
    sql: ${TABLE}.prospects;;
    value_format_name: decimal_1
  }

  measure: prospects_demo_occurred {
    group_label: "Conversion KPIs"
    label: "# Demos"
    type: sum
    sql: ${TABLE}.prospects_demo_occurred;;
    value_format_name: decimal_1
  }

  measure: prospects_sales_ready {
    group_label: "Conversion KPIs"
    label: "# Sales Ready"
    type: sum
    sql: ${TABLE}.prospects_sales_ready;;
    value_format_name: decimal_1
  }

  measure: prospects_sales_working {
    group_label: "Conversion KPIs"
    label: "# Sales Working"
    type: sum
    sql: ${TABLE}.prospects_sales_working;;
    value_format_name: decimal_1
  }

  measure: opportunities_closed_won {
    group_label: "Conversion KPIs"
    label: "# Closed Won"
    type: sum
    sql: ${TABLE}.opportunities_closed_won;;
    value_format_name: decimal_1
  }

  measure: opportunities_sales_qualified {
    group_label: "Conversion KPIs"
    label: "# SQOs"
    type: sum
    sql: ${TABLE}.opportunities_sales_qualified;;
    value_format_name: decimal_1
  }

  measure: pipeline_mrr {
    group_label: "Conversion KPIs"
    description: "MRR [$]"
    label: "MRR [$]"
    type: sum
    sql: ${TABLE}.pipeline_mrr ;;
    value_format_name: usd_0
  }

  measure: pipeline_arr {
    group_label: "Conversion KPIs"
    description: "ARR [$]"
    label: "ARR [$]"
    type: sum
    sql: ${TABLE}.pipeline_mrr * 12 ;;
    value_format_name: usd_0
  }

  measure: estimated_arr_forecast {
    group_label: "Conversion KPIs"
    description: "Forecasted ARR [$]"
    label: "Estimated ARR [$]"
    type: sum
    sql: ${TABLE}.estimated_arr_forecast ;;
    value_format_name: usd_0
  }

  measure: ctr {
    group_label: "Platform Metrics"
    description: "Clicks / Impressions"
    label: "CTR [%]"
    type: number
    sql: ${num_clicks} / nullif(${num_impressions},0);;
    value_format_name: percent_1
  }

  measure: cpc {
    group_label: "Platform Metrics"
    description: "Cost [$] / Clicks"
    label: "CPC [$]"
    type: number
    sql: ${cost} / nullif(${num_clicks},0);;
    value_format_name: usd
  }

  measure: cpm {
    group_label: "Platform Metrics"
    description: "Cost [$] per thousand impressions"
    label: "CPM [$]"
    type: number
    sql: (${cost} / nullif(${num_impressions},0)*1000);;
    value_format_name: usd
  }

  measure: number_of_accounts {
    group_label: "Account Level KPIs"
    label: "Accounts"
    type: count_distinct
    sql: ${account_name_merged} ;;
  }

  measure: number_of_target_accounts {
    group_label: "Account Level KPIs"
    label: "Target Accounts"
    type: count_distinct
    sql: ${account_name_merged} ;;
    filters: [is_paid_abm_account: "yes"]
    value_format_name: decimal_0
  }

  measure: number_of_accounts_with_impression {
    group_label: "Account Level KPIs"
    label: "Accounts: w. Impression"
    type: count_distinct
    sql: ${account_name_merged} ;;
    filters: [num_impressions_d: ">0"]
    value_format_name: decimal_0
  }

  measure: number_of_accounts_with_click {
    group_label: "Account Level KPIs"
    label: "Accounts: w. Click"
    type: count_distinct
    sql: ${account_name_merged} ;;
    filters: [num_clicks_d: ">0"]
    value_format_name: decimal_0
  }

  measure: number_of_accounts_with_click_or_engagement {
    group_label: "Account Level KPIs"
    label: "Accounts: Engaged"
    type: count_distinct
    sql: ${account_name_merged} ;;
    filters: [num_clicks_and_engagement_d: ">0"]
    value_format_name: decimal_0
  }

  measure: number_of_accounts_with_prospect {
    group_label: "Account Level KPIs"
    label: "Accounts: w. Prospect"
    type: count_distinct
    sql: ${account_name_merged} ;;
    filters: [prospects_d: ">0"]
    value_format_name: decimal_0
  }

  measure: number_of_accounts_with_demo {
    group_label: "Account Level KPIs"
    label: "Accounts: w. Demo"
    type: count_distinct
    sql: ${account_name_merged} ;;
    filters: [prospects_demo_occurred_d:">0"]
    value_format_name: decimal_0
  }

  measure: number_of_accounts_with_sqo {
    group_label: "Account Level KPIs"
    label: "Accounts: w. SQO"
    type: count_distinct
    sql: ${account_name_merged} ;;
    filters: [opportunities_sales_qualified_d: ">0"]
    value_format_name: decimal_0
  }

  measure: pct_of_accounts_with_impression {
    group_label: "Account Level KPIs"
    label: "Accounts: w. Impression [%]"
    type: number
    sql: ${number_of_accounts_with_impression} / ${number_of_accounts};;
    value_format_name: percent_1
  }

  measure: pct_of_accounts_with_click {
    group_label: "Account Level KPIs"
    label: "Accounts: w. Click [%]"
    type: number
    sql: ${number_of_accounts_with_click} / ${number_of_accounts};;
    value_format_name: percent_1
  }

  measure: pct_of_accounts_with_prospect {
    group_label: "Account Level KPIs"
    label: "Accounts: w. Prospect [%]"
    type: number
    sql: ${number_of_accounts_with_prospect} / ${number_of_accounts};;
    value_format_name: percent_1
  }

  measure: pct_of_accounts_with_demo {
    group_label: "Account Level KPIs"
    label: "Accounts: w. Demo [%]"
    type: number
    sql: ${number_of_accounts_with_demo} / ${number_of_accounts};;
    value_format_name: percent_2
  }

  measure: pct_of_accounts_with_sqo {
    group_label: "Account Level KPIs"
    label: "Accounts: w. SQO [%]"
    type: number
    sql: ${number_of_accounts_with_sqo} / ${number_of_accounts};;
    value_format_name: percent_2
  }
}
