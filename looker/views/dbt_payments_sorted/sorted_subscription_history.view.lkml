view: sorted_subscription_history {
  view_label: "Sorted Stripe Subscription History"
  sql_table_name:
    -- if dev -- dev_analytics.dbt_stripe_sorted.sorted_subscription_history
    -- if prod -- analytics.dbt_stripe_sorted.sorted_subscription_history
    ;;

  dimension: subscription_id {
    type: string
    sql: ${TABLE}."SUBSCRIPTION_ID" ;;
  }

  dimension: customer_id {
    type: string
    sql: ${TABLE}."CUSTOMER_ID" ;;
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

  dimension_group: canceled_at {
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

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

   dimension: is_record_active {
    description: "Use this flag to filter for the most up-to-date subscription records"
    type: yesno
    sql: ${TABLE}."IS_RECORD_ACTIVE" ;;
  }


  ######################
  #  MEASURES          #
  ######################

  measure: count_distinct_subscription_id {
    type: count_distinct
    sql: ${subscription_id};;
    drill_fields: [detail*]
  }

  measure: count_distinct_customer_id {
    type: count_distinct
    sql: ${customer_id};;
    drill_fields: [detail*]
  }


############
#---SETS---#
############

  set: detail {
    fields: [
      subscription_id,
      customer_id,
      created_at_time,
      canceled_at_time
    ]
  }






  }
