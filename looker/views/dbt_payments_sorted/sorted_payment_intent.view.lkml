view: sorted_payment_intent {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_stripe_sorted.sorted_payment_intent
    -- if prod -- analytics.dbt_stripe_sorted.sorted_payment_intent
    ;;

  dimension: payment_intent_id {
    primary_key: yes
    type: string
    sql: ${TABLE}."PAYMENT_INTENT_ID" ;;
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

  dimension: amount {
    type: number
    sql: ${TABLE}."AMOUNT" ;;
  }


  ######################
  #  MEASURES          #
  ######################

  measure: count {
    type: count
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
      payment_intent_id,
      customer_id,
      created_at_time,
      canceled_at_time
    ]
  }





   }
