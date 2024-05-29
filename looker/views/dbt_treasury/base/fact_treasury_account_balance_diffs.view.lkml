view: fact_treasury_account_balance_diffs {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_treasury.fact_treasury_account_balance_diffs
    -- if prod -- analytics.dbt_treasury.fact_treasury_account_balance_diffs
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:12/13/23;;
## Updated date:12/13/23;;
## Description:'Capturing treasury account balance differences';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: balance_diff_id {
    type: string
    group_label: " IDs"
    primary_key: yes
    sql: ${TABLE}.balance_diff_id ;;
    description: "surrogate unique key generated from financial_account_id and date"
  }

  dimension: financial_account_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.financial_account_id ;;
    description: "TMS Financial account ID"
  }

  dimension: currency_code {
    type: string
    sql: ${TABLE}.currency_code ;;
    description: "Financial Account currency code"
  }

  dimension: opening_balance_local_currency {
    type: number
    value_format_name: decimal_0
    group_label: " Local Currency"
    sql: ${TABLE}.opening_balance_local_currency ;;
    description: "opening balance in local currency"
  }

  dimension: opening_balance_usd {
    type: number
    value_format_name: decimal_0
    group_label: " USD"
    sql: ${TABLE}.opening_balance_usd ;;
    description: "closing balance in USD"
  }

  dimension: closing_balance_local_currency {
    type: number
    value_format_name: decimal_0
    group_label: " Local Currency"
    sql: ${TABLE}.closing_balance_local_currency ;;
    description: "closing balance in local currency  "
  }

  dimension: closing_balance_usd {
    type: number
    value_format_name: decimal_0
    group_label: " USD"
    sql: ${TABLE}.closing_balance_usd ;;
    description: "opening balance in USD"
  }

  dimension: closing_balance_usd_autofill {
    type: number
    value_format_name: decimal_0
    group_label: " USD"
    sql: ${TABLE}.closing_balance_usd_autofill ;;
    description: "Opening balance in USD, in case of missing balances, it autofill with the previous balance "
  }

  dimension: interest_credit_rate {
    type: number
    value_format_name: percent_2
    group_label: " Notional Pool"
    sql: ${TABLE}.interest_credit_rate ;;
    description: "Annual interest used to calculate credits in notional pool accounts"
  }

  dimension: interest_debit_rate {
    type: string
    value_format_name: percent_2
    group_label: " Notional Pool"
    sql: ${TABLE}.interest_debit_rate ;;
    description: "Annual interest used to calculate debits in notional pool accounts"
  }

  dimension: notional_pool_interest_usd {
    type: number
    value_format_name: decimal_2
    group_label: " Notional Pool"
    sql: ${TABLE}.notional_pool_interest_usd ;;
    description: "Net daily notional pool interest earned                "
  }

  dimension: close_open_diff {
    type: number
    value_format_name: decimal_0
    group_label: "Balances"
    sql: ${TABLE}.close_open_diff ;;
    description: "closing_balance_local_currency minus opening_balance_local_currency"
  }

  dimension: incoming_amount {
    type: number
    value_format_name: decimal_0
    group_label: " Local Currency"
    sql: ${TABLE}.incoming_amount ;;
    description: "dollar amount of incoming transactions"
  }

  dimension: outgoing_amount {
    type: number
    value_format_name: decimal_0
    group_label: " Local Currency"
    sql: ${TABLE}.outgoing_amount ;;
    description: "dollar amount of outgoing transactions"
  }

  dimension: total_incoming_transactions {
    type: number
    group_label: " Transactions"
    sql: ${TABLE}.total_incoming_transactions ;;
    description: "aggregated count of transactions incoming"
  }

  dimension: total_outgoing_transactions {
    type: number
    group_label: " Transactions"
    sql: ${TABLE}.total_outgoing_transactions ;;
    description: "aggregated count of transactions outgoing"
  }

  dimension: total_transactions {
    type: number
    group_label: " Transactions"
    sql: ${TABLE}.total_transactions ;;
    description: "on any given day, a financial_account_id may have many transactions. This is counting how many transactions the account had, and it is agg per direction (incoming or outgoing)"
  }

  dimension: total_incoming_is_reconciled {
    type: number
    group_label: " Transactions"
    sql: ${TABLE}.total_incoming_is_reconciled ;;
    description: "aggregated count of incoming transactions that have been reconciled"
  }

  dimension: total_outgoing_is_reconciled {
    type: number
    group_label: " Transactions"
    sql: ${TABLE}.total_outgoing_is_reconciled ;;
    description: "aggregated count of outgoing transactions that have been reconciled"
  }

  dimension: total_is_reconciled {
    type: number
    group_label: " Transactions"
    sql: ${TABLE}.total_is_reconciled ;;
    description: "aggregated count of both incoming and outgoing transactions that have been reconciled"
  }

  dimension: net_amount {
    type: number
    value_format_name: decimal_0
    group_label: " Local Currency"
    sql: ${TABLE}.net_amount ;;
    description: ""
  }

  dimension: balance_diff {
    type: number
    value_format_name: decimal_0
    group_label: " Local Currency"
    sql: ${TABLE}.balance_diff ;;
    description: "open_close_diff minus the total amount transacted for the record"
  }

  dimension: balance_diff_usd {
    type: string
    value_format_name: decimal_0
    group_label: " USD"
    sql: ${TABLE}.balance_diff_usd ;;
    description: "Balance diff converted to usd"
  }

  dimension: tms_transactions_sum {
    type: string
    value_format_name: decimal_0
    group_label: " Transactions"
    sql: ${TABLE}.tms_transactions_sum ;;
    description: "treasury management system transaction sum"
  }

  dimension: tms_balance_diff {
    type: string
    value_format_name: decimal_0
    group_label: " Local Currency"
    sql: ${TABLE}.tms_balance_diff ;;
    description: "treasury management system balance difference"
  }

  dimension: is_eor_gp_account {
    type: yesno
    group_label: "Boolean"
    sql: ${TABLE}.is_eor_gp_account ;;
    description: "Checks if financial_account product is EOR or GP"
  }

  dimension: is_eor_gp_account_fundable {
    type: yesno
    group_label: "Boolean"
    sql: ${TABLE}.is_eor_gp_account_fundable ;;
    description: "Checks if financial_account product is EOR or GP AND if financial account can be funded by TMS"
  }

  dimension: is_eor_gp_account_funded {
    type: yesno
    group_label: "Boolean"
    sql: ${TABLE}.is_eor_gp_account_funded ;;
    description: "Checks if financial_account product is EOR or GP AND if financial account can be funded by TMS AND was funded by TMS in the month"
  }

  dimension_group: balance_at {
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
    sql: ${TABLE}.balance_at ;;
    description: "date that treasury balances are recorded  "
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    description: ""
  }

  dimension_group: time_last_uploaded_transaction {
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
    sql: ${TABLE}.time_last_uploaded_transaction ;;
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


# }
