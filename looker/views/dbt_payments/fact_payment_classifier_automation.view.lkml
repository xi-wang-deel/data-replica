view: payment_classifier_automation_rate {
  sql_table_name: "DBT_PAYMENTS"."FACT_PAYMENT_CLASSIFIER_AUTOMATION_RATE"
    ;;

  dimension_group: month {
    type: time
    timeframes: [
      raw,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."REQUEST_CREATED_AT";;
  }
  
  dimension: amount_usd {
    type: number
    sql: ${TABLE}."AMOUNT_USD" ;;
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
