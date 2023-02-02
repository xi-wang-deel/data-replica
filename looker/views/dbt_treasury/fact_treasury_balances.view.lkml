view: fact_treasury_balances {
  sql_table_name: "DBT_TREASURY"."FACT_TREASURY_BALANCES"
    ;;

  dimension: balance_id {
    type: number
    primary_key: yes
    hidden: yes
    sql: ${TABLE}."BALANCE_ID" ;;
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

  dimension: creator_email {
    type: string
    sql: ${TABLE}."CREATOR_EMAIL" ;;
  }

  dimension: creator_type {
    type: string
    sql: ${TABLE}."CREATOR_TYPE" ;;
  }

  dimension: financial_account_id {
    type: number
    hidden: yes
    sql: ${TABLE}."FINANCIAL_ACCOUNT_ID" ;;
  }

  measure: balance {
    type: sum
    sql: ${TABLE}."BALANCE" ;;
  }

  measure: usd_balance {
    type: sum
    sql: ${TABLE}."USD_BALANCE" ;;
  }

  dimension: provider {
    type: string
    sql: ${TABLE}."PROVIDER" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: is_last_balance_of_day {
    type: yesno
    sql: ${TABLE}."IS_LAST_BALANCE_OF_DAY" ;;
  }

  measure: count {
    type: count
    drill_fields: [creator_type, creator_email, balance]
  }
}
