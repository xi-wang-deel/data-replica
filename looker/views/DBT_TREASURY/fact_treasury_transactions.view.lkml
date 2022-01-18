view: fact_treasury_transactions {
  sql_table_name: "DBT_TREASURY"."FACT_TREASURY_TRANSACTIONS"
    ;;

  dimension: financial_transaction_id {
    type: number
    primary_key: yes
    hidden: yes
    sql: ${TABLE}."FINANCIAL_TRANSACTION_ID" ;;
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

  measure: amount {
    type: sum
    sql: ${TABLE}."AMOUNT" ;;
  }

  measure: usd_amount {
    type: sum
    sql: ${TABLE}."USD_AMOUNT" ;;
  }

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: creator_type {
    type: string
    sql: ${TABLE}."CREATOR_TYPE" ;;
  }

  dimension: creator_email {
    type: string
    sql: ${TABLE}."CREATOR_EMAIL" ;;
  }

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: provider_ref {
    type: string
    sql: ${TABLE}."PROVIDER_REF" ;;
  }

  dimension: provider {
    type: string
    sql: ${TABLE}."PROVIDER" ;;
  }

  dimension: financial_account_id {
    type: number
    sql: ${TABLE}."FINANCIAL_ACCOUNT_ID" ;;
  }

  dimension: account_no {
    type: string
    sql: ${TABLE}."ACCOUNT_NO" ;;
  }

  dimension: direction {
    type: string
    sql: ${TABLE}."DIRECTION" ;;
  }

  measure: count {
    type: count
    drill_fields: [creator_type, provider, creator_type, creator_email]
  }
}
