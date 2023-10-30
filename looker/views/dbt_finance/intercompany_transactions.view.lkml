view: intercompany_transactions {
  sql_table_name: dbt_finance.fintech_intercompany_transactions ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'AARON_HOCKEY' ;;
## Created date:10/26/23;;
## Updated date:10/26/23;;
## Description:'Data Owner: Aaron Hockey, Connectivity & Fintech Team\nSlack Channel ID: C05BE04PLTF\n\nDescription: Capturing the movement of money between deel owned entities\n';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: intercompany_transaction_id {
    type: string
    sql: ${TABLE}.intercompany_transaction_id ;;
    description: "surrogate key for intercompany id - this is made up of buyer.buyer_tms_transaction_id', 'reciever.receiver_tms_transaction_id','buyer.created_at"
  }

  dimension: buyer_tms_transaction_id {
    type: number
    sql: ${TABLE}.buyer_tms_transaction_id ;;
    description: "financial transaction id from buyer side of transactions"
  }

  dimension: receiver_tms_transaction_id {
    type: number
    sql: ${TABLE}.receiver_tms_transaction_id ;;
    description: "financial transaction id from receiver side of transactions  "
  }

  dimension: buyer_account_name {
    type: string
    sql: ${TABLE}.buyer_account_name ;;
    description: "buyer side account name"
  }

  dimension: buyer_currency_type {
    type: string
    sql: ${TABLE}.buyer_currency_type ;;
    description: ""
  }

  dimension: buyer_provider {
    type: string
    sql: ${TABLE}.buyer_provider ;;
    description: "provider name from buyer side of transaction"
  }

  dimension: buyer_account {
    type: number
    sql: ${TABLE}.buyer_account ;;
    description: "buyer account"
  }

  dimension: buyer_description {
    type: string
    sql: ${TABLE}.buyer_description ;;
    description: "description of transaction from buyer side"
  }

  dimension: receiver_account_name {
    type: string
    sql: ${TABLE}.receiver_account_name ;;
    description: "receiver side account name"
  }

  dimension: receiver_currency_type {
    type: string
    sql: ${TABLE}.receiver_currency_type ;;
    description: ""
  }

  dimension: receiver_provider {
    type: string
    sql: ${TABLE}.receiver_provider ;;
    description: "provider name from receiver side of transaction"
  }

  dimension: receiver_account {
    type: number
    sql: ${TABLE}.receiver_account ;;
    description: "receiver account"
  }

  dimension: receiver_description {
    type: string
    sql: ${TABLE}.receiver_description ;;
    description: "description of transaction from receiver side"
  }

  dimension: is_wise {
    type: string
    sql: ${TABLE}.is_wise ;;
    description: "is_wise boolean to indicate whether transaction belongs to a primary account"
  }

  dimension: buyer_currency {
    type: string
    sql: ${TABLE}.buyer_currency ;;
    description: "currency from buyer side"
  }

  dimension: receiver_currency {
    type: string
    sql: ${TABLE}.receiver_currency ;;
    description: "currency from receiver side"
  }

  dimension: buyer_amount {
    type: string
    sql: ${TABLE}.buyer_amount ;;
    description: "buyer amount"
  }

  dimension: buyer_amount_usd {
    type: string
    sql: ${TABLE}.buyer_amount_usd ;;
    description: "buyer amount in USD"
  }

  dimension: receiver_amount {
    type: string
    sql: ${TABLE}.receiver_amount ;;
    description: "receiver amount"
  }

  dimension: receiver_amount_usd {
    type: string
    sql: ${TABLE}.receiver_amount_usd ;;
    description: "recevier amount in USD"
  }

  dimension: buyer_fixed_fee_lc {
    type: string
    sql: ${TABLE}.buyer_fixed_fee_lc ;;
    description: ""
  }

  dimension: buyer_fixed_fee_usd {
    type: string
    sql: ${TABLE}.buyer_fixed_fee_usd ;;
    description: ""
  }

  dimension: receiver_fixed_fee_lc {
    type: string
    sql: ${TABLE}.receiver_fixed_fee_lc ;;
    description: ""
  }

  dimension: receiver_fixed_fee_usd {
    type: string
    sql: ${TABLE}.receiver_fixed_fee_usd ;;
    description: ""
  }

  dimension: bool_is_currency_buyer_receiver_the_same {
    type: number
    sql: ${TABLE}.bool_is_currency_buyer_receiver_the_same ;;
    description: "boolean to indicate whether buyer currency and receiver currency"
  }

  dimension: tms_live_rate_buyer_currency_usd {
    type: string
    sql: ${TABLE}.tms_live_rate_buyer_currency_usd ;;
    description: ""
  }

  dimension: tms_live_rate_receiver_currency_usd {
    type: string
    sql: ${TABLE}.tms_live_rate_receiver_currency_usd ;;
    description: ""
  }

  dimension: tms_live_rate_buyer_receiver {
    type: string
    sql: ${TABLE}.tms_live_rate_buyer_receiver ;;
    description: ""
  }

  dimension: conversion_fx_impact_receiver_lc {
    type: string
    sql: ${TABLE}.conversion_fx_impact_receiver_lc ;;
    description: ""
  }

  dimension: conversion_fx_impact_receiver_usd {
    type: string
    sql: ${TABLE}.conversion_fx_impact_receiver_usd ;;
    description: ""
  }

  dimension: recalculated_provider_fx_rate {
    type: string
    sql: ${TABLE}.recalculated_provider_fx_rate ;;
    description: ""
  }

  dimension: total_costs_usd {
    type: string
    sql: ${TABLE}.total_costs_usd ;;
    description: ""
  }

  dimension: unrec_amount_usd {
    type: string
    sql: ${TABLE}.unrec_amount_usd ;;
    description: ""
  }

  dimension_group: buyer_created_at {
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
    description: ""
  }

  dimension_group: receiver_created_at {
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
    description: ""
  }

#}


##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

  measure: sum_buyer_fixed_fee_usd {
    type: sum
    description: "collection of all buyer fixed fees costs in USD, aggregated as a sum"
    sql: ${buyer_fixed_fee_usd} ;;
    value_format_name: currency_value_format
  }

  measure: sum_receiver_fixed_fee_usd {
    type: sum
    description: "collection of all receiver fixed fees costs in USD, aggregated as a sum"
    sql: ${receiver_fixed_fee_usd} ;;
    value_format_name: currency_value_format
  }

  measure: sum_total_cost_usd {
    type: sum
    description: "aggregated sum of all costs included in transactions in USD"
    sql: ${total_costs_usd} ;;
    value_format_name: currency_value_format
  }

  measure: sum_unreconciled_amount_usd {
    type: sum
    description: "aggregated sum of all unreconciled amounts in USD"
    sql: ${unrec_amount_usd} ;;
    value_format_name: currency_value_format
  }

  measure: sum_conversion_fx_impact_receiver_usd {
    type: sum
    description: "aggreagated fx conversion impact cost in USD"
    sql: ${conversion_fx_impact_receiver_usd} ;;
    value_format_name: currency_value_format
  }

#}

}
