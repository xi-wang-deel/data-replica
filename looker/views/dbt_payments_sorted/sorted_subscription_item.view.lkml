view: sorted_subscription_item {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_stripe_sorted.sorted_subscription_item
    -- if prod -- analytics.dbt_stripe_sorted.sorted_subscription_item
    ;;

  dimension: billing_thresholds_amount_gte {
    type: number
    sql: ${TABLE}."BILLING_THRESHOLDS_AMOUNT_GTE" ;;
  }

  dimension: billing_thresholds_reset_billing_cycle_anchor {
    type: yesno
    sql: ${TABLE}."BILLING_THRESHOLDS_RESET_BILLING_CYCLE_ANCHOR" ;;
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

  dimension: plan_id {
    type: string
    sql: ${TABLE}."PLAN_ID" ;;
  }

  dimension: quantity {
    type: number
    sql: ${TABLE}."QUANTITY" ;;
  }

  dimension: subscription_id {
    type: string
    sql: ${TABLE}."SUBSCRIPTION_ID" ;;
  }

  dimension: subscription_item_id {
    primary_key: yes
    type: string
    sql: ${TABLE}."SUBSCRIPTION_ITEM_ID" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
