
view: fact_treasury_transactions {
  sql_table_name: "DBT_TREASURY"."FACT_TREASURY_TRANSACTIONS"
    ;;

  ################
  #---  SETS  ---#
  ################

  set: detail {
    fields: [creator_type, provider, creator_type, creator_email,reconciliation_id, is_reconciled_within_window]
  }

  ######################
  #---  dimensions  ---#
  ######################

  dimension: financial_transaction_id {
    type: number
    sql: ${TABLE}."FINANCIAL_TRANSACTION_ID" ;;
  }

  dimension: account_no {
    type: string
    sql: ${TABLE}."ACCOUNT_NO" ;;
  }

  dimension: amount {
    type: number
    sql: ${TABLE}."AMOUNT" ;;
  }

  dimension: counter_party_amount {
    type: number
    sql: ${TABLE}."COUNTER_PARTY_AMOUNT" ;;
  }

  dimension: counter_party_currency {
    type: string
    sql: ${TABLE}."COUNTER_PARTY_CURRENCY" ;;
  }

  dimension_group: created {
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }


  dimension_group: deleted {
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
    sql: CAST(${TABLE}."DELETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: creator_email {
    type: string
    sql: ${TABLE}."CREATOR_EMAIL" ;;
  }

  dimension: creator_type {
    type: string
    sql: ${TABLE}."CREATOR_TYPE" ;;
  }

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: direction {
    type: string
    sql: ${TABLE}."DIRECTION" ;;
  }

  dimension: fee {
    type: number
    sql: ${TABLE}."FEE" ;;
  }

  dimension: tax_fee {
    type: number
    sql: ${TABLE}."TAX_FEE"  ;;
  }

  dimension: financial_account_id {
    type: number
    sql: ${TABLE}."FINANCIAL_ACCOUNT_ID" ;;
  }

  dimension: provider {
    type: string
    sql: ${TABLE}."PROVIDER" ;;
  }

  dimension: provider_ref {
    type: string
    sql: ${TABLE}."PROVIDER_REF" ;;
  }

  dimension: reconciliation_id {
    type: number
    sql: ${TABLE}."RECONCILIATION_ID" ;;
  }

  dimension: usd_amount {
    type: number
    sql: round(${TABLE}."USD_AMOUNT",2) ;;
  }

  dimension: provider_fx_rate {
    type: number
    sql: ${TABLE}."PROVIDER_FX_RATE" ;;
  }

  dimension: is_last_transaction_per_financial_account {
    type: yesno
    sql: ${TABLE}."IS_LAST_TRANSACTION_PER_FINANCIAL_ACCOUNT" ;;
  }

  dimension: is_reconciled_within_window {
    type: yesno
    description: "The is_reconciled status 7 days after the reconciliation_created_at"
    sql: ${TABLE}.is_reconciled_within_window ;;
  }

  dimension_group: reconciliation_created_at {
    type: time
    description: "Reconciliation created_at date from 'deel_treasury.reconciliations'"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.reconciliation_created_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: uploaded_at {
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
    sql: CAST(${TABLE}."UPLOADED_AT" AS TIMESTAMP_NTZ) ;;
  }

  ####### MEASURES ######################################

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: count_reconciled_transactions {
    type: sum
    description: "Count of reconciled transactions (is_reconciled_within_window = true)"
    sql: iff(${is_reconciled_within_window} = 'Yes',1,0) ;;
    drill_fields: [detail*]
  }

  measure: percentage_reconciled_transactions {
    type: number
    value_format_name: percent_1
    description: "Percentage of reconciled transactions (count_reconciled_transactions / Total)"
    sql: ${count_reconciled_transactions}/${count} ;;
    drill_fields: [detail*]
  }

  measure: count_unreconciled_transactions {
    type: sum
    description: "Count of unreconciled transactions (is_reconciled_within_window = false)"
    sql: iff(${is_reconciled_within_window} = 'No',1,0) ;;
    drill_fields: [detail*]
  }

  measure: percentage_unreconciled_transactions {
    type: number
    value_format_name: percent_1
    description: "Percentage of unreconciled transactions (count_unreconciled_transactions / Total)"
    sql: ${count_unreconciled_transactions}/${count} ;;
    drill_fields: [detail*]
}}
