view: rpt_treasury_financial_accounts {
  sql_table_name:
    -- if dev -- dev_analytics.rpt_treasury.rpt_treasury_financial_accounts
    -- if prod -- analytics.rpt_treasury.rpt_treasury_financial_accounts
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ANTONIN_JANMOT' ;;
## Created date:11/21/23;;
## Updated date:11/21/23;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: financial_account_id {
    type: number
    value_format_name: id
    group_label: " IDs"
    primary_key: yes
    sql: ${TABLE}.financial_account_id ;;
    description: "financial account id unique to an entity"
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
    hidden: yes
    description: "Account internal name"
  }

  dimension: display_name {
    type: string
    sql: ${TABLE}.display_name ;;
    hidden: yes
    description: "Shows the LE display name"
  }

  dimension: account_status {
    type: string
    sql: ${TABLE}.account_status ;;
    hidden: yes
    description: "current account status; active, close, inactive"
  }

  dimension: currency_code {
    type: string
    sql: ${TABLE}.currency_code ;;
    hidden: yes
    description: "Unique identifier for the currecy of the account"
  }

  dimension: provider {
    type: string
    sql: ${TABLE}.provider ;;
    hidden: yes
    description: "financial provider"
  }

  dimension: quality_issues {
    type: string
    sql: ${TABLE}.quality_issues ;;
    description: "List of issues that are turning the boolean quality_control false."
  }

  dimension: count_not_null_opening_balance_local_currency {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.count_not_null_opening_balance_local_currency ;;
    group_label: " Balances"
    description: "Count of balances that are not null. This is used to compare with how many balances that the account should have (DATE_DIFF_CURRENT_OPENING_DATE)."
  }

  dimension: date_diff_current_opening_date {
    type: number
    sql: ${TABLE}.date_diff_current_opening_date ;;
    description: "Count of days that the account is/was open. This is used to compare with the number of not null opening balances (COUNT_NOT_NULL_OPENING_BALANCE_LOCAL_CURRENCY)."
  }

  dimension: count_of_missing_balances {
    type: number
    sql: ${TABLE}.count_of_missing_balances ;;
    group_label: " Balances"
    description: "The difference between date_diff_current_opening_date and count_not_null_opening_balance_local_currency."
  }

  dimension: balance_diff_total {
    type: number
    sql: ${TABLE}.balance_diff_total ;;
    group_label: " Balances"
    description: "Sum of balance_diff from fact_treasury_account_balance_diffs. The balance_diff is calculated as 'balance[D0] - balance[D+1] - net amount (Sum of transactions)'."
    value_format_name: decimal_1
  }

  dimension: balance_diff_2021 {
    type: number
    sql: ${TABLE}.balance_diff_2021 ;;
    group_label: " Balances"
    description: "Sum of balance_diff in 2021."
    value_format_name: decimal_1
  }

  dimension: balance_diff_2022 {
    type: number
    sql: ${TABLE}.balance_diff_2022 ;;
    group_label: " Balances"
    description: "Sum of balance_diff in 2022"
    value_format_name: decimal_1
  }

  dimension: balance_diff_2023 {
    type: number
    sql: ${TABLE}.balance_diff_2023 ;;
    group_label: " Balances"
    description: "Sum of balance_diff in 2023"
    value_format_name: decimal_1
  }

  dimension: balance_diff_2024 {
    type: number
    sql: ${TABLE}.balance_diff_2024 ;;
    group_label: " Balances"
    description: "Sum of balance_diff in 2024"
    value_format_name: decimal_1
  }

  dimension: balance_diff_2025 {
    type: number
    sql: ${TABLE}.balance_diff_2025 ;;
    group_label: " Balances"
    description: "Sum of balance_diff in 2025"
    value_format_name: decimal_1
  }

  dimension: balance_diff_op_202401 {
    type: number
    sql: ${TABLE}.balance_diff_op_202401 ;;
    group_label: " Balances"
    description: "Sum of balance_diff between account opening date and balance_at < '2024-01-01'"
    value_format_name: decimal_1
  }

  dimension: balance_diff_q1_2025 {
    type: number
    sql: ${TABLE}.balance_diff_q1_2025 ;;
    group_label: " Balances"
    description: "Sum of balance_diff between account opening date and balance_at between '2025-01-01' and '2025-03-31'"
    value_format_name: decimal_1
  }

  dimension: balance_diff_q2_2025 {
    type: number
    sql: ${TABLE}.balance_diff_q2_2025 ;;
    group_label: " Balances"
    description: "Sum of balance_diff between account opening date and balance_at between '2025-04-01' and '2025-06-30'"
    value_format_name: decimal_1
  }

  dimension: balance_diff_q3_2025 {
    type: number
    sql: ${TABLE}.balance_diff_q3_2025 ;;
    group_label: " Balances"
    description: "Sum of balance_diff between account opening date and balance_at between '2025-07-01' and '2025-09-30'"
    value_format_name: decimal_1
  }

  dimension: balance_diff_q4_2025 {
    type: number
    sql: ${TABLE}.balance_diff_q4_2025 ;;
    group_label: " Balances"
    description: "Sum of balance_diff between account opening date and balance_at between '2025-10-01' and '2025-12-31'"
    value_format_name: decimal_1
  }

  dimension: balances_after_closing_date {
    type: number
    sql: ${TABLE}.balances_after_closing_date ;;
    group_label: " Balances"
    description: "Count of balances after the account closing date. It should be 0."
  }

  dimension: treasury_transactions_before_opening_date {
    type: number
    sql: ${TABLE}.treasury_transactions_before_opening_date ;;
    group_label: " Transactions"
    description: ""
  }

  dimension: treasury_transactions_after_closing {
    type: number
    sql: ${TABLE}.treasury_transactions_after_closing ;;
    group_label: " Transactions"
    description: "Count of TMS transactions after the account closing date. It should be 0."
  }

  dimension: count_transactions {
    type: number
    sql: ${TABLE}.count_transactions ;;
    group_label: " Transactions"
    description: "Total transactions from TMS."
  }

  dimension: transactions_before_op_date {
    type: number
    sql: ${TABLE}.transactions_before_op_date ;;
    group_label: " Transactions"
    description: "Count of TMS transactions before the opening date. It should be 0."
  }

  dimension: total_balances_before_opening_date {
    type: number
    sql: ${TABLE}.total_balances_before_opening_date ;;
    group_label: " Balances"
    description: "Count of balances before the opening date. It should be 0."
  }

  dimension: percentage_locked_months {
    type: number
    sql: ${TABLE}.percentage_locked_months ;;
    value_format_name: percent_1
    description: "Percentage of months the account was locked"
  }

  dimension: first_balance_type {
    type: string
    sql: ${TABLE}.first_balance_type ;;
    description: "Indicates if the first balance is zero. It will be N/A if balance is before 2021-01-01"
  }

  dimension: last_balance_type {
    type: string
    sql: ${TABLE}.last_balance_type ;;
    description: "Indicates if last balance is zero. It will be N/A if account is not closed"
  }

  dimension: quality_control_flag {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.quality_control_flag ;;
    description: "Boolean that indicates if the metrics (balances, transactions, balance diff) are reliable. This is the source of truth that finance uses to review accounts."
  }

  dimension: is_finance_analytics_tracked {
    type: yesno
    group_label: " Booleans"
    description: " Exclude financial accounts the finance analytics team is not tracking."
    sql: ${TABLE}.is_finance_analytics_tracked;;
  }

  dimension: is_deel_scope {
    type: yesno
    group_label: " Booleans"
    description: " Exclude financial accounts not in Deel's scope."
    sql: ${TABLE}.is_deel_scope;;
  }

  dimension_group: opening_date {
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
    sql: ${TABLE}.opening_date ;;
    hidden: yes
    description: "from financial_account"
  }

  dimension_group: closing_date {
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
    sql: ${TABLE}.closing_date ;;
    hidden: yes
    description: "from financial_account"
  }

  dimension_group: first_missing_balance_at {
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
    sql: ${TABLE}.first_missing_balance_at ;;
    description: "First date where the financial account closing_balance is null"
  }

  dimension_group: min_unlocked {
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
    sql: ${TABLE}.min_unlocked_month ;;
    description: "The first month the account is unlocked (is_locked = false). Locked accounts are those with reliable amounts."
  }

  dimension_group: start_balance_diff_at {
    type: time
    timeframes: [
      raw,
      time,
      date
    ]
    sql: ${TABLE}.start_balance_diff_at ;;
    description: ""
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: yes
    type: count
  }

#}

}
