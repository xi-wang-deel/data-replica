view: fact_ops_workbench_tasks {
  sql_table_name: "DBT_DEEL_OPS_WORKBENCH"."FACT_OPS_WORKBENCH_TASKS" ;;

## Owner: Bohdan Karasov
## Created date: 2023-09-20
## Updated date: 2023-12-21
## Description: This view stores information about WorkBench tasks that the Ops team needs to measure workflow performance that has been migrated to Admin.

############
#---SETS---#
############

#{
  set: drill_details {
    fields: [
      task_id,
      admin_link,
      name
    ]
  }
#}

##################
#---DIMENSIONS---#
##################

#{
  dimension: task_id {
    type: string
    primary_key: yes
    sql: ${TABLE}."TASK_ID" ;;
    description: "Primary key"
  }

  dimension: task_configuration_id {
    type: string
    sql: ${TABLE}."TASK_CONFIGURATION_ID" ;;
    description: "Task configuration attached to this task. Reference to ops_workbench.task_configurations.id"
  }

  dimension: admin_link {
    sql: ${TABLE}."ADMIN_LINK" ;;
    link: {
      label: "View task in Admin"
      url: "{{ value }}"
    }
    description: "Concatenated link to access workbench task in admin directly"
  }

  dimension_group: assigned {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."ASSIGNED_AT" AS TIMESTAMP_NTZ) ;;
    description: "First time task was assigned to agent"
  }

  dimension: assignee_id {
    type: number
    sql: ${TABLE}."ASSIGNEE_USER_ID" ;;
    description: "The user that is assigned to the onboarding case, null if not assigned"
  }

  dimension: created_by_id {
    type: number
    sql: ${TABLE}."CREATED_BY_USER_ID" ;;
    description: "The Ops User that created the task. Only applies to EOR_EXPENSES"
  }

  dimension: is_task_assigned {
    type: yesno
    sql: ${assignee_id} is not null;;
    description: "True if task has an assignee"
  }

  dimension_group: completed {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."COMPLETED_AT" AS TIMESTAMP_NTZ) ;;
    description: "Last time task status was changed to COMPLETED"
  }

  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year, day_of_week, day_of_month]
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
    description: "Time when task was created"
  }

  dimension_group: due {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."DUE_AT" AS TIMESTAMP_NTZ) ;;
    description: "Task deadline"
  }

  dimension_group: updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
    description: "When the task was updated"
  }

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
    description: "Task description, kind of the same as Jira ticket description"
  }

  dimension: assignee_email {
    type: string
    sql: ${TABLE}."ASSIGNEE_EMAIL" ;;
    description: "Assignee email from dim_user view"
  }

  dimension: country {
    type: string
    sql: ${TABLE}."COUNTRY" ;;
    description: "Country code"
  }

  dimension: redirect_to_url {
    type: string
    sql: ${TABLE}."REDIRECT_TO_URL" ;;
    description: "Redirect URL to redirect the user to"
  }

  dimension_group: escalated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."ESCALATED_AT" AS TIMESTAMP_NTZ) ;;
    description: "First time task status was changed to ESCALATED"
  }

  dimension_group: first_status_change {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."FIRST_STATUS_CHANGE_AT" AS TIMESTAMP_NTZ) ;;
    description: "First time task status was changed"
  }

  dimension_group: moved_in_progress {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."MOVED_IN_PROGRESS_AT" AS TIMESTAMP_NTZ) ;;
    description: "First time task status was changed to IN_PROGRESS"
  }

  dimension_group: moved_to_do {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."MOVED_TO_DO_AT" AS TIMESTAMP_NTZ) ;;
    description: "First time task status was changed to TO_DO"
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
    description: "Task name"
  }

  dimension: is_breached_sla {
    type: yesno
    sql: ${TABLE}."IS_BREACHED_SLA" ;;
    description: "True if completed or current time higher than due_at time"
  }

  dimension: source_id {
    type: number
    sql: ${TABLE}."SOURCE_ID" ;;
    description: "The source entity for which this task was created"
  }

  dimension: source_type {
    type: string
    sql: ${TABLE}."SOURCE_TYPE" ;;
    description: "Model type of the associated entity based on sourceId"
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
    description: "Task status"
  }

  dimension: time_in_escalated_minutes {
    type: number
    sql: ${TABLE}."TIME_IN_ESCALATED_MINUTES" ;;
    description: "Time task was in ESCALATED status in minutes"
  }

  dimension: sla_time_seconds {
    type: number
    sql: ${TABLE}."SLA_TIME_SECONDS" ;;
    description: "Current SLA time in seconds"
  }

  dimension: sla_time_seconds_historic {
    type: number
    sql: ${TABLE}."SLA_TIME_SECONDS_HISTORIC" ;;
    description: "SLA time in seconds at the moment of creating the task"
  }

  dimension: high_priority {
    type: number
    sql: ${TABLE}."HIGH_PRIORITY" ;;
    description: "Task high priority. It is only informed when a task is marked as high priority, so that tasks appear at the top of the list to be completed faster. When the priority is removed, the value goes back to 0"
  }

  dimension: time_on_hold_minutes {
    type: number
    sql: ${TABLE}."TIME_ON_HOLD_MINUTES" ;;
    description: "Time task was in ON_HOLD status in minutes"
  }
