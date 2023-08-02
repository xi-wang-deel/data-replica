view: vitally_tasks_api {
  sql_table_name: "DBT_SUCCESS"."VITALLY_TASKS_API" ;;

  dimension: account_id {
    hidden: yes
    type: string
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }
  dimension: task_assignee_email {
    description: "The email of the Vitally Admin who is assigned to the Task"
    type: string
    sql: ${TABLE}."TASK_ASSIGNEE_EMAIL" ;;
  }
  dimension: task_assignee_id {
    description: "The ID of the Vitally Admin who is assigned to the Task"
    type: string
    sql: ${TABLE}."TASK_ASSIGNEE_ID" ;;
  }
  dimension: task_category_id {
    description: "The ID of the Vitally Category the task belongs to"
    type: string
    sql: ${TABLE}."TASK_CATEGORY_ID" ;;
  }
  dimension: task_category_name {
    description: "The name of the Vitally Note Category the Note belongs to"
    type: string
    sql: ${TABLE}."TASK_CATEGORY_NAME" ;;
  }
  dimension_group: task_completed {
    description: "The timestamp of when the Task was completed"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."TASK_COMPLETED_DATE" ;;
  }
  dimension_group: task_created {
    description: "The timestamp for when the task was created"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."TASK_CREATED_AT" ;;
  }
  dimension: task_description {
    description: "The body of the Task, may include HTML"
    type: string
    sql: ${TABLE}."TASK_DESCRIPTION" ;;
  }
  dimension_group: task_due {
    description: "The date-time of when the object is due"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."TASK_DUE_DATE" ;;
  }
  dimension: organization_id {
    description: "Internal Deel organization ID"
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  dimension: project_id {
    description: "Extracted ID to the task's project"
    type: string
    sql: ${TABLE}."PROJECT_ID" ;;
  }
  dimension: project_name {
    description: "Extracted title to the task's project"
    type: string
    sql: ${TABLE}."PROJECT_NAME" ;;
  }
  dimension: task_tags {
    description: "An array of string tags to associate to the task"
    type: string
    sql: ${TABLE}."TASK_TAGS" ;;
  }
  dimension: task_id {
    description: "Vitally's unique ID for the Task"
    primary_key: yes
    type: string
    sql: ${TABLE}."TASK_ID" ;;
  }
  dimension: task_name {
    description: "The subject or title of the Task"
    type: string
    sql: ${TABLE}."TASK_NAME" ;;
  }
  dimension: task_vitally_link {
    description: "Link to the task in Vitally's external UI"
    type: string
    sql: ${TABLE}."TASK_VITALLY_LINK" ;;
    link: {
      label: "Vitally Task"
      url: "{{ value }}"
    }
  }

  dimension: is_task_completed {
    description: "Returns TRUE if there completed date is present for a task"
    type: yesno
    sql: ${task_completed_date} is not null ;;
  }


  measure: count_tasks {
    description: "Count of tasks in the dataset"
    type: count
    drill_fields: [object_details*]
  }

  measure: count_tasks_completed {
    description: "Count of tasks where is_task_completed is true"
    type: count
    filters: [is_task_completed: "Yes"]
    drill_fields: [object_details*]
  }

  measure: pct_tasks_completed {
    description: "Percent of tasks completed out of all tasks"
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
      task_name,
      task_tags,
      project_name,
      task_created_date,
      task_due_date,
      task_completed_date
    ]
  }



}
