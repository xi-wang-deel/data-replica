view: month_metrics {
    sql_table_name:
        -- if dev -- dev_analytics.dbt_business_control.month_metrics
        -- if prod -- analytics.dbt_business_control.month_metrics
        ;;

  dimension_group: month {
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
    sql: ${TABLE}."MONTH" ;;
  }

  measure: active_contractors {
    group_label: "Counts"
    type: sum
    sql: ${TABLE}."ACTIVE_CONTRACTORS" ;;
  }

  measure: active_organizations {
    group_label: "Counts"
    type: sum
    sql: ${TABLE}."ACTIVE_ORGANIZATIONS" ;;
  }

  measure: advance_fee {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_ADVANCE_FEE" ;;
  }

  measure: deel_cards_delivery_fee {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_DEEL_CARDS_DELIVERY_FEE" ;;
  }

  measure: deel_cards_interchange {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_DEEL_CARDS_INTERCHANGE" ;;
  }

  measure: deel_cards_new_fee {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_DEEL_CARDS_NEW_FEE" ;;
  }

  measure: deel_premium {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_DEEL_PREMIUM" ;;
  }

  measure: deel_shield {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_DEEL_SHIELD" ;;
  }

  measure: dlocal {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_DLOCAL" ;;
  }

  measure: dpa_agreement {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_DPA_AGREEMENT" ;;
  }

  measure: early_payout {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_EARLY_PAYOUT" ;;
  }

  measure: eor_revenues {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_EOR_REVENUES" ;;
  }

  measure: eor_revenues_grid {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_EOR_REVENUES_GRID" ;;
  }

  measure: equipment {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_EQUIPMENT" ;;
  }

  measure: fx_advance_fee {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_FX_ADVANCE_FEE" ;;
  }

  measure: fx_deel_cards {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_FX_DEEL_CARDS" ;;
  }

  measure: fx_deel_cards_spend {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_FX_DEEL_CARDS_SPEND" ;;
  }

  measure: fx_deel_crypto {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_FX_DEEL_CRYPTO" ;;
  }

  measure: fx_payin_spread {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_FX_PAYIN_SPREAD" ;;
  }

  measure: fx_payout_spread {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_FX_PAYOUT_SPREAD" ;;
  }

  measure: pain_provider_variable {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_PAIN_PROVIDER_VARIABLE" ;;
  }

  measure: payin_provider_fixed {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_PAYIN_PROVIDER_FIXED" ;;
  }

  measure: payment_fees {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_PAYMENT_FEES" ;;
  }

  measure: payoneer {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_PAYONEER" ;;
  }

  measure: payoneer_bank_transfer {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_PAYONEER_BANK_TRANSFER" ;;
  }

  measure: payout_exchange_fixed {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_PAYOUT_EXCHANGE_FIXED" ;;
  }

  measure: payout_exchange_variable {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_PAYOUT_EXCHANGE_VARIABLE" ;;
  }

  measure: payout_provider_fixed {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_PAYOUT_PROVIDER_FIXED" ;;
  }

  measure: payout_provider_variable {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_PAYOUT_PROVIDER_VARIABLE" ;;
  }

  measure: paypal {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_PAYPAL" ;;
  }

  measure: saas_fees {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_SAAS_FEES" ;;
  }

  measure: service_fees {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_SERVICE_FEES" ;;
  }

  measure: sorted {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_SORTED" ;;
  }

  measure: subrental {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_SUBRENTAL" ;;
  }

  measure: transferwise_fee {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_TRANSFERWISE_FEE" ;;
  }

  measure: transferwise_revenue {
    group_label: "Revenues"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REV_TRANSFERWISE_REVENUE" ;;
  }

  measure: total_active_contracts {
    group_label: "Contracts"
    type: sum
    sql: ${TABLE}."TOTAL_ACTIVE_CONTRACTS" ;;
  }

  measure: active_eor_contracts {
    group_label: "Contracts"
    type: sum
    sql: ${TABLE}."TOTAL_ACTIVE_EOR_CONTRACTS" ;;
  }

  measure: active_noneor_contracts {
    group_label: "Contracts"
    type: sum
    sql: ${TABLE}."TOTAL_ACTIVE_NONEOR_CONTRACTS" ;;
  }

  measure: effective_eor_contracts {
    group_label: "Contracts"
    type: sum
    sql: ${TABLE}."TOTAL_EOR_CONTRACTS_EFFECTIVE" ;;
  }

  measure: exclusive_eor_contracts_active {
    group_label: "Contracts"
    type: sum
    sql: ${TABLE}."TOTAL_EXCLUSIVE_EOR_CONTRACTS_ACTIVE" ;;
  }

  measure: exclusive_eor_contracts_effective {
    group_label: "Contracts"
    type: sum
    sql: ${TABLE}."TOTAL_EXCLUSIVE_EOR_CONTRACTS_EFFECTIVE" ;;
  }

  measure: nonexclusive_eor_contracts_active {
    group_label: "Contracts"
    type: sum
    sql: ${TABLE}."TOTAL_NONEXCLUSIVE_EOR_CONTRACTS_ACTIVE" ;;
  }

  measure: nonexclusive_eor_contracts_effective {
    group_label: "Contracts"
    type: sum
    sql: ${TABLE}."TOTAL_NONEXCLUSIVE_EOR_CONTRACTS_EFFECTIVE" ;;
  }

}
