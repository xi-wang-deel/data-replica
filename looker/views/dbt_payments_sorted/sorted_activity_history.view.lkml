view: sorted_activity_history {
  view_label: "Sorted Stripe Activity History"
  sql_table_name:
    -- if dev -- dev_analytics.dbt_stripe_sorted.sorted_activity_history
    -- if prod -- analytics.dbt_stripe_sorted.sorted_activity_history
    ;;

  dimension: application_fee_percent {
    type: number
    sql: ${TABLE}."APPLICATION_FEE_PERCENT" ;;
  }

  dimension: billing {
    type: string
    sql: ${TABLE}."BILLING" ;;
  }

  dimension_group: billing_cycle_anchor {
    group_label: "Date Billing Cycle Anchor"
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
    sql: CAST(${TABLE}."BILLING_CYCLE_ANCHOR" AS TIMESTAMP_NTZ) ;;
  }

  dimension: billing_threshold_amount_gte {
    type: number
    sql: ${TABLE}."BILLING_THRESHOLD_AMOUNT_GTE" ;;
  }

  dimension_group: cancel_at {
    group_label: "Date Cancel At"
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
    sql: CAST(${TABLE}."CANCEL_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: canceled_at {
    group_label: "Date Canceled At"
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
    sql: CAST(${TABLE}."CANCELED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: collection_method {
    type: string
    sql: ${TABLE}."COLLECTION_METHOD" ;;
  }

  dimension_group: created_at {
    group_label: "Date Created At"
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

  dimension_group: current_period_end {
    group_label: "Date Current Period End"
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
    sql: CAST(${TABLE}."CURRENT_PERIOD_END" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: current_period_start {
    group_label: "Date Current Period Start"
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
    sql: CAST(${TABLE}."CURRENT_PERIOD_START" AS TIMESTAMP_NTZ) ;;
  }

  dimension: customer_id {
    type: string
    sql: ${TABLE}."CUSTOMER_ID" ;;
  }

  dimension_group: timeline {
    group_label: "Date Timeline"
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: default_payment_method_id {
    type: string
    sql: ${TABLE}."DEFAULT_PAYMENT_METHOD_ID" ;;
  }

  dimension_group: ended_at {
    group_label: "Date Ended At"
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
    sql: CAST(${TABLE}."ENDED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: is_billing_threshold_reset_billing_cycle_anchor {
    type: yesno
    sql: ${TABLE}."IS_BILLING_THRESHOLD_RESET_BILLING_CYCLE_ANCHOR" ;;
  }

  dimension: is_cancel_at_period_end {
    type: yesno
    sql: ${TABLE}."IS_CANCEL_AT_PERIOD_END" ;;
  }

  dimension: is_livemode {
    type: yesno
    sql: ${TABLE}."IS_LIVEMODE" ;;
  }

  dimension: is_month_last_day_or_now {
    type: number
    description: "Use this flag when grouping by month"
    sql: ${TABLE}."IS_MONTH_LAST_DAY_OR_NOW" ;;
  }

  dimension: is_record_active {
    type: yesno
    sql: ${TABLE}."IS_RECORD_ACTIVE" ;;
  }

  dimension: latest_invoice_id {
    type: string
    sql: ${TABLE}."LATEST_INVOICE_ID" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: subscription_id {
    type: string
    sql: ${TABLE}."SUBSCRIPTION_ID" ;;
  }

  dimension_group: trial_ended_at {
    group_label: "Date Trial Ended At"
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
    sql: CAST(${TABLE}."TRIAL_ENDED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: trial_started_at {
    group_label: "Date Trial Started At"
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
    sql: CAST(${TABLE}."TRIAL_STARTED_AT" AS TIMESTAMP_NTZ) ;;
  }

  ########## MEASURES ##########

  measure: count_distinct_customer_id {
    type: count_distinct
    sql: ${customer_id} ;;
  }

  measure: count_distinct_subscription_id {
    type: count_distinct
    sql: ${subscription_id} ;;
  }

  ########## HIDDEN FIELDS ##########

  dimension: quantity {
    hidden: yes
    type: number
    sql: ${TABLE}."QUANTITY" ;;
  }

  dimension: days_until_due {
    hidden: yes
    type: number
    sql: ${TABLE}."DAYS_UNTIL_DUE" ;;
  }

}
