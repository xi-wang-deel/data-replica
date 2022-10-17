view: fact_last_treasury_balance_per_day {
  sql_table_name: "DBT_TREASURY"."FACT_LAST_TREASURY_BALANCE_PER_DAY"
    ;;

  dimension: balance {
    type: number
    sql: ${TABLE}."BALANCE" ;;
  }

  dimension: balance_id {
    type: number
    sql: ${TABLE}."BALANCE_ID" ;;
  }

  dimension: balance_monthly_phase {
    type: string
    sql: ${TABLE}."BALANCE_MONTHLY_PHASE" ;;
  }

  dimension: balance_usd {
    type: number
    sql: ${TABLE}."BALANCE_USD" ;;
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
    sql: ${TABLE}.CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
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

  dimension_group: date {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."DATE" ;;
  }

  dimension: financial_account_id {
    type: number
    sql: ${TABLE}."FINANCIAL_ACCOUNT_ID" ;;
  }

  dimension: financial_account_key {
    type: string
    sql: ${TABLE}."FINANCIAL_ACCOUNT_KEY" ;;
  }

  dimension: fx_rate {
    type: number
    sql: ${TABLE}."FX_RATE" ;;
  }

  dimension: max_month_balance {
    type: yesno
    sql: ${TABLE}."MAX_MONTH_BALANCE" ;;
  }

  dimension: min_month_balance {
    type: yesno
    sql: ${TABLE}."MIN_MONTH_BALANCE" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: provider {
    type: string
    sql: ${TABLE}."PROVIDER" ;;
  }

  measure: count {
    type: count
    drill_fields: [name]
  }
}
