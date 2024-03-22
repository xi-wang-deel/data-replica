view: fact_hris_termination_steps {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_contracts.fact_hris_termination_steps
    -- if prod -- analytics.dbt_contracts.fact_hris_termination_steps
    ;;

  dimension: action {
    type: string
    sql: ${TABLE}."ACTION" ;;
  }

  dimension: termination_details_id {
    type: number
    sql: ${TABLE}."TERMINATION_DETAILS_ID" ;;
  }

  dimension: unique_key {
    primary_key: yes
    type: number
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }

  dimension: is_current_step {
    type: yesno
    sql: ${TABLE}."IS_CURRENT_STEP" ;;
  }

  dimension: is_final_step {
    type: yesno
    sql: ${TABLE}."IS_FINAL_STEP" ;;
  }

  dimension: minutes_in_step {
    type: number
    sql: ${TABLE}."MINUTES_IN_STEP" ;;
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

  measure: count {
    type: count
    drill_fields: []
  }

  measure: average_step_duration_hours {
    type: average
    value_format: "0"
    sql: ${minutes_in_step}/60 ;;
  }

  measure: average_step_duration_days {
    type: average
    value_format: "0"
    sql: ${minutes_in_step}/60/24 ;;
  }
}
