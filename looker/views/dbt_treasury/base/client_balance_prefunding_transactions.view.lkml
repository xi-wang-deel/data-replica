view: client_balance_prefunding_transactions {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_treasury.client_balance_prefunding_transactions
   -- if prod -- analytics.dbt_treasury.client_balance_prefunding_transactions
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:07/18/24;;
## Updated date:07/18/24;;
## Description:
#   This tables calculates the pre-funding (ONE_OFF_FUNDING) balance for each client, to calculate potential earning in notional pooling accounts.
#   The calculation is an approximation and has many assumptions, as in the same balance many transactions other than pre-funding are processed
#   Each row is a pre-funding or outgoing client_balance_transaction;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: client_balance_transaction_id {
    type: number
    primary_key: yes
    group_label: " IDs"
    sql: ${TABLE}.client_balance_transaction_id ;;
    description: "PK"
  }

  dimension: organization_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.organization_id ;;
    description: "Reference to Organizations table"
  }

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: "Transaction types"
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "Currency of a client balance transaction"
  }

  dimension: amount {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.amount ;;
    description: "Amount in currency"
  }

  dimension: balance_lc {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.balance_lc ;;
    description: "Pre-funding balance in LC
    It sum all pre-funding and negative client_balance_transactions.
    It will never be zero, the minimum balance is 0"
  }

  dimension: amount_usd {
    type: number
    value_format_name: usd
    sql: ${TABLE}.amount_usd ;;
    description: "Amount in USD"
  }

  dimension: balance_usd {
    type: number
    value_format_name: usd
    sql: ${TABLE}.balance_usd ;;
    description: "Pre-funding balance in USD
                  It sum all pre-funding and negative client_balance_transactions.
                  It will never be zero, the minimum balance is 0"
  }

  dimension: is_eod_balance {
    type: yesno
    sql: ${TABLE}.is_eod_balance ;;
    description: "Boolean, last client_balance_transactions for each date | organization_id | currency"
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
    description: "The timestamp of when the transaction was created"
  }

#}

}
