view: vitally_tasks_api {
  sql_table_name: "DBT_SUCCESS"."VITALLY_TASKS_API" ;;

  dimension: account_id {
    hidden: yes
    type: string
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }
  dimension: task_assignee_email {
    type: string
    sql: ${TABLE}."ASSIGNEE_EMAIL" ;;
  }
  dimension: task_assignee_id {
    type: string
    sql: ${TABLE}."ASSIGNEE_ID" ;;
  }
  dimension: task_category_id {
    type: string
    sql: ${TABLE}."CATEGORY_ID" ;;
  }
  dimension: task_category_name {
    type: string
    sql: ${TABLE}."CATEGORY_NAME" ;;
  }
  dimension_group: task_completed {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."COMPLETED_DATE" ;;
  }
  dimension_group: task_created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: task_description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }
  dimension_group: task_due {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."DUE_DATE" ;;
  }
  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  dimension: project_id {
    type: string
    sql: ${TABLE}."PROJECT_ID" ;;
  }
  dimension: project_name {
    type: string
    sql: ${TABLE}."PROJECT_NAME" ;;
  }
  dimension: task_tags {
    type: string
    sql: ${TABLE}."TAGS" ;;
  }
  dimension: task_id {
    primary_key: yes
    type: string
    sql: ${TABLE}."TASK_ID" ;;
  }
  dimension: task_title {
    type: string
    sql: ${TABLE}."TITLE" ;;
  }
  dimension: task_vitally_link {
    type: string
    sql: ${TABLE}."VITALLY_LINK" ;;
  }



  dimension: is_task_completed {
    description: "Returns TRUE if there completed date is present for a task."
    type: yesno
    sql: ${task_completed_date} is not null ;;
  }




  measure: count_tasks {
    type: count
    drill_fields: [object_details*]
  }

  measure: count_tasks_completed {
    type: count
    filters: [is_task_completed: "Yes"]
    drill_fields: [object_details*]
  }

  measure: pct_tasks_completed {
    type: number
    value_format_name: percent_0
    sql: (${count_tasks_completed}) / nullif(${count_tasks}, 0) ;;
  }

  set: object_details {
    fields: [
      task_id,
      task_vitally_link,
      task_assignee_email,
      task_category_id,
      task_title,
      task_tags,
      project_name,
      task_created_date,
      task_due_date,
      task_completed_date
    ]
  }



}
