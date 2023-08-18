view: fincrime_monitoring_risk_scoring_signals {
  sql_table_name: "DBT_MACHINE_LEARNING"."FINCRIME_MONITORING_RISK_SCORING_SIGNALS" ;;

  dimension: created_at {
    type: string
    sql: ${TABLE}."CREATED_AT" ;;
  }
  dimension: is_active {
    type: yesno
    sql: ${TABLE}."IS_ACTIVE" ;;
  }
  dimension: logical_group {
    type: string
    sql: ${TABLE}."LOGICAL_GROUP" ;;
  }
  dimension: monitoring_key {
    type: string
    sql: ${TABLE}."MONITORING_KEY" ;;
  }
  dimension: rule {
    type: string
    sql: ${TABLE}."RULE" ;;
  }
  dimension: rule_id {
    type: number
    sql: ${TABLE}."RULE_ID" ;;
  }
  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }
  dimension_group: updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."UPDATED_AT" ;;
  }
  dimension: variable_name {
    type: string
    sql: ${TABLE}."VARIABLE_NAME" ;;
  }
  measure: count {
    type: count
    drill_fields: [variable_name]
  }
}
