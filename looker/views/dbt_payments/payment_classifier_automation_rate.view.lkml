view: payment_classifier_automation_rate {
    sql_table_name:
        -- if dev -- dev_analytics.dbt_payments.payment_classifier_automation_rate
        -- if prod -- analytics.dbt_payments.payment_classifier_automation_rate
    ;;

  dimension_group: month {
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
    sql: ${TABLE}."MONTH";;
  }

  dimension: payment_type {
    type: string
    sql: ${TABLE}."PAYMENT_TYPE" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }

  measure: total_events {
    type: sum
    sql: ${TABLE}."TOTAL_EVENTS" ;;
  }

  measure: total_automated_events {
    type: sum
    sql: ${TABLE}."TOTAL_AUTOMATED_EVENTS" ;;
  }

  measure: total_manual_events {
    type: sum
    sql: ${TABLE}."TOTAL_MANUAL_EVENTS" ;;
  }

  measure: total_inaccurate_events {
    type: sum
    sql: ${TABLE}."TOTAL_INACCURATE_EVENTS" ;;
  }

}
