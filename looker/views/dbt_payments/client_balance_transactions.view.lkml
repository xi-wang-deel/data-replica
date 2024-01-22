view: client_balance_transactions {
  sql_table_name: "DBT_PAYMENTS"."CLIENT_BALANCE_TRANSACTIONS"
    ;;
  drill_fields: [client_balance_transaction_id]

  dimension: client_balance_transaction_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."CLIENT_BALANCE_TRANSACTION_ID" ;;
  }

  dimension: amount {
    type: number
    sql: ${TABLE}."AMOUNT" ;;
  }

  dimension: amount_usd {
    type: number
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    sql: ${TABLE}."AMOUNT_USD" ;;
  }

  dimension: notional_credit_base_rate {
    description: "Notional interest rate for credit balances for the given day and currency"
    type: number
    sql: ${TABLE}."NOTIONAL_CREDIT_BASE_RATE" ;;
  }

  dimension: notional_debit_base_rate {
    description: "Notional interest rate for debit balances for the given day and currency"
    type: number
    sql: ${TABLE}."NOTIONAL_DEBIT_BASE_RATE" ;;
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

  dimension: client_balance_transaction_oid {
    type: string
    sql: ${TABLE}."CLIENT_BALANCE_TRANSACTION_OID" ;;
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

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: idempotency_key {
    type: string
    sql: ${TABLE}."IDEMPOTENCY_KEY" ;;
  }

  dimension: item_id {
    type: number
    sql: ${TABLE}."ITEM_ID" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  ################
  #---MEASURES---#
  ################

  measure: count {
    type: count
    drill_fields: [client_balance_transaction_id]
  }

  measure: count_distinct_items {
    type: count_distinct
    sql:  ${item_id} ;;
    description: "Distinct count of item_id"
  }

  measure: count_distinct_organizations {
    type: count_distinct
    sql:  ${organization_id} ;;
    description: "Distinct count of organizations_id"
  }

  measure: sum_amount {
    type: sum
    precision: 2
    sql:  ${amount} ;;
    description: "Sum of the amount in the client balance transaction currency"
  }

  measure: sum_amount_in {
    type: sum
    precision: 2
    sql:  ${amount} ;;
    filters: [amount: ">=0"]
    description: "Sum of the money coming in to the client balance in the transaction currency"
  }

  measure: sum_amount_out {
    type: sum
    precision: 2
    sql:  ${amount} ;;
    filters: [amount: "<0"]
    description: "Sum of the money going out from the client balance in the transaction currency"
  }

  measure: sum_amount_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    sql:  ${amount_usd} ;;
    description: "Sum of the amount converted to USD"
  }

  measure: sum_amount_in_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    sql:  ${amount_usd} ;;
    filters: [amount_usd: ">=0"]
    description: "Sum of the money coming in to the client balance converted to USD"
  }

  measure: sum_amount_out_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    sql:  ${amount_usd} ;;
    filters: [amount_usd: "<0"]
    description: "Sum of the money going out from the client balance converted to USD"
  }

}
