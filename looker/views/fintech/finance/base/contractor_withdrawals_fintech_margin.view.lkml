view: contractor_withdrawals_fintech_margin {
  sql_table_name:
    -- if dev -- dev_analytics.finance.contractor_withdrawals_fintech_margin
    -- if prod -- analytics.finance.contractor_withdrawals_fintech_margin
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Updated date:28/11/23;;
## Description:
# ;;

#}

##################
#------SETS------#
##################

#{

#}

##################
#---DIMENSIONS---#
##################

#{
  dimension_group: tms_transaction {
    type: time
    description: "Date of withdrawal, as per TMS"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year,
      day_of_month
    ]
    sql: CAST(${TABLE}."TMS_TRANSACTION_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: payment_created {
    type: time
    description: "Date of withdrawal, as per platfrom. It is null for Deel Card"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year,
      day_of_month
    ]
    sql: CAST(${TABLE}."PAYMENT_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: withdrawal_created_at {
    type: time
    description: "Date of withdrawal, as per platfrom"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year,
      day_of_month
    ]
    sql: CAST(${TABLE}."WITHDRAWAL_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: withdrawal_paid {
    type: time
    description: "Date of withdrawal being paid out, as per platfrom. It is null for Deel Card"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year,
      day_of_month
    ]
    sql: CAST(${TABLE}."WITHDRAWAL_PAID_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: cards_transaction_created {
    type: time
    description: "Date of withdrawal, as per platfrom. It is only informed for Deel Card"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year,
      day_of_month
    ]
    sql: CAST(${TABLE}."CARDS_TRANSACTION_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: calculated_deel_variable_fx_spread_pct {
    type: number
    group_label: "Calculated Dimensions"
    description: "Variable Fx spread revenue percentage applied by Deel (deducted from revenue realized)"
    sql: ${TABLE}."CALCULATED_DEEL_VARIABLE_FX_SPREAD_PCT" ;;
  }

  dimension: calculated_exchanged_variable_pct {
    type: number
    group_label: "Calculated Dimensions"
    description: "Exchange variable revenue percentage applied by Deel (deducted from revenue realized)"
    sql: ${TABLE}."CALCULATED_EXCHANGED_VARIABLE_PCT" ;;
  }

  dimension: calculated_provider_variable_fx_spread_pct {
    type: number
    group_label: "Calculated Dimensions"
    description: "Variable Fx spread fee percentage applied by Provider (deducted from fee charged)"
    sql: ${TABLE}."CALCULATED_PROVIDER_VARIABLE_FX_SPREAD_PCT" ;;
  }

  dimension: cashout_currency {
    type: string
    group_label: "Currency"
    description: "Currency of deel bank account used to process the withdrawal"
    sql: ${TABLE}."CASHOUT_CURRENCY" ;;
  }

  dimension: contractor_profile_id {
    type: number
    group_label: "IDs"
    description: "Contractor Profile ID"
    sql: ${TABLE}."CONTRACTOR_PROFILE_ID" ;;
    link: {
      label: "Admin Profile"
      url: "https://admin.deel.network/users/{{ value }}"
    }
  }

  dimension: final_cash_gap_reconciliation_usd {
    group_label: " USD"
    type: number
    value_format_name: decimal_2
    description: "Cash reconciliation of Fintech Margin vs. change in Deel balances (Contractor's balance and Deel bank account balance)"
    sql: ${TABLE}."FINAL_CASH_GAP_RECONCILIATION_USD" ;;
  }

  dimension: fintech_revenue_reconciliation_usd {
    group_label: " USD"
    type: number
    value_format_name: decimal_2
    description: "Revenue reconciliation calculation, initial_withdrawal_amount_usd - final_withdrawal_amount_usd - fintech_revenue_usd."
    sql: ${TABLE}.fintech_revenue_reconciliation_usd ;;
  }

  dimension: fintech_cost_reconciliation_usd {
    group_label: " USD"
    type: number
    value_format_name: decimal_2
    description: "Cost reconciliation calculation, total_cashout_usd - final_withdrawal_amount_usd - fintech_cost_usd."
    sql: ${TABLE}.fintech_cost_reconciliation_usd ;;
  }

  dimension: final_withdrawal_amount {
    type: number
    group_label: " Local Currency"
    value_format_name: decimal_2
    description: "Amount to be received by contractor, in currency requested"
    sql: ${TABLE}."FINAL_WITHDRAWAL_AMOUNT" ;;
  }

  dimension: final_withdrawal_amount_usd {
    type: number
    group_label: " USD"
    value_format_name: decimal_2
    description: "Amount to be received by contractor, in USD"
    sql: ${TABLE}."FINAL_WITHDRAWAL_AMOUNT_USD" ;;
  }

  dimension: final_withdrawal_currency {
    type: string
    group_label: "Currency"
    description: "Currency desired by the contractor when withdrawing from his balance"
    sql: ${TABLE}."FINAL_WITHDRAWAL_CURRENCY" ;;
  }

  dimension: fintech_cost_usd {
    type: number
    group_label: " USD"
    value_format_name: decimal_2
    description: "Total Fintech cost charged by Provider for processing the withdrawal, in USD"
    sql: ${TABLE}."FINTECH_COST_USD" ;;
  }

  dimension: fintech_margin_usd {
    type: number
    group_label: " USD"
    value_format_name: decimal_2
    description: "Total Fintech margin realized by Deel from the withdrawal (revenue - costs), in USD"
    sql: ${TABLE}."FINTECH_MARGIN_USD" ;;
  }

  dimension: fintech_revenue_usd {
    type: number
    group_label: " USD"
    value_format_name: decimal_2
    description: "Total Fintech revenue generated by Deel from the withdrawal, in USD"
    sql: ${TABLE}."FINTECH_REVENUE_USD" ;;
  }

  dimension: impact_diff_rate_platform_vs_tms {
    type: number
    group_label: " USD - Costs"
    value_format_name: decimal_2
    description: "Fx Impact caused by difference of live rates, Deel platform vs. TMS"
    sql: ${TABLE}."IMPACT_DIFF_RATE_PLATFORM_VS_TMS" ;;
  }

  dimension: initial_withdrawal_amount {
    type: number
    group_label: " Local Currency"
    value_format_name: decimal_2
    description: "Money requested by the contractor from his available balance"
    sql: ${TABLE}."INITIAL_WITHDRAWAL_AMOUNT" ;;
  }

  dimension: initial_withdrawal_amount_usd {
    type: number
    group_label: " USD"
    value_format_name: decimal_2
    description: "Money requested by the contractor from his available balance, in USD (converted at the moment the withdrawal is processed by Deel)"
    sql: ${TABLE}."INITIAL_WITHDRAWAL_AMOUNT_USD" ;;
  }

  dimension: initial_withdrawal_currency {
    type: string
    group_label: "Currency"
    description: "Currency of the contract, i.e. currency of the balance of the contractor"
    sql: ${TABLE}."INITIAL_WITHDRAWAL_CURRENCY" ;;
  }

  dimension: is_internal_deel_contractor {
    type: yesno
    group_label: "Booleans"
    description: "Boolean, True if the withdrawal is requested by Deel internal contractor"
    sql: ${TABLE}."IS_INTERNAL_DEEL_CONTRACTOR" ;;
  }

  dimension: is_deel_card {
    type: yesno
    group_label: "Booleans"
    description: "Boolean, True if the withdrawal payment method is deel_card"
    sql: ${TABLE}."IS_DEEL_CARD" ;;
  }

  dimension: is_provider_running_fx_conversion {
    type: yesno
    group_label: "Booleans"
    description: "Boolean, True if the provider is requested to process a withdrawal under a currency different from the bank account"
    sql: ${TABLE}."IS_PROVIDER_RUNNING_FX_CONVERSION" ;;
  }

  dimension: is_duplicated_withdrawal{
    type: yesno
    group_label: "Booleans"
    description: "Boolean, True count of withdrawals in the table > 1"
    sql: ${TABLE}.is_duplicated_withdrawal ;;
  }

  dimension: fx_payout_spread_revenue {
    type: number
    group_label: " Local Currency - Revenue stream"
    description: "Revenue stream id 17 realized by deel"
    sql: ${TABLE}.fx_payout_spread_revenue ;;
  }

  dimension: fx_payout_spread_revenue_usd {
    type: number
    group_label: " USD - Revenue stream"
    description: "Revenue stream id 17 realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)"
    sql: ${TABLE}.fx_payout_spread_revenue_usd ;;
  }

  dimension: payout_exchange_fixed_revenue {
    type: number
    group_label: " Local Currency - Revenue stream"
    description: "Revenue stream id 23 realized by deel"
    sql: ${TABLE}.payout_exchange_fixed_revenue ;;
  }

  dimension: payout_exchange_fixed_revenue_usd {
    type: number
    group_label: " USD - Revenue stream"
    description: "Revenue stream id 23 realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)"
    sql: ${TABLE}.payout_exchange_fixed_revenue_usd ;;
  }

  dimension: payout_exchange_variable_revenue {
    type: number
    group_label: " Local Currency - Revenue stream"
    description: "Revenue stream id 24 realized by deel"
    sql: ${TABLE}.payout_exchange_variable_revenue ;;
  }

  dimension: payout_exchange_variable_revenue_usd {
    type: number
    group_label: " USD - Revenue stream"
    description: "Revenue stream id 24 realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)"
    sql: ${TABLE}.payout_exchange_variable_revenue_usd ;;
  }

  dimension: provider_fixed_revenue {
    type: number
    group_label: " Local Currency - Revenue stream"
    description: "Revenue stream id 25 realized by deel"
    sql: ${TABLE}.provider_fixed_revenue ;;
  }

  dimension: provider_fixed_revenue_usd {
    type: number
    group_label: " USD - Revenue stream"
    description: "Revenue stream id 25 realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)"
    sql: ${TABLE}.provider_fixed_revenue_usd ;;
  }

  dimension: provider_variable_revenue {
    type: number
    group_label: " Local Currency - Revenue stream"
    description: "Revenue stream id 26 realized by deel"
    sql: ${TABLE}.provider_variable_revenue ;;
  }

  dimension: provider_variable_revenue_usd {
    type: number
    group_label: " USD - Revenue stream"
    description: "Revenue stream id 26 realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)"
    sql: ${TABLE}.provider_variable_revenue_usd ;;
  }

  dimension: transfer_wise_fee_revenue {
    type: number
    group_label: " Local Currency - Revenue stream"
    description: "Revenue stream id 30 realized by deel"
    sql: ${TABLE}.transfer_wise_fee_revenue ;;
  }

  dimension: transfer_wise_fee_revenue_usd {
    type: number
    group_label: " USD - Revenue stream"
    description: ""
    sql: ${TABLE}.transfer_wise_fee_revenue_usd ;;
  }

  dimension: provider_cross_border_revenue {
    type: number
    group_label: " Local Currency - Revenue stream"
    description: "Revenue stream id 77 realized by deel"
    sql: ${TABLE}.provider_cross_border_revenue ;;
  }

  dimension: provider_cross_border_revenue_usd {
    type: number
    group_label: " USD - Revenue stream"
    description: "Revenue stream id77 realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)"
    sql: ${TABLE}.provider_cross_border_revenue_usd ;;
  }

  dimension: deel_card_fee_revenue {
    type: number
    group_label: " Local Currency - Revenue stream"
    description: "Revenue stream id ('2', '3', '4') realized by deel"
    sql: ${TABLE}.deel_card_fee_revenue ;;
  }

  dimension: deel_card_fee_revenue_usd {
    type: number
    group_label: " USD - Revenue stream"
    description: "Revenue stream id ('2', '3', '4') realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)"
    sql: ${TABLE}.deel_card_fee_revenue_usd ;;
  }

  dimension: deel_card_fx_revenue {
    type: number
    group_label: " Local Currency - Revenue stream"
    description: "Revenue stream id ('13', '14') realized by deel"
    sql: ${TABLE}.deel_card_fx_revenue ;;
  }

  dimension: deel_card_fx_revenue_usd {
    type: number
    group_label: " USD - Revenue stream"
    description: "Revenue stream id ('13', '14') realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)"
    sql: ${TABLE}.deel_card_fx_revenue_usd ;;
  }

  dimension: payment_method {
    type: string
    description: "Payment methods: Bank_transfer, transferwise, coinbase, revolut, binance, pay_pal,  payoneer, and instant_card_transfer"
    sql: ${TABLE}."PAYMENT_METHOD" ;;
  }

  dimension: payment_platform_conversion_applied_rate {
    type: number
    group_label: " Rates"
    description: "Rate applied by Deel (and showed to Contractor)"
    sql: ${TABLE}."PAYMENT_PLATFORM_CONVERSION_APPLIED_RATE" ;;
  }

  dimension: payment_platform_conversion_live_rate {
    type: number
    group_label: " Rates"
    description: "Live rate considered by Deel before processing the withdrawal (mid market rate)"
    sql: ${TABLE}."PAYMENT_PLATFORM_CONVERSION_LIVE_RATE" ;;
  }

  dimension: provider_fx_fee_diff_live_rate {
    type: number
    group_label: " USD - Costs"
    description: "Fx Impact caused by difference of live rates, TMS vs. Provider"
    sql: ${TABLE}."PROVIDER_FX_FEE_DIFF_LIVE_RATE" ;;
  }

  dimension: provider_fx_spread_fee {
    type: number
    group_label: " USD - Costs"
    description: "Fx Spread Fee charged by provider, in USD (Applied Provider rate vs. Live Provider rate, if available, or vs. Live TMS rate)"
    sql: ${TABLE}."PROVIDER_FX_SPREAD_FEE" ;;
  }

  dimension: tms_conversion_live_rate {
    type: number
    group_label: " Rates"
    description: "Live rate considered by Deel/TMS when the withdrawal is processed by provider"
    sql: ${TABLE}."TMS_CONVERSION_LIVE_RATE" ;;
  }

  dimension: tms_financial_account_id {
    type: number
    group_label: "IDs"
    description: "TMS Financial account ID"
    sql: ${TABLE}."TMS_FINANCIAL_ACCOUNT_ID" ;;
    link: {
      label: "TMS Financial Transaction"
      url: "https://treasury.deel.network/admin/resources/financial_accounts/records/{{ value }}/show"
    }
  }

  dimension: tms_financial_transaction_id {
    type: number
    group_label: "IDs"
    description: "TMS Financial Transaction ID"
    sql: ${TABLE}."TMS_FINANCIAL_TRANSACTION_ID" ;;
    link: {
      label: "TMS Financial Transaction"
      url: "https://treasury.deel.network/admin/resources/financial_transactions/records/{{ value }}/show"
    }
  }

  dimension: tms_reconciliation_id {
    type: number
    group_label: "IDs"
    description: "TMS Reconciliation ID"
    sql: ${TABLE}."TMS_RECONCILIATION_ID" ;;
  }

  dimension: tms_is_reconciled {
    type: yesno
    group_label: "Booleans"
    description: "Boolean, True if the TMS transaction related to the withdrawal is flagged 'reconciled'"
    sql: ${TABLE}."TMS_IS_RECONCILED" ;;
  }

  dimension: tms_provider_fixed_fee {
    type: number
    group_label: " Local Currency"
    description: "non-Fx Fee charged by Provider and communicated in TMS"
    sql: ${TABLE}."TMS_PROVIDER_FIXED_FEE" ;;
  }

  dimension: tms_provider_fixed_fee_usd {
    type: number
    group_label: " USD - Costs"
    description: "non-Fx Fee charged by Provider and communicated in TMS, in USD"
    sql: ${TABLE}."TMS_PROVIDER_FIXED_FEE_USD" ;;
  }

  dimension: provider_applied_rate {
    type: number
    group_label: " Rates"
    description: "Rate applied by the provider"
    sql: ${TABLE}."PROVIDER_APPLIED_RATE" ;;
  }

  dimension: provider_live_rate {
    type: number
    group_label: " Rates"
    description: "Rate applied by the provider"
    sql: ${TABLE}."PROVIDER_LIVE_RATE" ;;
  }

  dimension: tms_provider_name {
    type: string
    description: "Provider used to process the withdrawal"
    sql: ${TABLE}."TMS_PROVIDER_NAME" ;;
  }

  dimension: payment_provider_name {
    type: string
    sql: ${TABLE}."PAYMENT_PROVIDER_NAME" ;;
  }

  dimension: tms_provider_tax_fee {
    type: number
    group_label: " Local Currency"
    description: "Tax fees charged by provider (so far, applicable to BRL and COP, for Dlocal)"
    sql: ${TABLE}."TMS_PROVIDER_TAX_FEE" ;;
  }

  dimension: tms_provider_tax_fee_usd {
    type: number
    group_label: " USD - Costs"
    description: "Tax fees charged by provider, in USD (so far, applicable to BRL and COP, for Dlocal)"
    sql: ${TABLE}."TMS_PROVIDER_TAX_FEE_USD" ;;
  }

  dimension: tms_reconciliation_type {
    type: string
    description: "TMS reconciliation type"
    sql: ${TABLE}."TMS_RECONCILIATION_TYPE" ;;
  }

  dimension: total_cashout_lc {
    type: number
    group_label: " Local Currency"
    description: "Total amount cashed out from Deel bank account after the withdrawal is processed"
    sql: ${TABLE}."TOTAL_CASHOUT_LC" ;;
  }

  dimension: total_cashout_usd {
    type: number
    group_label: " USD"
    description: "Total amount cashed out from Deel bank account after the withdrawal is processed, in USD"
    sql: ${TABLE}."TOTAL_CASHOUT_USD" ;;
  }

  dimension: transaction_id {
    type: number
    group_label: "IDs"
    description: "Platform Transaction ID"
    sql: ${TABLE}."TRANSACTION_ID" ;;
  }

  dimension: type {
    type: string
    description: "type of the transaction"
    sql: ${TABLE}."TYPE" ;;
  }

  dimension: withdrawal_id {
    type: number
    group_label: "IDs"
    description: "Withdrawal ID"
    sql: ${TABLE}."WITHDRAWAL_ID" ;;
  }

  dimension: withdrawal_custom_payment_method {
    type: string
    sql: ${TABLE}."WITHDRAWAL_CUSTOM_PAYMENT_METHOD" ;;
  }

  dimension: withdrawal_country {
    type: string
    sql: ${TABLE}."WITHDRAWAL_COUNTRY" ;;
  }

#}

#################
#--- MEASURES ---#
#################

#{
  measure: count {
    type: count
    group_label: "Count of IDs"
    drill_fields: [tms_provider_name]
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{

#}

}
