view: sorted_plan {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_stripe_sorted.sorted_plan
    -- if prod -- analytics.dbt_stripe_sorted.sorted_plan
    ;;

  dimension: active {
    type: yesno
    sql: ${TABLE}."ACTIVE" ;;
  }

  dimension: aggregate_usage {
    type: string
    sql: ${TABLE}."AGGREGATE_USAGE" ;;
  }

  dimension: amount {
    type: number
    sql: ${TABLE}."AMOUNT" ;;
  }

  dimension: billing_scheme {
    type: string
    sql: ${TABLE}."BILLING_SCHEME" ;;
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

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: interval {
    type: string
    sql: ${TABLE}."INTERVAL" ;;
  }

  dimension: interval_count {
    type: number
    sql: ${TABLE}."INTERVAL_COUNT" ;;
  }

  dimension: is_deleted {
    type: yesno
    sql: ${TABLE}."IS_DELETED" ;;
  }

  dimension: livemode {
    type: yesno
    sql: ${TABLE}."LIVEMODE" ;;
  }

  dimension: nickname {
    type: string
    sql: ${TABLE}."NICKNAME" ;;
  }

  dimension: plan_id {
    primary_key: yes
    type: string
    sql: ${TABLE}."PLAN_ID" ;;
  }

  dimension: product_id {
    type: string
    sql: ${TABLE}."PRODUCT_ID" ;;
  }

  dimension: tiers_mode {
    type: string
    sql: ${TABLE}."TIERS_MODE" ;;
  }

  dimension: transform_usage_divide_by {
    type: number
    sql: ${TABLE}."TRANSFORM_USAGE_DIVIDE_BY" ;;
  }

  dimension: transform_usage_round {
    type: string
    sql: ${TABLE}."TRANSFORM_USAGE_ROUND" ;;
  }

  dimension: trial_period_days {
    type: number
    sql: ${TABLE}."TRIAL_PERIOD_DAYS" ;;
  }

  dimension: usage_type {
    type: string
    sql: ${TABLE}."USAGE_TYPE" ;;
  }

  measure: count {
    type: count
    drill_fields: [nickname]
  }
}
