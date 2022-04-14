view: fact_payment_transactions {
  sql_table_name: "DBT_PAYMENTS"."FACT_PAYMENT_TRANSACTIONS" ;;

  #######################
  # DIMENSIONS
  #######################


  dimension: payment_transaction_id {
    primary_key: yes
    type: number
    #hidden:  yes
    sql: ${TABLE}."PAYMENT_TRANSACTION_ID" ;;
  }

  dimension: provider {
    type: string
    sql: ${TABLE}."PROVIDER" ;;
  }

  dimension: provider_ref {
    type: string
    sql: ${TABLE}."PROVIDER_REF" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension: account {
    type: number
    sql: ${TABLE}."ACCOUNT" ;;
  }

  dimension: amount {
    type: number
    sql: ${TABLE}."AMOUNT" ;;
  }

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: data {
    type: string
    sql: ${TABLE}."DATA" ;;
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

  dimension: fx_rate {
    type: number
    sql: ${TABLE}."FIXERIO_RATE" ;;
  }

   #######################
  # CUSTOM DIMENSIONS
  #######################

  #######################
  # MEASURES
  #######################

  measure: count {
    type: count
    drill_fields: []
  }

  measure: sum_transactions_amount {
    type: sum
    precision: 2
    sql: ${amount};;
    drill_fields: []
  }

  measure: count_distinct_accounts {
    type: count_distinct
    sql:  ${account} ;;
  }

  measure: count_distinct_currency {
    type: count_distinct
    sql:  ${currency} ;;
  }

}
