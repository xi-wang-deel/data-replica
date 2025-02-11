view: vitally_tasks_api {
  sql_table_name:
    -- if dev -- dev_analytics.customer_success.vitally_tasks_api
    -- if prod -- analytics.customer_success.vitally_tasks_api
    ;;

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
    description: "The name of the Vitally Category the task belongs to"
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
    group_label: "Task Dimensions"
    description: "Returns TRUE if there completed date is present for a task"
    type: yesno
    sql:  ${TABLE}.is_task_completed;;
  }

  dimension: is_task_late {
    group_label: "Task Dimensions"
    description: "Returns TRUE when a vitally task is completed after its due date, OR if it is incomplete and past its due date"
    type: yesno
    sql:  ${TABLE}.is_task_late;;
  }

  dimension: is_task_overdue {
    group_label: "Task Dimensions"
    description: "Returns TRUE if due date is prior to current date and task is not completed."
    type: yesno
    sql:  ${TABLE}.is_task_overdue;;
  }

  dimension: is_task_open {
    group_label: "Task Dimensions"
    description: "Returns TRUE if due date is in the future and a task is incomplete"
    type: yesno
    sql:  ${TABLE}.is_task_open;;
  }

  dimension: is_task_missing_due_date {
    group_label: "Task Dimensions"
    description: "Returns TRUE if a vitally task is missing a due date"
    type: yesno
    sql:  ${TABLE}.is_task_missing_due_date;;
  }

  dimension_group: resolution_time {
    group_label: "Speed / Task Mgmt Dimensions"
    description: "The time it takes for a task to be solved. Hours/days between completed_at and created_at."
    type: duration
    intervals: [hour,day]
    sql_start: ${TABLE}."TASK_CREATED_AT" ;;
    sql_end: ${TABLE}."TASK_COMPLETED_AT";;
  }

  dimension_group: task_overdue_time {
    group_label: "Speed / Task Mgmt Dimensions"
    description: "The Hours/days between current time and due date when a task is overdue."
    type: duration
    intervals: [hour,day]
    sql_start: CASE WHEN ${is_task_overdue} = TRUE THEN ${task_due_date} ELSE NULL END;;
    sql_end: CURRENT_TIMESTAMP;;
  }

  dimension_group: task_overdue_completed_time {
    hidden: yes
    group_label: "Speed / Task Mgmt Dimensions"
    description: "The Hours/days between due date and completed time when a task has completed after it was overdue ."
    type: duration
    intervals: [hour,day]
    sql_start: CASE WHEN ${is_task_overdue} = TRUE AND ${is_task_completed} = TRUE THEN ${task_due_date} ELSE NULL END;;
    sql_end: ${TABLE}."TASK_COMPLETED_AT";;
  }

  measure: count_tasks {
    description: "Count of tasks in the dataset"
    type: count
    drill_fields: [object_details*]
  }

  measure: count_tasks_late {
    description: "Count of tasks that are either completed after their due date, or incomplete and past their due date"
    type: count
    filters: [is_task_late: "Yes"]
    drill_fields: [object_details*]
  }

  measure: count_tasks_overdue {
    description: "Count of tasks that are incomplete and past their due date"
    type: count
    filters: [is_task_overdue: "Yes"]
    drill_fields: [object_details*]
  }

  measure: count_tasks_open {
    description: "Count of tasks that are incomplete and their due date in in the future"
    type: count
    filters: [is_task_open: "Yes"]
    drill_fields: [object_details*]
  }

  measure: count_tasks_no_due_date_set {
    description: "Count of tasks that have no due date set"
    type: count
    filters: [is_task_missing_due_date: "Yes"]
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

  measure: pct_tasks_overdue {
    description: "Percent of tasks overdue out of all tasks"
    type: number
    value_format_name: percent_0
    sql: (${count_tasks_overdue}) / nullif(${count_tasks}, 0) ;;
  }

  measure: pct_tasks_late {
    description: "Percent of tasks late out of all tasks"
    type: number
    value_format_name: percent_0
    sql: (${count_tasks_late}) / nullif(${count_tasks}, 0) ;;
  }

  measure: average_resolution_time_days {
    group_label: "Speed / Task Mgmt Measures"
    description: "The average time it takes for a task to be solved in days."
    type: average
    sql: ${days_resolution_time} ;;
  }

  measure: average_resolution_time_hours {
    group_label: "Speed / Task Mgmt Measures"
    description: "The average time it takes for a task to be solved in hours."
    type: average
    sql: ${hours_resolution_time} ;;
  }

  measure: median_resolution_time_days {
    group_label: "Speed / Task Mgmt Measures"
    description: "The median of the time it takes for a task to be solved in days."
    type: median
    sql: ${days_resolution_time} ;;
  }

  measure: median_resolution_time_hours {
    group_label: "Speed / Task Mgmt Measures"
    description: "The median of the time it takes for a task to be solved in hours."
    type: median
    sql: ${hours_resolution_time} ;;
  }

  measure: average_task_overdue_time_days {
    group_label: "Speed / Task Mgmt Measures"
    description: "The average days between due date and completed time when a task has completed after it was overdue ."
    type: average
    filters: [is_task_overdue: "Yes", is_task_completed: "Yes"]
    sql: ${days_task_overdue_completed_time} ;;
  }

  measure: average_task_overdue_time_hours {
    group_label: "Speed / Task Mgmt Measures"
    description: "The average hours between due date and completed time when a task has completed after it was overdue ."
    type: average
    filters: [is_task_overdue: "Yes", is_task_completed: "Yes"]
    sql: ${hours_task_overdue_completed_time} ;;
  }

  measure: median_task_overdue_time_days {
    group_label: "Speed / Task Mgmt Measures"
    description: "The median days between due date and completed time when a task has completed after it was overdue ."
    type: median
    filters: [is_task_overdue: "Yes", is_task_completed: "Yes"]
    sql: ${days_task_overdue_completed_time} ;;
  }

  measure: median_task_overdue_time_hours {
    group_label: "Speed / Task Mgmt Measures"
    description: "The median hours between due date and completed time when a task has completed after it was overdue ."
    type: median
    filters: [is_task_overdue: "Yes", is_task_completed: "Yes"]
    sql: ${hours_task_overdue_completed_time} ;;
  }



# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# General Dynamic Fields
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------


  parameter: date_grouping {
    group_label: "Parameters"
    description: "Parameter utilized to switch date granularity between month, quarter, and year."
    type: unquoted
    allowed_value: {label: "Day" value: "day"}
    allowed_value: {label: "Week" value: "week"}
    allowed_value: {label: "Month" value: "month"}
    allowed_value: {label: "Quarter" value: "quarter"}
    allowed_value: {label: "Year" value: "year"}
  }

  dimension: dynamic_task_creation_date_field{
    group_label: "Dynamic Fields"
    description: "Date field that can be set to a specified aggregate level via parameter selection."
    label_from_parameter: date_grouping
    sql:
          {% if date_grouping._parameter_value == 'day' %}
            ${task_created_date}
          {% elsif date_grouping._parameter_value == 'week' %}
            ${task_created_week}
          {% elsif date_grouping._parameter_value == 'month' %}
            ${task_created_month}
          {% elsif date_grouping._parameter_value == 'quarter' %}
            ${task_created_quarter}
          {% elsif date_grouping._parameter_value == 'year' %}
            ${task_created_year}
          {% else %}
            ${task_created_date}
          {% endif %} ;;
  }

  dimension: dynamic_task_completed_date_field{
    group_label: "Dynamic Fields"
    description: "Date field that can be set to a specified aggregate level via parameter selection."
    label_from_parameter: date_grouping
    sql:
          {% if date_grouping._parameter_value == 'day' %}
            ${task_completed_date}
          {% elsif date_grouping._parameter_value == 'week' %}
            ${task_completed_week}
          {% elsif date_grouping._parameter_value == 'month' %}
            ${task_completed_month}
          {% elsif date_grouping._parameter_value == 'quarter' %}
            ${task_completed_quarter}
          {% elsif date_grouping._parameter_value == 'year' %}
            ${task_completed_year}
          {% else %}
            ${task_completed_date}
          {% endif %} ;;
  }





# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Sets
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------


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