#}

#################
#--- MEASURES---#
#################

#{
  measure: count_tasks {
    type: count
    drill_fields: [drill_details*]
    description: "The number of tasks"
    value_format_name: decimal_0
  }

  measure: count_breached_sla_tasks {
    type: count_distinct
    sql: ${task_id};;
    filters: [is_breached_sla: "yes"]
    drill_fields: [drill_details*]
    description: "The number of tasks that breached SLA"
    value_format_name: decimal_0
  }

  measure: count_source_types {
    type: count_distinct
    sql: ${source_type};;
    drill_fields: [drill_details*]
    description: "The number of distinct source types"
    value_format_name: decimal_0
  }

  measure: avg_handling_time {
    type: average
    sql: datediff(minutes, ${assigned_raw}, ${completed_raw});;
    drill_fields: [drill_details*]
    description: "Time case was first assigned till DONE status in minutes"
    value_format_name: decimal_0
  }

  measure: avg_handling_time_excluding_on_hold {
    type: average
    sql: datediff(minutes, ${assigned_raw}, ${completed_raw}) - coalesce(${time_on_hold_minutes}, 0);;
    drill_fields: [drill_details*]
    description: "Time case was first assigned till COMPLETED status excluding time task was in ON_HOLD status in minutes"
    value_format_name: decimal_0
  }

  measure: avg_resolution_time {
    type: average
    sql: datediff(minutes, ${created_raw}, ${completed_raw});;
    drill_fields: [drill_details*]
    description: "Time from the creation to resolution in minutes"
    value_format_name: decimal_0
  }

  measure: avg_resolution_time_excluding_escalated {
    type: average
    sql: datediff(minutes, ${created_raw}, ${completed_raw}) - coalesce(${time_in_escalated_minutes}, 0);;
    drill_fields: [drill_details*]
    description: "Time from the creation to resolution excluding time task was in ESCALATED status in minutes"
    value_format_name: decimal_0
  }

  measure: avg_resolution_time_excluding_escalated_and_on_hold {
    type: average
    sql: datediff(minutes, ${created_raw}, ${completed_raw}) - coalesce(${time_in_escalated_minutes}, 0) - coalesce(${time_on_hold_minutes}, 0);;
    drill_fields: [drill_details*]
    description: "Time from the creation to resolution excluding time task was in ESCALATED and ON_HOLD status in minutes"
    value_format_name: decimal_0
  }

  measure: avg_escalated_time {
    type: average
    sql: ${time_in_escalated_minutes};;
    drill_fields: [drill_details*]
    description: "Time task was in ESCALATED status in minutes"
    value_format_name: decimal_0
  }

  measure: avg_on_hold_time {
    type: average
    sql: ${time_on_hold_minutes};;
    drill_fields: [drill_details*]
    description: "Time task was in ON_HOLD status in minutes"
    value_format_name: decimal_0
  }

  measure: avg_first_assign_time {
    type: average
    sql: datediff(minutes, ${created_raw}, ${assigned_raw});;
    drill_fields: [drill_details*]
    description: "Time from the creation to first assign in minutes"
    value_format_name: decimal_0
  }

  measure: avg_first_response_time {
    type: average
    sql: datediff(minutes, ${created_raw}, ${first_status_change_raw});;
    drill_fields: [drill_details*]
    description: "Time from the creation to first status change in minutes"
    value_format_name: decimal_0
  }

  measure: pct_breached_sla {
    type: number
    sql: ${count_breached_sla_tasks}/${count_tasks};;
    drill_fields: [drill_details*]
    description: "The share of tasks that breached SLA"
    value_format_name: percent_1
  }
}
#}
