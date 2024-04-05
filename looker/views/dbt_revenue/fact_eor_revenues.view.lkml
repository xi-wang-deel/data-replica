view: fact_eor_revenues {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_revenue.fact_eor_revenues
    -- if prod -- analytics.dbt_revenue.fact_eor_revenues
    ;;


  dimension: report_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."REPORT_ID" ;;
  }

  dimension: invoice_id {
    type: number
    sql: ${TABLE}."INVOICE_ID" ;;
  }

  dimension_group: invoice_issued {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."INVOICE_ISSUED_AT" ;;
  }

  dimension: invoice_issued_day {
    type: number
    sql: date_part('day', ${invoice_issued_raw}) ;;
  }

  dimension: invoice_currency {
    type: string
    sql: ${TABLE}."INVOICE_CURRENCY" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: contract_currency {
    type: string
    sql: ${TABLE}."CONTRACT_CURRENCY" ;;
  }

  dimension: eor_country {
    type: string
    sql: ${TABLE}."EOR_COUNTRY" ;;
  }

  dimension: eor_type {
    type: string
    sql: ${TABLE}."EOR_TYPE" ;;
  }

  dimension: employee_legal_name {
    type: string
    sql: ${TABLE}."EMPLOYEE_LEGAL_NAME" ;;
  }

  dimension: employee_email {
    type: string
    sql: ${TABLE}."EMPLOYEE_EMAIL" ;;
  }

  dimension: eor_email {
    type: string
    sql: ${TABLE}."EOR_EMAIL" ;;
  }

  dimension: eor_name {
    type: string
    sql: ${TABLE}."EOR_NAME" ;;
  }

  dimension: invoice_status {
    type: string
    sql: ${TABLE}."INVOICE_STATUS" ;;
  }

  dimension_group: latest_fx {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."LATEST_FX_DATE" ;;
  }

  dimension: latest_fx_rate {
    type: number
    sql: ${TABLE}."LATEST_FX_RATE" ;;
  }

  ######### MEASURES ################

  measure: invoice_amount {
    type: sum
    sql: ${TABLE}."INVOICE_AMOUNT" ;;
    value_format: "[>=1000000]0.00,,\"M\";[>=1000]0,\"K\";0"
  }

  measure: management_fee {
    type: sum
    sql: ${TABLE}."MANAGEMENT_FEE" ;;
    value_format: "[>=1000000]0.00,,\"M\";[>=1000]0,\"K\";0"
    group_label: "Management fee"
  }

  measure: management_fee_usd {
    type: sum
    sql: ${TABLE}."MANAGEMENT_FEE_USD" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    group_label: "Management fee"
  }

  dimension: eor_management_commission {
    type: string
    sql: ${TABLE}."EOR_MANAGEMENT_COMMISSION" ;;
  }

  measure: adjustments {
    type: sum
    sql: ${TABLE}."ADJUSTMENTS" ;;
    value_format: "[>=1000000]0.00,,\"M\";[>=1000]0,\"K\";0"
    group_label: "Adjustments"
  }

  measure: adjustments_usd {
    type: sum
    sql: ${TABLE}."ADJUSTMENTS_USD" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    group_label: "Adjustments"
  }

  measure: mobility_revenue {
    type: sum
    sql: ${TABLE}."MOBILITY_REVENUE" ;;
    value_format: "[>=1000000]0.00,,\"M\";[>=1000]0,\"K\";0"
    group_label: "Revenue - Immigration and mobility"
  }

  measure: mobility_revenue_usd {
    type: sum
    sql: ${TABLE}."MOBILITY_REVENUE_USD" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    group_label: "Revenue - Immigration and mobility"
  }

  measure: expense_fees {
    type: sum
    sql: ${TABLE}."EXPENSE_FEES" ;;
    value_format: "[>=1000000]0.00,,\"M\";[>=1000]0,\"K\";0"
    group_label: "Revenue - Immigration and mobility"
  }

  measure: expense_fees_usd {
    type: sum
    sql: ${TABLE}."EXPENSE_FEES_USD" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    group_label: "Revenue - Immigration and mobility"
  }

  measure: documentation_fee {
    type: sum
    sql: ${TABLE}."DOCUMENTATION_FEE" ;;
    value_format: "[>=1000000]0.00,,\"M\";[>=1000]0,\"K\";0"
    group_label: "Revenue - Immigration and mobility"
  }

  measure: documentation_fee_usd {
    type: sum
    sql: ${TABLE}."DOCUMENTATION_FEE_USD" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    group_label: "Revenue - Immigration and mobility"
  }

  measure: immigration_fees {
    type: sum
    sql: ${TABLE}."IMMIGRATION_FEES" ;;
    value_format: "[>=1000000]0.00,,\"M\";[>=1000]0,\"K\";0"
    group_label: "Revenue - Immigration and mobility"
  }

  measure: immigration_fees_usd {
    type: sum
    sql: ${TABLE}."IMMIGRATION_FEES_USD" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    group_label: "Revenue - Immigration and mobility"
  }

  measure: mobility_management_fees {
    type: sum
    sql: ${TABLE}."MOBILITY_MANAGEMENT_FEE" ;;
    value_format: "[>=1000000]0.00,,\"M\";[>=1000]0,\"K\";0"
    group_label: "Revenue - Immigration and mobility"
  }

  measure: mobility_management_fees_usd {
    type: sum
    sql: ${TABLE}."MOBILITY_MANAGEMENT_FEE_USD" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    group_label: "Revenue - Immigration and mobility"
  }

  measure: standalone_fee_usd {
    type: sum
    sql: ${TABLE}."STANDALONE_FEE_USD" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    group_label: "Revenue - Immigration and mobility"
  }

  dimension: mobility_management_fee {
    type: number
    sql: ${TABLE}."MOBILITY_MANAGEMENT_FEE" ;;
  }

  dimension: mobility_management_fee_usd {
    type: number
    sql: ${TABLE}."MOBILITY_MANAGEMENT_FEE_USD" ;;
  }

measure: immigration_fees_split {
    type: sum
    sql: ${TABLE}."IMMIGRATION_FEES_SPLIT" ;;
    value_format: "[>=1000000]0.00,,\"M\";[>=1000]0,\"K\";0"
    group_label: "Revenue - Immigration and mobility"
  }

  measure: immigration_fees_usd_split {
    type: sum
    sql: ${TABLE}."IMMIGRATION_FEES_USD_SPLIT" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    group_label: "Revenue - Immigration and mobility"
  }

  measure: revenue_amount {
    type: sum
    sql: ${TABLE}."REVENUE_AMOUNT" ;;
    value_format: "[>=1000000]0.00,,\"M\";[>=1000]0,\"K\";0"
    group_label: "Revenue - core EOR"
  }

  measure: revenue_amount_usd {
    type: sum
    sql: ${TABLE}."REVENUE_AMOUNT_USD" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    group_label: "Revenue - core EOR"
  }

  measure: revenue_amount_usd_latest_rate {
    type: sum
    sql: ${TABLE}."REVENUE_AMOUNT_USD_LATEST_RATE" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    group_label: "Revenue - core EOR"
  }

  measure: count_eor_contracts {
    type:  count_distinct
    sql: ${contract_id} ;;
  }

  measure: avg_eor_revenue {
    type:  number
    value_format_name:  usd_0
    sql: ${revenue_amount_usd} / ${count_eor_contracts} ;;
    group_label: "AVG metrics"
  }

  measure: avg_management_commission {
    type:  average
    value_format_name: percent_0
    sql: ${TABLE}."EOR_MANAGEMENT_COMMISSION" ;;
    group_label: "AVG metrics"
  }

  measure: avg_management_fee {
    type:  average
    value_format_name:  usd_0
    sql: ${TABLE}."MANAGEMENT_FEE_USD" ;;
    group_label: "AVG metrics"
  }

  measure: avg_adjustment {
    type:  average
    value_format: ".00$"
    sql: ${TABLE}."ADJUSTMENTS_USD" ;;
    group_label: "AVG metrics"
  }


}
