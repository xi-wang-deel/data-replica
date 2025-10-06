view: intercompany_transactions {
  sql_table_name:
   -- if dev -- dev_analytics.finance.fintech_intercompany_transactions
   -- if prod -- analytics.finance.fintech_intercompany_transactions
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:10/06/25;;
## Updated date:10/06/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    group_label: " IDs"
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "Surrogate primary key that uniquely identifies one buyer-receiver pairing of an inter-company treasury transfer"
  }

  dimension: buyer_reconciliation_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.buyer_reconciliation_id ;;
    description: "Identifier of the Treasury reconciliation record that contains the outgoing (buyer) leg of the transfer"
  }

  dimension: receiver_reconciliation_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.receiver_reconciliation_id ;;
    description: "Identifier of the Treasury reconciliation record that contains the incoming (receiver) leg of the transfer"
  }

  dimension: buyer_tms_transaction_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.buyer_tms_transaction_id ;;
    description: "Primary Treasury Management System (TMS) transaction ID for the buyer leg"
  }

  dimension: receiver_tms_transaction_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.receiver_tms_transaction_id ;;
    description: "Primary Treasury Management System (TMS) transaction ID for the receiver leg"
  }

  dimension: buyer_financial_account_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.buyer_financial_account_id ;;
    description: "Treasury financial account ID funding the buyer leg"
  }

  dimension: receiver_financial_account_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.receiver_financial_account_id ;;
    description: "Treasury financial account ID receiving the receiver leg"
  }

  dimension: buyer_account_name {
    type: string
    sql: ${TABLE}.buyer_account_name ;;
    description: "Name of the Treasury account funding the buyer leg"
  }

  dimension: buyer_currency_type {
    type: string
    sql: ${TABLE}.buyer_currency_type ;;
    description: "Currency type (local, multi-currency, etc.) of the buyer account"
  }

  dimension: buyer_provider {
    type: string
    sql: ${TABLE}.buyer_provider ;;
    description: "Payment provider used for the buyer leg"
  }

  dimension: buyer_legal_entity_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.buyer_legal_entity_id ;;
    description: "Internal legal-entity identifier for the buyer account owner"
  }

  dimension: receiver_provider {
    type: string
    sql: ${TABLE}.receiver_provider ;;
    description: "Payment provider used for the receiver leg"
  }

  dimension: receiver_legal_entity_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.receiver_legal_entity_id ;;
    description: "Internal legal-entity identifier for the receiver account owner"
  }

  dimension: buyer_currency {
    type: string
    sql: ${TABLE}.buyer_currency ;;
    description: "ISO currency code of the buyer leg"
  }

  dimension: receiver_currency {
    type: string
    sql: ${TABLE}.receiver_currency ;;
    description: "ISO currency code of the receiver leg"
  }

  dimension: buyer_amount {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.buyer_amount ;;
    description: "Gross amount of the buyer leg in its transaction currency"
  }

  dimension: buyer_amount_usd {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.buyer_amount_usd ;;
    description: "Buyer-leg amount converted to USD using the live TMS rate"
  }

  dimension: receiver_amount {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.receiver_amount ;;
    description: "Gross amount of the receiver leg in its transaction currency"
  }

  dimension: receiver_amount_usd {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.receiver_amount_usd ;;
    description: "Receiver-leg amount converted to USD using the live TMS rate"
  }

  dimension: buyer_fixed_fee_lc {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.buyer_fixed_fee_lc ;;
    description: "Fixed fee charged on the buyer leg in its local currency"
  }

  dimension: buyer_fixed_fee_usd {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.buyer_fixed_fee_usd ;;
    description: "Buyer-leg fixed fee converted to USD"
  }

  dimension: receiver_fixed_fee_lc {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.receiver_fixed_fee_lc ;;
    description: "Fixed fee charged on the receiver leg in its local currency"
  }

  dimension: receiver_fixed_fee_usd {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.receiver_fixed_fee_usd ;;
    description: "Receiver-leg fixed fee converted to USD"
  }

  dimension: tms_live_rate_buyer_currency_usd {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.tms_live_rate_buyer_currency_usd ;;
    description: "TMS live FX rate from buyer currency to USD at the time of the transfer"
  }

  dimension: tms_live_rate_receiver_currency_usd {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.tms_live_rate_receiver_currency_usd ;;
    description: "TMS live FX rate from receiver currency to USD at the time of the transfer"
  }

  dimension: tms_live_rate_buyer_receiver {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.tms_live_rate_buyer_receiver ;;
    description: "Implied TMS FX rate between buyer and receiver currencies"
  }

  dimension: conversion_fx_impact_receiver_lc {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.conversion_fx_impact_receiver_lc ;;
    description: "FX impact of converting buyer funds into receiver currency, expressed in receiver currency"
  }

  dimension: conversion_fx_impact_receiver_usd {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.conversion_fx_impact_receiver_usd ;;
    description: "FX conversion impact expressed in USD"
  }

  dimension: recalculated_provider_fx_rate {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.recalculated_provider_fx_rate ;;
    description: "Provider-level FX rate back-calculated from actual cash flows"
  }

  dimension: total_costs_usd {
    type: number
    sql: ${TABLE}.total_costs_usd ;;
    description: "Total cost of the transfer in USD, including fees and FX impacts"
  }

  dimension: unrec_amount_usd {
    value_format_name: decimal_2
    sql: ${TABLE}.unrec_amount_usd ;;
    description: "Residual unreconciled amount in USD after deducting fees and FX impacts"
  }

  dimension: is_wise {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_wise ;;
    description: "Flags transfers in which either side uses a Wise (ex-TransferWise) account"
  }

  dimension: is_currency_buyer_receiver_the_same {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_currency_buyer_receiver_the_same ;;
    description: "Indicates whether buyer and receiver legs share the same transaction currency"
  }

  dimension: is_buyer_multi_transaction {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_buyer_multi_transaction ;;
    description: "True when the buyer leg aggregates more than one underlying TMS transaction"
  }

  dimension: is_receiver_multi_transaction {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_receiver_multi_transaction ;;
    description: "True when the receiver leg aggregates more than one underlying TMS transaction"
  }

  dimension: is_buyer_multi_currency_transaction {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_buyer_multi_currency_transaction ;;
    description: "True when the buyer leg contains multiple currencies"
  }

  dimension: is_receiver_multi_currency_transaction {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_receiver_multi_currency_transaction ;;
    description: "True when the receiver leg contains multiple currencies"
  }

  dimension: is_buyer_multi_account {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_buyer_multi_account ;;
    description: "True when multiple Treasury accounts fund the buyer leg"
  }

  dimension: is_receiver_multi_account {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_receiver_multi_account ;;
    description: "True when multiple Treasury accounts receive the receiver leg"
  }

  dimension: is_buyer_multi_entity {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_buyer_multi_entity ;;
    description: "True when multiple legal entities appear on the buyer side"
  }

  dimension: is_receiver_multi_entity {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_receiver_multi_entity ;;
    description: "True when multiple legal entities appear on the receiver side"
  }

  dimension_group: buyer_created {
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
    sql: ${TABLE}.buyer_created_at ;;
    description: "Timestamp of the earliest buyer-leg transaction"
  }

  dimension_group: receiver_created {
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
    sql: ${TABLE}.receiver_created_at ;;
    description: "Timestamp of the earliest receiver-leg transaction"
  }

  dimension: buyer_tms_transaction_id_array {
    type: string
    group_label: " IDs"
    sql: array_to_string(${TABLE}.buyer_tms_transaction_id_array, ', ') ;;
    description: "Array of all TMS transaction IDs included in the buyer leg"
  }

  dimension: receiver_tms_transaction_id_array {
    type: string
    group_label: " IDs"
    sql: array_to_string(${TABLE}.receiver_tms_transaction_id_array, ', ') ;;
    description: "Array of all TMS transaction IDs included in the receiver leg"
  }

  dimension: buyer_currency_array {
    type: string
    group_label: " Arrays"
    sql: array_to_string(${TABLE}.buyer_currency_array, ', ') ;;
    description: "Array of distinct currencies present in the buyer leg"
  }

  dimension: receiver_currency_array {
    type: string
    group_label: " Arrays"
    sql: array_to_string(${TABLE}.receiver_currency_array, ', ') ;;
    description: "Array of distinct currencies present in the receiver leg"
  }

  dimension: buyer_account_name_array {
    type: string
    group_label: " Arrays"
    sql: array_to_string(${TABLE}.buyer_account_name_array, ', ') ;;
    description: "Array of Treasury account names funding the buyer leg"
  }

  dimension: receiver_account_name_array {
    type: string
    group_label: " Arrays"
    sql: array_to_string(${TABLE}.receiver_account_name_array, ', ') ;;
    description: "Array of Treasury account names receiving the receiver leg"
  }

  dimension: buyer_provider_array {
    type: string
    group_label: " Arrays"
    sql: array_to_string(${TABLE}.buyer_provider_array, ', ') ;;
    description: "Array of payment providers involved in the buyer leg"
  }

  dimension: receiver_provider_array {
    type: string
    group_label: " Arrays"
    sql: array_to_string(${TABLE}.receiver_provider_array, ', ') ;;
    description: "Array of payment providers involved in the receiver leg"
  }

  dimension: buyer_legal_entity_id_array {
    type: string
    group_label: " IDs"
    sql: array_to_string(${TABLE}.buyer_legal_entity_id_array, ', ') ;;
    description: "Array of legal-entity IDs linked to the buyer leg"
  }

  dimension: receiver_legal_entity_id_array {
    type: string
    group_label: " IDs"
    sql: array_to_string(${TABLE}.receiver_legal_entity_id_array, ', ') ;;
    description: "Array of legal-entity IDs linked to the receiver leg"
  }

  dimension: buyer_financial_account_id_array {
    type: string
    group_label: " IDs"
    sql: array_to_string(${TABLE}.buyer_financial_account_id_array, ', ') ;;
    description: "Array of Treasury financial account IDs funding the buyer leg"
  }

  dimension: receiver_financial_account_id_array {
    type: string
    group_label: " IDs"
    sql: array_to_string(${TABLE}.receiver_financial_account_id_array, ', ') ;;
    description: "Array of Treasury financial account IDs receiving the receiver leg"
  }

#}

}
