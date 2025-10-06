view: wallet_transactions {
  sql_table_name:
    -- if dev -- dev_analytics.payments.fact_wallets_transactions
    -- if prod -- analytics.payments.fact_wallets_transactions
    ;;

  ##################
  #---VIEW ADMIN---#
  ##################

  ## Owner: Marc Ballbé
  ## Created date: 2024-10-30
  ## Updated date: 2024-10-30
  ## Description: Transactions table for wallets for both pay_in and pay_out of contractors

  ############
  #---SETS---#
  ############

  ##################
  #---DIMENSIONS---#
  ##################

  dimension: transaction_id {
    type: string
    description: "Reference to the transaction this transaction belongs to"
    sql: ${TABLE}.transaction_id ;;
  }

  dimension: wallet_transaction_id {
    primary_key: yes
    type: string
    description: "ID of the wallet transaction"
    sql: ${TABLE}.wallet_transaction_id ;;
  }

  dimension: wallet_id {
    type: string
    description: "Wallet ID"
    sql: ${TABLE}.wallet_id ;;
  }

  dimension: profile_id {
    type: number
    description: "Contractor's Profile ID"
    sql: ${TABLE}.profile_id ;;
  }

  dimension: transaction_type {
    type: string
    label: "Transaction Group"
    description: "Wallet transaction type. 'pay_in' for money coming into the wallet, 'pay_out' for money going out of the wallet, 'balance_migration' for the migration of the contractor balance into the new wallet"
    sql: ${TABLE}.transaction_type ;;
  }

  dimension: currency {
    type: string
    description: "Currency code of the transfer. It is registered in three letters format"
    sql: ${TABLE}.currency ;;
  }

  dimension: status {
    type: string
    description: "Status of the wallet transaction"
    sql: ${TABLE}.status ;;
  }

  dimension: amount {
    type: number
    description: "Transaction amonunt in the currency specified by the 'currency' dimension"
    sql: ${TABLE}.amount ;;
  }

  dimension: amount_usd {
    type: number
    description: "Transaction amonunt in USD"
    sql: ${TABLE}.amount_usd ;;
  }

  dimension: is_new_schema {
    type: yesno
    description: "Boolean if the transactions is tracked in the new Wallets schema"
    sql: ${TABLE}.is_new_schema ;;
  }

  dimension: currency_fx_rate {
    type: number
    description: "Currency FX Rate in the transaction"
    sql: ${TABLE}.currency_fx_rate ;;
  }

  dimension: transaction_reference {
    type: string
    description: "Reference for the transaction (e.g.: invoice number)"
    sql: ${TABLE}.transaction_reference ;;
  }

  dimension: idempotency_key {
    type: string
    description: "Reference for the transaction (e.g.: invoice number)"
    sql: ${TABLE}.idempotency_key ;;
  }

  dimension: provider_reference {
    type: string
    description: "Reference ID provided by the payment provider"
    sql: ${TABLE}.provider_reference ;;
  }

  dimension: tx_type {
    type: string
    label: "Transaction Type"
    description: "Type of the transaction (e.g.: transfer_in, transfer_out, hold_debit, …))"
    sql: ${TABLE}.tx_type ;;
  }

  dimension_group: created {
    type: time
    description: "Time when the wallet transaction was created"
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
  }

  ##################
  #--- MEASURES ---#
  ##################


  measure: count_transactions {
    type: count_distinct
    description: "Count of all distinct Transaction IDs"
    sql: ${transaction_id}  ;;
    value_format_name: decimal_0
  }

  measure: count_pay_in_transactions {
    type: count_distinct
    description: "Count of distinct pay in Transaction IDs"
    sql: ${transaction_id}  ;;
    filters: [transaction_type: "pay_in, balance_migration"]
    value_format_name: decimal_0
  }

  measure: count_pay_out_transactions {
    type: count_distinct
    description: "Count of distinct pay in Transaction IDs"
    sql: ${transaction_id}  ;;
    filters: [transaction_type: "pay_out"]
    value_format_name: decimal_0
  }

  measure: sum_amount_usd {
    type: sum
    description: "Sum of all transaction amounts in USD in absolute value"
    sql: abs(${amount_usd})  ;;
    value_format_name: currency_value_format
  }

  measure: sum_pay_in_amount_usd {
    type: sum
    description: "Sum of pay in transaction amounts in USD"
    sql: ${amount_usd}  ;;
    filters: [transaction_type: "pay_in, balance_migration"]
    value_format_name: currency_value_format
  }

  measure: sum_pay_out_amount_usd {
    type: sum
    description: "Sum of pay out transaction amounts in USD"
    sql: ${amount_usd}  ;;
    filters: [transaction_type: "pay_out"]
    value_format_name: currency_value_format
  }
}
