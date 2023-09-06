view: fact_treasury_account_balance_diffs {
  sql_table_name: "DBT_TREASURY"."FACT_TREASURY_ACCOUNT_BALANCE_DIFFS"
    ;;

  dimension: balance_diff {
    type: number
    group_label: "Balances"
    value_format_name: decimal_0
    description: "open_close_diff minus the total amount transacted for the record"
    sql: ${TABLE}."BALANCE_DIFF" ;;
  }

  dimension: balance_diff_id {
    type: string
    group_label: "IDs"
    primary_key: yes
    description: "surrogate unique key generated from financial_account_id and date"
    sql: ${TABLE}."BALANCE_DIFF_ID" ;;
  }

  dimension: close_open_diff {
    type: number
    group_label: "Balances"
    value_format_name: decimal_0
    description: "closing_balance_local_currency minus opening_balance_local_currency"
    sql: ${TABLE}."CLOSE_OPEN_DIFF" ;;
  }

  dimension: percentage_of_total {
    type: number
    group_label: "Custom Dimensions"
    value_format_name: percent_0
    description: "closing_balance_local_currency minus opening_balance_local_currency"
    sql: DIV0(${balance_diff},${close_open_diff}) ;;
  }

  dimension: closing_balance_local_currency {
    type: number
    group_label: "Balances"
    value_format_name: decimal_0
    description: "closing balance in local currency"
    sql: ${TABLE}."CLOSING_BALANCE_LOCAL_CURRENCY" ;;
  }

  dimension_group: balance_at {
    type: time
    description: "date that treasury balances are recorded"
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."BALANCE_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: diff_balance_at_and_current_date{
    type: number
    group_label: "Custom Dimensions"
    label: "Diff: Balance Date - Current Date"
    description: "difference between the Balance date and the current date"
    sql: datediff(day, ${balance_at_date}, current_date()) ;;
  }

  dimension: financial_account_id {
    type: number
    group_label: "IDs"
    description: "unique financial account id"
    sql: ${TABLE}."FINANCIAL_ACCOUNT_ID" ;;
  }

  dimension: incoming_amount {
    type: number
    group_label: "Balances"
    value_format_name: decimal_0
    description: "dollar amount of incoming transactions"
    sql: ${TABLE}."INCOMING_AMOUNT" ;;
  }

  dimension: opening_balance_local_currency {
    type: number
    group_label: "Balances"
    value_format_name: decimal_0
    description: "opening balance in local currency"
    sql: ${TABLE}."OPENING_BALANCE_LOCAL_CURRENCY" ;;
  }

  dimension: outgoing_amount {
    type: number
    group_label: "Balances"
    value_format_name: decimal_0
    description: "dollar amount of outgoing transactions"
    sql: ${TABLE}."OUTGOING_AMOUNT" ;;
  }

  dimension: tms_balance_diff {
    type: number
    group_label: "Balances"
    value_format_name: decimal_0
    description: "treasury management system balance difference"
    sql: ${TABLE}."TMS_BALANCE_DIFF" ;;
  }

  dimension: tms_transactions_sum {
    type: number
    group_label: "Balances"
    value_format_name: decimal_0
    description: "treasury management system transaction sum"
    sql: ${TABLE}."TMS_TRANSACTIONS_SUM" ;;
  }

  dimension: total_incoming_is_reconciled {
    type: number
    group_label: "Aggregation"
    description: "aggregated count of incoming transactions that have been reconciled"
    sql: ${TABLE}."TOTAL_INCOMING_IS_RECONCILED" ;;
  }

  dimension: total_incoming_transactions {
    type: number
    group_label: "Aggregation"
    description: "aggregated count of transactions incoming"
    sql: ${TABLE}."TOTAL_INCOMING_TRANSACTIONS" ;;
  }

  dimension: total_is_reconciled {
    type: number
    group_label: "Aggregation"
    description: "aggregated count of both incoming and outgoing transactions that have been reconciled"
    sql: ${TABLE}."TOTAL_IS_RECONCILED" ;;
  }

  dimension: total_is_not_reconciled {
    type: number
    group_label: "Aggregation"
    description: "aggregated count of both incoming and outgoing transactions that have been not reconciled"
    sql: ${total_transactions} - ${total_is_reconciled};;
  }

  dimension: percentage_of_is_reconciled {
    type: number
    group_label: "Aggregation"
    value_format_name: percent_0
    description: "Total is reconceiled / Total Transactions"
    sql:DIV0(${total_is_reconciled},${total_transactions});;
  }

  dimension: total_outgoing_is_reconciled {
    type: number
    group_label: "Aggregation"
    description: "aggregated count of outgoing transactions that have been reconciled"
    sql: ${TABLE}."TOTAL_OUTGOING_IS_RECONCILED" ;;
  }

  dimension: total_outgoing_transactions {
    type: number
    group_label: "Aggregation"
    description: "aggregated count of transactions outgoing"
    sql: ${TABLE}."TOTAL_OUTGOING_TRANSACTIONS" ;;
  }

  dimension: total_transactions {
    type: number
    group_label: "Aggregation"
    description: "on any given day, a financial_account_id may have many transactions. This is counting how many transactions the account had, and it is agg per direction (incoming or outgoing)"
    sql: ${TABLE}."TOTAL_TRANSACTIONS" ;;
  }

  dimension: net_amount {
    type: number
    group_label: "Balances"
    value_format_name: decimal_0
    description: "total amount transacted and can be incoming or outgoing. Amount in local currency (LC) or USD. This is incoming minus outgoing"
    sql: ${TABLE}."NET_AMOUNT" ;;
  }

  dimension: is_end_of_month {
    type: yesno
    group_label: "Boolean"
    description: "Bool if the balance_at is the last day of month"
    sql: LAST_DAY(${balance_at_raw}) = ${balance_at_raw};;
  }

  dimension: is_balance_current_month {
    type: yesno
    group_label: "Boolean"
    description: "Bool if the balance_at is in current month"
    sql: date_trunc(month, ${balance_at_raw}) = date_trunc(month, current_date());;
  }

  measure: count {
    type: count
    drill_fields: []
  }

  measure: count_not_reconceiled {
    type: sum
    description: "Sum of not reconciled transactions"
    sql:${total_is_not_reconciled} ;;
  }

  measure: sum_opening_balance_local_currency {
    type: sum
    value_format_name: decimal_0
    description: "Sum of opening balance in local currency"
    sql: ${opening_balance_local_currency} ;;
  }

  measure: sum_closing_balance_local_currency {
    type: sum
    value_format_name: decimal_0
    description: "Sum of closing balance in local currency"
    sql: ${closing_balance_local_currency} ;;
  }

  measure: count_not_null_opening_balance_local_currency {
    type: sum
    description: "Count of not null opening balances"
    value_format_name: decimal_0
    sql: iff(${opening_balance_local_currency} is not null, 1, 0) ;;
  }

  measure: count_not_null_closing_balance_local_currency {
    type: sum
    description: "Count of not null closing balances"
    value_format_name: decimal_0
    sql: iff(${closing_balance_local_currency} is not null, 1, 0) ;;
  }
}
