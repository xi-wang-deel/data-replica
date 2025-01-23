view: rpt_paid_marketing_abm_performance {
  sql_table_name:
    -- if dev -- dev_analytics.rpt_marketing.rpt_paid_marketing_abm_performance
    -- if prod -- analytics.rpt_marketing.rpt_paid_marketing_abm_performance
    ;;

  dimension_group: traffic {
    type: time
    group_label: "Date: Traffic"
    timeframes: [raw,date,week,month,quarter,year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."TRAFFIC_DATE" ;;
  }

  dimension: utm_medium {
    group_label: "Campaign Identifiers | UTM Params"
    type: string
    sql: ${TABLE}."UTM_MEDIUM" ;;
  }

  dimension: utm_source {
    group_label: "Campaign Identifiers | UTM Params"
    type: string
    sql: ${TABLE}."UTM_SOURCE" ;;
  }

  dimension: utm_campaign {
    group_label: "Campaign Identifiers | UTM Params"
    type: string
    sql: ${TABLE}."UTM_CAMPAIGN" ;;
  }

  dimension: company_name {
    group_label: "Account Details"
    hidden: yes
    type: string
    sql: ${TABLE}."COMPANY_NAME" ;;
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

  dimension: num_touchpoints_d {
    hidden: yes
    type: number
    sql: ${TABLE}."NUM_TOUCHPOINTS" ;;
  }

  dimension: num_prospects_d {
    hidden: yes
    type: number
    sql: ${TABLE}."NUM_PROSPECTS" ;;
  }

  dimension: num_demo_occurred_d {
    hidden: yes
    type: number
    sql: ${TABLE}."NUM_DEMO_OCCURRED" ;;
  }

  dimension: num_sales_qualified_d {
    hidden: yes
    type: number
    sql: ${TABLE}."NUM_SALES_QUALIFIED" ;;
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

  measure: cost {
    group_label: "Platform Metrics"
    description: "Total cost [$]"
    label: "Cost [$]"
    type: sum
    sql: ${TABLE}."COST" ;;
    value_format_name: usd_0
  }

  measure: num_touchpoints {
    group_label: "Conversion KPIs"
    label: "Touchpoints"
    description: "Touchpoint is Website Session or Form Submission attributed to ABM campaign."
    type: sum
    sql: ${TABLE}."NUM_TOUCHPOINTS";;
    value_format_name: decimal_1
  }

  measure: num_prospects {
    group_label: "Conversion KPIs"
    description: "Prospects"
    type: sum
    sql: ${TABLE}."NUM_PROSPECTS";;
    value_format_name: decimal_1
  }

  measure: num_marketing_qualified {
    group_label: "Conversion KPIs"
    label: "MQL"
    type: sum
    sql: ${TABLE}."NUM_MARKETING_QUALIFIED";;
    value_format_name: decimal_1
  }

  measure: num_demo_occurred {
    group_label: "Conversion KPIs"
    label: "Demos"
    type: sum
    sql: ${TABLE}."NUM_DEMO_OCCURRED";;
    value_format_name: decimal_1
  }

  measure: num_closed_won {
    group_label: "Conversion KPIs"
    label: "Closed Won"
    type: sum
    sql: ${TABLE}."NUM_CLOSED_WON";;
    value_format_name: decimal_1
  }

  measure: num_sales_qualified {
    group_label: "Conversion KPIs"
    label: "SQOs"
    type: sum
    sql: ${TABLE}."NUM_SALES_QUALIFIED";;
    value_format_name: decimal_1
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

  measure: number_of_accounts_with_touchpoints {
    group_label: "Account Level KPIs"
    label: "Accounts: w. Touchpoint"
    type: count_distinct
    sql: ${account_name_merged} ;;
    filters: [num_touchpoints_d: ">0"]
    value_format_name: decimal_0
  }

  measure: number_of_accounts_with_prospect {
    group_label: "Account Level KPIs"
    label: "Accounts: w. Prospect"
    type: count_distinct
    sql: ${account_name_merged} ;;
    filters: [num_prospects_d: ">0"]
    value_format_name: decimal_0
  }

  measure: number_of_accounts_with_demo {
    group_label: "Account Level KPIs"
    label: "Accounts: w. Demo"
    type: count_distinct
    sql: ${account_name_merged} ;;
    filters: [num_demo_occurred_d:">0"]
    value_format_name: decimal_0
  }

  measure: number_of_accounts_with_sqo {
    group_label: "Account Level KPIs"
    label: "Accounts: w. SQO"
    type: count_distinct
    sql: ${account_name_merged} ;;
    filters: [num_sales_qualified_d: ">0"]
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

  measure: pct_of_accounts_with_touchpoint {
    group_label: "Account Level KPIs"
    label: "Accounts: w. Touchpoint [%]"
    type: number
    sql: ${number_of_accounts_with_touchpoints} / ${number_of_accounts};;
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
