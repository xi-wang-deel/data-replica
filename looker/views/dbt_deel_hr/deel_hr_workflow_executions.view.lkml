view: deel_hr_workflow_executions {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_hr.deel_hr_hris_workflow_executions
    -- if prod -- analytics.dbt_deel_hr.deel_hr_hris_workflow_executions
    ;;

  dimension_group: execution {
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
    sql: ${TABLE}."EXECUTION_DATE";;
  }

  dimension: execution_id {
    type: string
    sql: ${TABLE}."EXECUTION_ID" ;;
  }

  dimension: hris_workflow_execution_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."HRIS_WORKFLOW_EXECUTION_ID" ;;
  }

  dimension: hris_workflow_id {
    type: number
    sql: ${TABLE}."HRIS_WORKFLOW_ID" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: oid {
    type: string
    sql: ${TABLE}."OID" ;;
  }

  measure: count {
    type: count
    drill_fields: [name]
  }
}
