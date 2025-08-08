view: fact_invoice_line_item {
  sql_table_name:
   -- if dev -- dev_analytics.core.fact_invoice_line_item
   -- if prod -- analytics.core.fact_invoice_line_item
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Bohdan Karasov
## Created date: 02/20/25
## Updated date: 02/20/25
## Description: This model breaks down each line item we see on an invoice. Each row in this table is a row from the invoice.

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: line_item_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.line_item_id ;;
    description: "Internal identifier for each line item as seen on the invoice"
  }

  dimension: invoice_id {
    type: number
    sql: ${TABLE}.invoice_id ;;
    description: "Reference to public.invoice(id)"
  }

  dimension: report_id {
    type: string
    sql: ${TABLE}.report_id ;;
    description: "Public id of hourly or service report"
  }

  dimension: public_id {
    type: string
    sql: ${TABLE}.public_id ;;
    description: "System public id"
  }

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: "Invoice item type"
  }

  dimension: sub_description {
    type: string
    sql: ${TABLE}.sub_description ;;
    description: "Invoice item sub description"
  }

  dimension: description {
    type: string
    sql: ${TABLE}.description ;;
    description: "Invoice item description"
  }

  dimension: unit_type {
    type: string
    sql: ${TABLE}.unit_type ;;
    description: "Invoice item unit type"
  }

  dimension: tax_type {
    type: string
    sql: ${TABLE}.tax_type ;;
    description: "Invoice item tax type"
  }

  dimension: original_currency {
    type: string
    sql: ${TABLE}.original_currency ;;
    description: "Original currency for the line item"
  }

  dimension: tax_rate {
    type: number
    sql: ${TABLE}.tax_rate ;;
    description: "Invoice item tax rate"
  }

  dimension: total {
    type: number
    sql: ${TABLE}.total ;;
    description: "Invoice item total"
  }

  dimension: quantity {
    type: string
    sql: ${TABLE}.quantity ;;
    description: "Invoice item quantity"
  }

  dimension: price_per_unit {
    type: string
    sql: ${TABLE}.price_per_unit ;;
    description: "Invoice item price per unit"
  }

  dimension: original_currency_total {
    type: number
    sql: ${TABLE}.original_currency_total ;;
    description: "Original currency total for the line item"
  }

  dimension: amount_refunded {
    type: number
    sql: ${TABLE}.amount_refunded ;;
    description: "Total amount already refunded on this invoice"
  }

  dimension: amount_usd {
    type: number
    sql: ${TABLE}.amount_usd ;;
    description: "Total amount in USD"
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
    description: "Timestamp when the record was created"
  }

  dimension_group: updated {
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
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp when the record was updated"
  }

#}

}
