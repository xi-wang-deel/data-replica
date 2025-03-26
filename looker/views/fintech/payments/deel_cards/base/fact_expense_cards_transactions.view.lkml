view: fact_expense_cards_transactions {
  sql_table_name:
  -- if dev -- dev_analytics.payments.fact_expense_cards_transactions
  -- if prod -- analytics.payments.fact_expense_cards_transactions
  ;;

  ##################
  #---VIEW ADMIN---#
  ##################

  ## Owner: Marc Ballbé
  ## Created date: 2025-03-25
  ## Updated date: 2025-03-25
  ## Description: Contains all pay in and pay out transactions related to Expense Cards


  ##################
  #---DIMENSIONS---#
  ##################

  #{

  dimension: amount {
    type: number
    sql: ${TABLE}.amount ;;
    description: "Amount of transaction"
  }

  dimension: amount_usd {
    type: number
    sql: ${TABLE}.amount_usd ;;
    description: "USD equivalent of local amount"
  }

  dimension: conversion_rate {
    type: number
    sql: ${TABLE}.conversion_rate ;;
    description: "FX rate applied to compute amount_usd"
  }

  dimension_group: created {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "Record created_at timestamp"
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "Currency of transaction"
  }

  dimension: deel_card_tx_id {
    type: string
    sql: ${TABLE}.deel_card_tx_id ;;
    description: "Corresponding record ID of cards service if employee wallet funding/withdrawal"
  }

  dimension: invoice_id {
    type: string
    sql: ${TABLE}.invoice_id ;;
    description: "Corresponding record ID of invoice if legal entity wallet funding"
  }

  dimension: legal_entity_id {
    type: string
    sql: ${TABLE}.legal_entity_id ;;
    description: "ID of legal entity associated with the transaction"
  }

  dimension: payout_id {
    type: string
    sql: ${TABLE}.payout_id ;;
    description: "ID of payout/withdrawal to client"
  }

  dimension: profile_id {
    type: string
    sql: ${TABLE}.profile_id ;;
    description: "Profile ID of the employee performing the transaction"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Status of transaction"
  }

  dimension: transaction_id {
    type: string
    sql: ${TABLE}.transaction_id ;;
    description: "Transaction ID. System public ID"
  }

  dimension: transaction_type {
    type: string
    sql: ${TABLE}.transaction_type ;;
    description: "Type of transaction (pay_in, pay_out)"
  }

  dimension_group: updated {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.updated_at ;;
  }

  #}

  #################
  #--- MEASURES ---#
  #################

  #{

  measure: count_transactions {
    type: count
    description: "Count of Transactions"
  }

  measure: count_legal_entities {
    type: count_distinct
    sql: ${legal_entity_id} ;;
    description: "Count of Legal Entities using Expense Cards"
  }

  measure: count_employees {
    type: count_distinct
    sql: ${profile_id} ;;
    description: "Count of Employees using Expense Cards"
  }

  measure: sum_amount_local_currency {
    type: sum
    sql: ${amount} ;;
    description: "Sum of transaction amount in local currency"
  }

  measure: sum_amount_usd {
    type: sum
    sql: ${amount_usd} ;;
    description: "Sum of transaction amount in USD"
    value_format_name: usd_0
  }

  #}


}
