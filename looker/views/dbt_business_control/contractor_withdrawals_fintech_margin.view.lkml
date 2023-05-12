view: contractor_withdrawals_fintech_margin {
  sql_table_name: "DBT_BUSINESS_CONTROL"."CONTRACTOR_WITHDRAWALS_FINTECH_MARGIN"
    ;;


## Date dimensions

#{
  dimension_group: tms_transaction {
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
    sql: CAST(${TABLE}."TMS_TRANSACTION_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: payment_created {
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
    sql: CAST(${TABLE}."PAYMENT_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }
#}

## Dimensions

# {
  dimension: calculated_deel_variable_fx_spread_pct {
    type: number
    sql: ${TABLE}."CALCULATED_DEEL_VARIABLE_FX_SPREAD_PCT" ;;
  }

  dimension: calculated_exchanged_variable_pct {
    type: number
    sql: ${TABLE}."CALCULATED_EXCHANGED_VARIABLE_PCT" ;;
  }

  dimension: calculated_provider_variable_fx_spread_pct {
    type: number
    sql: ${TABLE}."CALCULATED_PROVIDER_VARIABLE_FX_SPREAD_PCT" ;;
  }

  dimension: cashout_currency {
    type: string
    sql: ${TABLE}."CASHOUT_CURRENCY" ;;
  }

  dimension: contractor_profile_id {
    type: number
    sql: ${TABLE}."CONTRACTOR_PROFILE_ID" ;;
  }

  dimension: final_cash_gap_reconciliation_usd {
    type: number
    sql: ${TABLE}."FINAL_CASH_GAP_RECONCILIATION_USD" ;;
  }

  dimension: final_withdrawal_amount {
    type: number
    sql: ${TABLE}."FINAL_WITHDRAWAL_AMOUNT" ;;
  }

  dimension: final_withdrawal_currency {
    type: string
    sql: ${TABLE}."FINAL_WITHDRAWAL_CURRENCY" ;;
  }

  dimension: fintech_cost_usd {
    type: number
    sql: ${TABLE}."FINTECH_COST_USD" ;;
  }

  dimension: fintech_margin_usd {
    type: number
    sql: ${TABLE}."FINTECH_MARGIN_USD" ;;
  }

  dimension: fintech_revenue_usd {
    type: number
    sql: ${TABLE}."FINTECH_REVENUE_USD" ;;
  }

  dimension: impact_diff_rate_platform_vs_tms {
    type: number
    sql: ${TABLE}."IMPACT_DIFF_RATE_PLATFORM_VS_TMS" ;;
  }

  dimension: initial_withdrawal_amount {
    type: number
    sql: ${TABLE}."INITIAL_WITHDRAWAL_AMOUNT" ;;
  }

  dimension: initial_withdrawal_amount_usd {
    type: number
    sql: ${TABLE}."INITIAL_WITHDRAWAL_AMOUNT_USD" ;;
  }

  dimension: initial_withdrawal_currency {
    type: string
    sql: ${TABLE}."INITIAL_WITHDRAWAL_CURRENCY" ;;
  }

  dimension: is_internal_deel_contractor {
    type: yesno
    sql: ${TABLE}."IS_INTERNAL_DEEL_CONTRACTOR" ;;
  }

  dimension: is_provider_running_fx_conversion {
    type: yesno
    sql: ${TABLE}."IS_PROVIDER_RUNNING_FX_CONVERSION" ;;
  }

  dimension: payment_exchange_fixed_revenue {
    type: number
    sql: ${TABLE}."PAYMENT_EXCHANGE_FIXED_REVENUE" ;;
  }

  dimension: payment_exchange_fixed_revenue_usd {
    type: number
    sql: ${TABLE}."PAYMENT_EXCHANGE_FIXED_REVENUE_USD" ;;
  }

  dimension: payment_exchange_variable_revenue {
    type: number
    sql: ${TABLE}."PAYMENT_EXCHANGE_VARIABLE_REVENUE" ;;
  }

  dimension: payment_exchange_variable_revenue_usd {
    type: number
    sql: ${TABLE}."PAYMENT_EXCHANGE_VARIABLE_REVENUE_USD" ;;
  }

  dimension: payment_fx_spread_revenue {
    type: number
    sql: ${TABLE}."PAYMENT_FX_SPREAD_REVENUE" ;;
  }

  dimension: payment_fx_spread_revenue_usd {
    type: number
    sql: ${TABLE}."PAYMENT_FX_SPREAD_REVENUE_USD" ;;
  }

  dimension: payment_method {
    type: string
    sql: ${TABLE}."PAYMENT_METHOD" ;;
  }

  dimension: payment_platform_conversion_applied_rate {
    type: number
    sql: ${TABLE}."PAYMENT_PLATFORM_CONVERSION_APPLIED_RATE" ;;
  }

  dimension: payment_platform_conversion_live_rate {
    type: number
    sql: ${TABLE}."PAYMENT_PLATFORM_CONVERSION_LIVE_RATE" ;;
  }

  dimension: payment_status {
    type: string
    sql: ${TABLE}."PAYMENT_STATUS" ;;
  }

  dimension: provider_fixed_revenue {
    type: number
    sql: ${TABLE}."PROVIDER_FIXED_REVENUE" ;;
  }

  dimension: provider_fixed_revenue_usd {
    type: number
    sql: ${TABLE}."PROVIDER_FIXED_REVENUE_USD" ;;
  }

  dimension: provider_fx_fee_diff_live_rate {
    type: number
    sql: ${TABLE}."PROVIDER_FX_FEE_DIFF_LIVE_RATE" ;;
  }

  dimension: provider_fx_spread_fee {
    type: number
    sql: ${TABLE}."PROVIDER_FX_SPREAD_FEE" ;;
  }

  dimension: provider_variable_revenue {
    type: number
    sql: ${TABLE}."PROVIDER_VARIABLE_REVENUE" ;;
  }

  dimension: provider_variable_revenue_usd {
    type: number
    sql: ${TABLE}."PROVIDER_VARIABLE_REVENUE_USD" ;;
  }

  dimension: tms_conversion_live_rate {
    type: number
    sql: ${TABLE}."TMS_CONVERSION_LIVE_RATE" ;;
  }

  dimension: tms_financial_account_id {
    type: number
    sql: ${TABLE}."TMS_FINANCIAL_ACCOUNT_ID" ;;
  }

  dimension: tms_financial_transaction_id {
    type: number
    sql: ${TABLE}."TMS_FINANCIAL_TRANSACTION_ID" ;;
  }

  dimension: tms_is_reconciled {
    type: yesno
    sql: ${TABLE}."TMS_IS_RECONCILED" ;;
  }

  dimension: tms_provider_fixed_fee {
    type: number
    sql: ${TABLE}."TMS_PROVIDER_FIXED_FEE" ;;
  }

  dimension: tms_provider_fixed_fee_usd {
    type: number
    sql: ${TABLE}."TMS_PROVIDER_FIXED_FEE_USD" ;;
  }

  dimension: tms_provider_fx_rate {
    type: number
    sql: ${TABLE}."TMS_PROVIDER_FX_RATE" ;;
  }

  dimension: tms_provider_name {
    type: string
    sql: ${TABLE}."TMS_PROVIDER_NAME" ;;
  }

  dimension: tms_provider_tax_fee {
    type: number
    sql: ${TABLE}."TMS_PROVIDER_TAX_FEE" ;;
  }

  dimension: tms_provider_tax_fee_usd {
    type: number
    sql: ${TABLE}."TMS_PROVIDER_TAX_FEE_USD" ;;
  }

  dimension: tms_reconciliation_type {
    type: string
    sql: ${TABLE}."TMS_RECONCILIATION_TYPE" ;;
  }

  dimension: total_cashout_lc {
    type: number
    sql: ${TABLE}."TOTAL_CASHOUT_LC" ;;
  }

  dimension: total_cashout_usd {
    type: number
    sql: ${TABLE}."TOTAL_CASHOUT_USD" ;;
  }

  dimension: transaction_id {
    type: number
    sql: ${TABLE}."TRANSACTION_ID" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension: withdrawal_id {
    type: number
    sql: ${TABLE}."WITHDRAWAL_ID" ;;
  }

  dimension: withdrawal_status {
    type: string
    sql: ${TABLE}."WITHDRAWAL_STATUS" ;;
  }
# }


## Measures

# {
  measure: count {
    type: count
    drill_fields: [tms_provider_name]
  }

  measure: total_initial_withdrawal_amount_usd {
    type: sum
    label: "Total initial withdrawal amount usd"
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${initial_withdrawal_amount_usd} ;;
  }

  measure: total_impact_diff_rate_platform_vs_tms {
    type: sum
    label: "Total impact diff rate platform vs tms"
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${impact_diff_rate_platform_vs_tms} ;;
  }

  measure: total_payment_exchange_variable_revenue_usd {
    type: sum
    label: "Total payment exchange variable revenue usd"
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${payment_exchange_variable_revenue_usd} ;;
  }

  measure: total_payment_fx_spread_revenue_usd {
    type: sum
    label: "Total payment fx spread revenue usd"
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${payment_fx_spread_revenue_usd} ;;
  }

#}

}
