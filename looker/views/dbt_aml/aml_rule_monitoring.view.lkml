view: aml_rule_monitoring {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_aml.aml_rule_monitoring
    -- if prod -- analytics.dbt_aml.aml_rule_monitoring
    ;;

  dimension: created_at {
    type: string
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: is_active {
    type: yesno
    sql: ${TABLE}."IS_ACTIVE" ;;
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
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."UPDATED_AT" ;;
  }

  ############
  #---SETS---#
  ############

  set: detail {
    fields: [
      rule_id,
      rule,
      description
    ]
  }

  ################
  #---MEASURES---#
  ################

  measure: count {
    type: count
    drill_fields: [detail*]
  }

}
