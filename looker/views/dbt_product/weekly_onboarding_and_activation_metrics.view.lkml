view: weekly_onboarding_and_activation_metrics {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.weekly_onboarding_and_activation_metrics
    -- if prod -- analytics.dbt_product.weekly_onboarding_and_activation_metrics
    ;;

  dimension_group: date_week {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."SPINE_WEEK" ;;
  }

  dimension: profile_type {
    type: string
    sql: ${TABLE}."PROFILE_TYPE" ;;
  }

  dimension: tier {
    type: string
    sql: ${TABLE}."TIER" ;;
  }

  dimension: count_activated {
    type: number
    sql: ${TABLE}."COUNT_ACTIVATED" ;;
  }

  dimension: count_onboarded {
    type: number
    sql: ${TABLE}."COUNT_ONBOARDED" ;;
  }

  dimension: count_started_signup {
    type: number
    sql: ${TABLE}."COUNT_SIGNED_UP" ;;
  }

  dimension: count_signup_completed {
    type: number
    sql: ${TABLE}."COUNT_SIGNUP_COMPLETED" ;;
  }



##### MEASURES #####


  measure: count {
    type: count
    drill_fields: []
  }

  measure: started_signup {
    type: sum
    sql: ${count_started_signup} ;;
  }

  measure: onboarded {
    type: sum
    sql: ${count_onboarded} ;;
  }

  measure: activated {
    type: sum
    sql: ${count_activated} ;;
  }

  measure: singup_completed {
    type: sum
    sql: ${count_signup_completed} ;;
  }

  measure: onboarded_on_signup_completed {
    type: number
    value_format: "0.0%"
    sql: ${onboarded} / nullif(${singup_completed},0);;
  }

  measure: activated_on_onboarded {
    type: number
    value_format: "0.0%"
    sql: ${activated} / nullif(${onboarded},0);;
  }

}
