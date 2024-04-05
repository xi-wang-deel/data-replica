view: deel_hr_workflow_errors {
  sql_table_name: "DBT_DEEL_HR"."DEEL_HR_ERRORS"
    ;;

  set: detail {
    fields: [
    ]
  }

  dimension: hris_workflow_execution_id {
    type: number
    hidden: yes
    primary_key: yes
    sql: ${TABLE}."HRIS_WORKFLOW_EXECUTION_ID" ;;
  }

  dimension: hris_workflow_id {
    type: number
    hidden: yes
    sql: ${TABLE}."HRIS_WORKFLOW_ID" ;;
  }

  dimension: error_message {
    type: string
    sql: ${TABLE}."ERROR_MESSAGE" ;;
  }

  dimension: error_category {
    type: string
    sql: ${TABLE}."ERROR_CATEGORY" ;;
  }

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }
}
