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

  dimension: balance_id_financial_account_id_date {
    type: string
    primary_key: yes
    sql: concat(coalesce(${balance_id},0), coalesce(${financial_account_id},0), ${delayed_date}) ;;
  }

  dimension: balance_usd {
    type: number
    sql: ${TABLE}."BALANCE_USD" ;;
  }

  dimension: creator_type {
    type: string
    sql: ${TABLE}."CREATOR_TYPE" ;;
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
    type: count_distinct
    sql: ${balance_id_financial_account_id_date} ;;
  }

  measure: total_balance_usd {
    type: sum
    sql: ${balance_usd} ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: total_missing_or_late_balances {
    type: count_distinct
    sql: iff(${balance_creation_status} = 'missing_balance'
            OR ${balance_creation_status} = 'balance_created_after_reference_date_after_7_or_more_days',${balance_id_financial_account_id_date},null) ;;
  }

  measure: total_on_time_balances {
    type: number
    sql: ${count} - ${total_missing_or_late_balances};;
  }

  measure: percentage_missing_or_late_balances {
    type: number
    value_format_name: percent_0
    sql: DIV0(${total_missing_or_late_balances},${count});;
  }
}
