view: dim_treasury_account {
  sql_table_name: "DBT_TREASURY"."DIM_TREASURY_ACCOUNT"
    ;;

  dimension: financial_account_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."FINANCIAL_ACCOUNT_ID" ;;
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

  dimension: financial_institution_id {
    type: number
    sql: ${TABLE}."FINANCIAL_INSTITUTION_ID" ;;
  }

  dimension: treasury_legal_entity_id {
    type: number
    hidden: yes
    sql: ${TABLE}."TREASURY_LEGAL_ENTITY_ID" ;;
  }

  dimension: currency_code {
    type: string
    sql: ${TABLE}."CURRENCY_CODE" ;;
  }

  dimension: currency_name {
    type: string
    sql: ${TABLE}."CURRENCY_NAME" ;;
  }

  dimension: iban {
    type: string
    sql: ${TABLE}."IBAN" ;;
  }

  dimension: account_use {
    type: string
    sql: ${TABLE}."ACCOUNT_USE" ;;
  }

  dimension: account_type {
    type: string
    sql: ${TABLE}."ACCOUNT_TYPE" ;;
  }

  dimension: swift {
    type: string
    sql: ${TABLE}."SWIFT" ;;
  }

  dimension: account_number {
    type: string
    sql: ${TABLE}."ACCOUNT_NUMBER" ;;
  }

  dimension: is_active {
    type: yesno
    sql: ${TABLE}."IS_ACTIVE" ;;
  }

  dimension: routing_number {
    type: string
    sql: ${TABLE}."ROUTING_NUMBER" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: total_transactions {
    type: number
    sql: ${TABLE}."TOTAL_TRANSACTIONS" ;;
  }

  dimension: total_transactions_before_opening_date {
    type: number
    sql: ${TABLE}."TOTAL_TRANSACTIONS_BEFORE_OPENING_DATE" ;;
  }

  dimension: total_transactions_after_closing_date {
    type: number
    sql: ${TABLE}."TOTAL_TRANSACTIONS_AFTER_CLOSING_DATE" ;;
  }

  dimension_group: opening {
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
    sql: CAST(${TABLE}."OPENING_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: closing {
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
    sql: CAST(${TABLE}."CLOSING_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: account_status {
    type: string
    sql: ${TABLE}."ACCOUNT_STATUS" ;;
  }

  measure: count {
    type: count
    drill_fields: [account_type, is_active, currency_name]
  }
}
