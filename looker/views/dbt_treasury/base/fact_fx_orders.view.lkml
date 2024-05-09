view: fact_fx_orders {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_treasury.fact_fx_orders
   -- if prod -- analytics.dbt_treasury.fact_fx_orders
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:04/15/24;;
## Updated date:04/15/24;;
## Description:'Table with FX orders created in TMS';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: fx_orders_id {
    type: number
    primary_key: yes
    group_label: " IDs"
    sql: ${TABLE}.fx_orders_id ;;
    description: "Fx orders unique id"
  }

  dimension: approver_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.approver_id ;;
    description: "Approved by id"
  }

  dimension: compensating_order_id {
    type: number
    hidden: yes
    group_label: " IDs"
    sql: ${TABLE}.compensating_order_id ;;
    description: "HEDGE FX Order id, compensating this CLIENT FX Order"
  }

  dimension: creator_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.creator_id ;;
    description: "Creator id"
  }

  dimension: destination_financial_account_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.destination_financial_account_id ;;
    description: "Destination Financial Account"
  }

  dimension: destination_transaction_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.destination_transaction_id ;;
    description: "FK to a transaction that represents money we get from the FX"
  }

  dimension: invoice_id {
    type: number
    hidden: yes
    group_label: " IDs"
    sql: ${TABLE}.invoice_id ;;
    description: "References the public.invoice.id if the FX Order was created to reflect contractor's invoice involving FX"
  }

  dimension: payment_id {
    type: number
    hidden: yes
    group_label: " IDs"
    sql: ${TABLE}.payment_id ;;
    description: "References the payments.Payment.id if the FX Order was created to reflect contractor's withdrawal involving FX"
  }

  dimension: fee_currency_code {
    type: string
    sql: ${TABLE}.fee_currency_code ;;
    description: "fee currency code"
  }

  dimension: source_currency_code {
    type: string
    sql: ${TABLE}.source_currency_code ;;
    description: "Source currency code"
  }

  dimension: source_transaction_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.source_transaction_id ;;
    description: "FK to a transaction that represents money we use to buy the FX"
  }

  dimension: withdrawal_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.withdrawal_id ;;
    description: "References the public.withdrawal.id if the FX Order was created to reflect contractor's withdrawal involving FX"
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
    description: "Country code where the money were sent"
  }

  dimension: creator_type {
    type: string
    sql: ${TABLE}.creator_type ;;
    description: "FX Creator type"
  }

  dimension: destination_currency_code {
    type: string
    sql: ${TABLE}.destination_currency_code ;;
    description: "Destination currency code"
  }

  dimension: source_financial_account_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.source_financial_account_id ;;
    description: "Source Financial Account"
  }

  dimension: kind {
    type: string
    sql: ${TABLE}.kind ;;
    description: "Kind of the order; can be one of: CLIENT (internal) or HEDGE (external)"
  }

  dimension: product {
    type: string
    sql: ${TABLE}.product ;;
    description: "Product used for payment type (GP, Contractors, EOR, General)"
  }

  dimension: region {
    type: string
    sql: ${TABLE}.region ;;
    description: "Region for the trade (EMEA, APAC, NA, AFRICA, LATAM)"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "FX status: Approved, Reversed, In-Progress, Pending-Correction, Under-Review, Reconciled, Requested, Booked"
  }

  dimension: trading_side {
    type: string
    sql: ${TABLE}.trading_side ;;
    description: "Buy or sell fx operation"
  }

  dimension: trading_platform {
    type: string
    sql: ${TABLE}.trading_platform ;;
    description: "The platform used for trading"
  }

  dimension: destination_amount {
    type: number
    sql: ${TABLE}.destination_amount ;;
    description: "Buy Amount"
  }

  dimension: exchange_rate {
    type: number
    sql: ${TABLE}.exchange_rate ;;
    description: "FX Exchange Rate"
  }

  dimension: fee_amount {
    type: string
    sql: ${TABLE}.fee_amount ;;
    description: "The amount of applied fees on order"
  }

  dimension: fixer_rate {
    type: string
    sql: ${TABLE}.fixer_rate ;;
    description: "Fixer FX Rate"
  }

  dimension: fixer_source_amount {
    type: number
    sql: ${TABLE}.fixer_source_amount ;;
    description: "Fixer Converted Amount"
  }

  dimension: source_amount {
    type: number
    sql: ${TABLE}.source_amount ;;
    description: "Sell Amount"
  }

  dimension: is_fx_tms_executed {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_fx_tms_executed ;;
    description: "Checks if FX order was executed using tms.
            Logic: execute_trade_result is not null and creator_type = 'Admin'"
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
    description: "FX created at date"
  }

  dimension: cycle {
    type: string
    sql: ${TABLE}.cycle ;;
    description: "In what cycle (month and year) we want to make the trade"
  }

  dimension_group: trade_ {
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
    sql: ${TABLE}.trade_date ;;
    description: "When we want to make the trade"
  }

  dimension_group: value_ {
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
    sql: ${TABLE}.value_date ;;
    description: "The date when the value was determined"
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
