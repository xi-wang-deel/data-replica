view: client_balance_transactions {
  sql_table_name:
    -- if dev -- dev_analytics.payments.client_balance_transactions
    -- if prod -- analytics.payments.client_balance_transactions
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'Bohdan Karasov' ;;
## Created date: 01/23/24 ;;
## Updated date: 10/16/24 ;;
## Description: 'This view was designed to store client balance transactions' ;;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [client_balance_transaction_id
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: client_balance_transaction_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.client_balance_transaction_id ;;
    description: "Primary key"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Reference to Organizations table"
  }

  dimension: item_id {
    type: number
    sql: ${TABLE}.item_id ;;
    description: "ID of the item which the transaction belongs to"
  }

  dimension: client_balance_transaction_oid {
    type: string
    sql: ${TABLE}.client_balance_transaction_oid ;;
    description: "Unique identifier for the balance transactions without a sequential number"
  }

  dimension: idempotency_key {
    type: string
    hidden: yes
    sql: ${TABLE}.idempotency_key ;;
    description: "The idempotency_key column holds a unique value for each transaction, used to ensure that each transaction is performed only once"
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "Currency of a client balance transaction"
  }

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: "Transaction types"
  }

  dimension: amount {
    type: number
    sql: ${TABLE}.amount ;;
    description: "Amount in currency"
  }

  dimension: amount_usd {
    type: number
    sql: ${TABLE}.amount_usd ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    description: "Amount in USD"
  }

  dimension: notional_credit_base_rate {
    type: number
    sql: ${TABLE}.notional_credit_base_rate ;;
    description: "Notional interest rate for credit balances for the given day and currency"
  }

  dimension: notional_debit_base_rate {
    type: number
    sql: ${TABLE}.notional_debit_base_rate ;;
    description: "Notional interest rate for debit balances for the given day and currency"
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
    sql: ${TABLE}.created_at ;;
    description: "The timestamp of when the transaction was created"
  }

  dimension_group: cancelled {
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
    sql: ${TABLE}.cancelled_at ;;
    description: "The timestamp of when a transaction is cancelled"
  }

  dimension_group: available {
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
    sql: ${TABLE}.available_at ;;
    description: "The timestamp of when the transaction is available for use. A null value means it is not available yet"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
