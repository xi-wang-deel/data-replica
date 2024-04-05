view: sorted_invoice {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_stripe_sorted.sorted_invoice
    -- if prod -- analytics.dbt_stripe_sorted.sorted_invoice
    ;;

  dimension: invoice_id {
    primary_key: yes
    type: string
    sql: ${TABLE}."INVOICE_ID" ;;
  }

  dimension: customer_id {
    type: string
    sql: ${TABLE}."CUSTOMER_ID" ;;
  }

  dimension: payment_intent_id {
    type: string
    sql: ${TABLE}."PAYMENT_INTENT_ID" ;;
  }

  dimension: subscription_id {
    type: string
    sql: ${TABLE}."SUBSCRIPTION_ID" ;;
  }

  dimension: billing {
    type: string
    sql: ${TABLE}."BILLING" ;;
  }

  dimension: billing_reason {
    type: string
    sql: ${TABLE}."BILLING_REASON" ;;
  }

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: amount_due {
    type: number
    sql: ${TABLE}."AMOUNT_DUE" ;;
  }

  dimension: amount_paid {
    type: number
    sql: ${TABLE}."AMOUNT_PAID" ;;
  }

  dimension: amount_remaining {
    type: number
    sql: ${TABLE}."AMOUNT_REMAINING" ;;
  }

  dimension: attempt_count {
    type: number
    sql: ${TABLE}."ATTEMPT_COUNT" ;;
  }

  dimension: attempted {
    type: yesno
    sql: ${TABLE}."ATTEMPTED" ;;
  }

  dimension: auto_advance {
    type: yesno
    sql: ${TABLE}."AUTO_ADVANCE" ;;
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: due_date {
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
    sql: CAST(${TABLE}."DUE_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: finalized_at {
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
    sql: CAST(${TABLE}."FINALIZED_AT" AS TIMESTAMP_NTZ) ;;
  }

  ######################
  #  MEASURES          #
  ######################

  measure: count {
    type: count
    drill_fields: [detail*]
  }

############
#---SETS---#
############

  set: detail {
    fields: [
      invoice_id,
      customer_id,
      created_at_time,
      finalized_at_time
    ]
  }

  }
