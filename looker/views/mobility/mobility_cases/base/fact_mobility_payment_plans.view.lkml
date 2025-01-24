view: fact_mobility_payment_plans {
  sql_table_name:
   -- if dev -- dev_analytics.mobility.fact_mobility_payment_plans
   -- if prod -- analytics.mobility.fact_mobility_payment_plans
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:11/18/24;;
## Updated date:11/18/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: payment_plan_id {
    type: string
    sql: ${TABLE}.payment_plan_id ;;
    description: "unique id for the record"
  }

  dimension: process_quote_id {
    type: string
    sql: ${TABLE}.process_quote_id ;;
    description: "Unique ID for the record"
  }

  dimension: invoice_id {
    type: number
    sql: ${TABLE}.invoice_id ;;
    description: "Primary key"
  }

  dimension: invoice_public_id {
    type: string
    sql: ${TABLE}.invoice_public_id ;;
    description: "alphanumeric id (also used as slug name for invoice)"
  }

  dimension: payment_status {
    type: string
    sql: ${TABLE}.payment_status ;;
    description: "The status of the split quote."
  }

  dimension: split {
    type: number
    sql: ${TABLE}.split ;;
    description: "If the quote is split to 2, the value will be 1 or 2"
  }

  dimension: amount {
    type: string
    sql: ${TABLE}.amount ;;
    description: "The amount for the specific split of the total amount"
  }

  dimension: quote_splits {
    type: string
    sql: ${TABLE}.quote_splits ;;
    description: "The number of splits the quote has"
  }

  dimension: percentage {
    type: number
    sql: ${TABLE}.percentage ;;
    description: "The percentage used for the split"
  }

  dimension: is_invoice_overdue {
    type: yesno
    sql: ${TABLE}.is_invoice_overdue ;;
    description: "Is the invoice overdue for payment"
  }

  dimension_group: processed_at {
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
    sql: ${TABLE}.processed_at ;;
    description: "The date the payment split was processed."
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
    description: "The date the payment split was created."
  }

  dimension_group: updated_at {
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
    description: "The date the payment split was last updated"
  }

  dimension_group: invoice_paid_at {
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
    sql: ${TABLE}.invoice_paid_at ;;
    description: "The date the payment split was paid"
  }

  dimension_group: invoice_due {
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
    sql: ${TABLE}.invoice_due_date ;;
    description: "The date the payment split is supposed to be paid"
  }

#}

}
