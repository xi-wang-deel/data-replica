view: fact_payments_transaction_allocations {
  sql_table_name:
   -- if dev -- dev_analytics.payments.fact_payments_transaction_allocations
   -- if prod -- analytics.payments.fact_payments_transaction_allocations
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Elia Ficapal ;;
## Created date:04/02/25;;
## Updated date:04/02/25;;
## Description:'This model stores data on allocation of payments made for different resources.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: payments_transaction_allocations_id {
    primary_key: yes
    group_label: "IDs"
    type: number
    sql: ${TABLE}.payments_transaction_allocations_id ;;
    description: "The primary key of the table, uniquely identifying each row."
  }

  dimension: payments_transaction_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.payments_transaction_id ;;
    description: "Foreign key referencing the payments_transaction table"
  }

  dimension: invoice_ref {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.invoice_ref ;;
    description: "Invoice ref"
  }

  dimension: invoice_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.invoice_id ;;
    description: "Foreign key referencing the Invoice table"
  }

  dimension: resource_type {
    type: string
    sql: ${TABLE}.resource_type ;;
    description: ""
  }

  dimension: count_invoices_allocated {
    type: number
    sql: ${TABLE}.count_invoices_allocated;;
    description: "Number of invoices allocated to a given payment transaction"
  }

  dimension: amount {
    type: number
    sql: ${TABLE}.amount ;;
    description: "transaction amount"
  }

  dimension: amount_allocated_to_ps {
    type: number
    sql: ${TABLE}.amount_allocated_to_ps ;;
    description: "Amount in LC that the payments_transaction_id paid for each invoice_id
    One payment_transaction_id can pay a percentage or the full invoice amount
    One invoice can be paid by many payment_transaction_id"
  }

  dimension: amount_allocated_to_ps_usd {
    type: string
    sql: ${TABLE}.amount_allocated_to_ps_usd ;;
    value_format_name: usd
    description: "Amount in USD that the payments_transaction_id paid for each invoice_id. One payment_transaction_id can pay a percentage
    or the full invoice amount One invoice can be paid by many payment_transaction_id"
  }

  dimension: amount_allocated_to_balance {
    type: number
    sql: ${TABLE}.amount_allocated_to_balance ;;
    description: "Amount in local currency allocated to the client balance"
  }

  dimension: amount_allocated_to_balance_usd {
    type: string
    sql: ${TABLE}.amount_allocated_to_balance_usd ;;
    value_format_name: usd
    description: "Amount in USD allocated to the client balance"
  }

  dimension: amount_refunded {
    type: number
    sql: ${TABLE}.amount_refunded ;;
    description: "Amount in local currency refunded"
  }

  dimension: amount_refunded_usd {
    type: string
    sql: ${TABLE}.amount_refunded_usd ;;
    value_format_name: usd
    description: "Amount in USD currency refunded"
  }

  dimension: is_automatically_reconciled {
    type: yesno
    sql: ${TABLE}.is_automatically_reconciled ;;
    description: "Boolean, true if the payment transaction for that invoice was automatically reconciled (not manually by payment ops)"
  }

  dimension: external_resource_id {
    type: string
    sql: ${TABLE}.external_resource_id ;;
    description: "Optional ID of an external resource to which the allocation is related."
  }

  dimension: reason {
    type: string
    sql: ${TABLE}.reason ;;
    description: "Reason for allocating the amount to the said resourceType."
  }

  dimension: note {
    type: string
    sql: ${TABLE}.note ;;
    description: "Supplementary notes for the allocation."
  }

  dimension: is_paygroup_invoice {
    type: yesno
    sql: ${TABLE}.is_paygroup_invoice ;;
    description: "Indicates if the invoice is part of paygroup."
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
    description: "The timestamp when the row was created."
  }

#}

}
