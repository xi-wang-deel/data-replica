view: fact_treasury_missing_balances {
  sql_table_name: "DBT_TREASURY"."FACT_TREASURY_MISSING_BALANCES"
    ;;

  dimension: balance_creation_status {
    type: string
    sql: ${TABLE}."BALANCE_CREATION_STATUS" ;;
  }

  dimension: balance_creation_status_agg {
    type: string
    sql: ${TABLE}."BALANCE_CREATION_STATUS_AGG" ;;
  }

  dimension: balance_id {
    type: number
    sql: ${TABLE}."BALANCE_ID" ;;
  }

  dimension: balance_usd {
    type: number
    sql: ${TABLE}."BALANCE_USD" ;;
  }

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension_group: delayed {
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
    sql: CAST(${TABLE}."DELAYED_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: financial_account_id {
    type: number
    sql: ${TABLE}."FINANCIAL_ACCOUNT_ID" ;;
  }

  dimension: has_missing_balance {
    type: yesno
    sql: ${TABLE}."HAS_MISSING_BALANCE" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }

  measure: total_balance_usd {
    type: sum
    sql: ${balance_usd} ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: total_missing_or_late_balances {
    type: sum
    sql: iff(${balance_creation_status_agg} = 'balance_not_ok',1,0) ;;
  }

  measure: percentage_missing_or_late_balances {
    type: number
    value_format_name: percent_1
    sql: ${total_missing_or_late_balances}/${count};;
  }
}
