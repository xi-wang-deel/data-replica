view: fact_invoices {
  sql_table_name: "DBT_POSTGRES_RDS"."FACT_INVOICES"
    ;;

  dimension: actual_amount_paid {
    type: number
    value_format_name: id
    sql: ${TABLE}."ACTUAL_AMOUNT_PAID" ;;
  }

  dimension: adjustment {
    type: number
    sql: ${TABLE}."ADJUSTMENT" ;;
  }

  dimension: amount {
    type: number
    sql: ${TABLE}."AMOUNT" ;;
  }

  dimension: amount_usd {
    type: number
    sql: ${TABLE}."AMOUNT_USD" ;;
  }

  dimension: approval_required_reason {
    type: string
    sql: ${TABLE}."APPROVAL_REQUIRED_REASON" ;;
  }

  dimension: automation_rule_id {
    type: number
    sql: ${TABLE}."AUTOMATION_RULE_ID" ;;
  }

  dimension: autopay_rule_id {
    type: number
    sql: ${TABLE}."AUTOPAY_RULE_ID" ;;
  }

  dimension: beneficiary_details {
    type: string
    sql: ${TABLE}."BENEFICIARY_DETAILS" ;;
  }

  dimension: cancellation_reason {
    type: string
    sql: ${TABLE}."CANCELLATION_REASON" ;;
  }

  dimension_group: cancelled {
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
    sql: CAST(${TABLE}."CANCELLED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: charge_back {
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
    sql: CAST(${TABLE}."CHARGE_BACK" AS TIMESTAMP_NTZ) ;;
  }

  dimension: client_profile_id {
    type: number
    sql: ${TABLE}."CLIENT_PROFILE_ID" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: contractor_profile_id {
    type: number
    sql: ${TABLE}."CONTRACTOR_PROFILE_ID" ;;
  }

  dimension: contractor_tx_id {
    type: number
    sql: ${TABLE}."CONTRACTOR_TX_ID" ;;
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
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension: created_date_category {
    type: string
    sql: ${TABLE}."CREATED_DATE_CATEGORY" ;;
  }

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: currency_rates {
    type: string
    sql: ${TABLE}."CURRENCY_RATES" ;;
  }

  dimension: deel_fee {
    type: number
    sql: ${TABLE}."DEEL_FEE" ;;
  }

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: eor_team_id {
    type: number
    sql: ${TABLE}."EOR_TEAM_ID" ;;
  }

  dimension: exchange_fee {
    type: number
    sql: ${TABLE}."EXCHANGE_FEE" ;;
  }

  dimension: exchange_fees {
    type: string
    sql: ${TABLE}."EXCHANGE_FEES" ;;
  }

  dimension: external_transaction_id {
    type: string
    sql: ${TABLE}."EXTERNAL_TRANSACTION_ID" ;;
  }

  dimension: fee {
    type: number
    sql: ${TABLE}."FEE" ;;
  }

  dimension: filename {
    type: string
    sql: ${TABLE}."FILENAME" ;;
  }

  dimension_group: first_due {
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
    sql: CAST(${TABLE}."FIRST_DUE_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: invoice_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."INVOICE_ID" ;;
  }

  dimension: invoice_oid {
    type: string
    sql: ${TABLE}."INVOICE_OID" ;;
  }

  dimension: real_invoice_id {
    type: number
    sql: ${TABLE}."REAL_INVOICE_ID" ;;
  }

  dimension: is_auto {
    type: yesno
    sql: ${TABLE}."IS_AUTO" ;;
  }

  dimension: is_early_paid {
    type: yesno
    sql: ${TABLE}."IS_EARLY_PAID" ;;
  }

  dimension: is_paid_to_contractor {
    type: yesno
    sql: ${TABLE}."IS_PAID_TO_CONTRACTOR" ;;
  }

  dimension_group: issued {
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
    sql: CAST(${TABLE}."ISSUED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: last_due {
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
    sql: CAST(${TABLE}."LAST_DUE_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: money_received {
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
    sql: ${TABLE}."MONEY_RECEIVED_AT" ;;
  }

  dimension_group: paid {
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
    sql: ${TABLE}."PAID_AT" ;;
  }

  dimension: payment_amount {
    type: number
    sql: ${TABLE}."PAYMENT_AMOUNT" ;;
  }

  dimension: payment_currency {
    type: string
    sql: ${TABLE}."PAYMENT_CURRENCY" ;;
  }

  dimension: payment_fees {
    type: string
    sql: ${TABLE}."PAYMENT_FEES" ;;
  }

  dimension: payment_method {
    type: string
    sql: ${TABLE}."PAYMENT_METHOD" ;;
  }

  dimension: payment_method_fees {
    type: string
    sql: ${TABLE}."PAYMENT_METHOD_FEES" ;;
  }

  dimension: payment_method_id {
    type: number
    sql: ${TABLE}."PAYMENT_METHOD_ID" ;;
  }

  dimension: payments_transaction_id {
    type: number
    sql: ${TABLE}."PAYMENTS_TRANSACTION_ID" ;;
  }

  dimension_group: period_end {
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
    sql: ${TABLE}."PERIOD_END" ;;
  }

  dimension_group: period_start {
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
    sql: ${TABLE}."PERIOD_START" ;;
  }

  dimension: preserve {
    type: yesno
    sql: ${TABLE}."PRESERVE" ;;
  }

  dimension: reactivated_invoice_id {
    type: number
    sql: ${TABLE}."REACTIVATED_INVOICE_ID" ;;
  }

  dimension: ref {
    type: string
    sql: ${TABLE}."REF" ;;
  }

  dimension_group: released_by {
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
    sql: CAST(${TABLE}."RELEASED_BY_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: team_id {
    type: number
    sql: ${TABLE}."TEAM_ID" ;;
  }

  dimension: terminate_contract_after_payment {
    type: yesno
    sql: ${TABLE}."TERMINATE_CONTRACT_AFTER_PAYMENT" ;;
  }

  dimension: transaction_id {
    type: number
    sql: ${TABLE}."TRANSACTION_ID" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension_group: updated {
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
    sql: ${TABLE}."UPDATED_AT" ;;
  }

  ################
  ### MEASURES ###
  ################

  measure: count {
    type: count
    drill_fields: [invoice_id,issued_date,first_due_date,paid_date,type,status,amount_usd]
  }

  measure: sum_amount {
    type: sum
    sql:  ${amount} ;;
  }

  measure: sum_amount_usd {
    type: sum
    value_format: "$0.00"
    sql:  ${amount_usd} ;;
  }
}
