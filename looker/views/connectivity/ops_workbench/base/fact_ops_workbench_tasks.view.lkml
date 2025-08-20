view: fact_ops_workbench_tasks {
  sql_table_name:
    -- if dev -- dev_analytics.ops_workbench.fact_ops_workbench_tasks
    -- if prod -- analytics.ops_workbench.fact_ops_workbench_tasks
    ;;

## Owner: LUIZ_BRITO
## Created date: 2023-09-20
## Updated date: 2025-03-19
## Description: This view stores information about WorkBench tasks that the Ops team needs to measure workflow performance that has been migrated to Admin.

############
#---SETS---#
############

#{
  set: drill_details {
    fields: [
      task_id,
      admin_link,
      name,
      task_type_name,
      assignee_email,
      country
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

  dimension: process_step_id {
    type: string
    sql: ${TABLE}.process_step_id ;;
    description: "Unique ID of the process step"
  }

  dimension: process_id {
    type: string
    sql: ${TABLE}.process_id ;;
    description: "Unique ID of the process"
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

  dimension: ops_users_id {
    type: string
    sql: ${TABLE}."ASSIGNEE_ID" ;;
    description: "The ops user that is assigned to the case, null if not assigned. Reference to ops_workbench.ops_users.id"
  }

  dimension: team_id {
    type: string
    sql: ${TABLE}."TEAM_ID" ;;
    description: "Reference to the Ops Team entity"
  }

  dimension: assignee_user_id {
    type: string
    sql: ${TABLE}."ASSIGNEE_USER_ID" ;;
    description: "The user that is assigned to the onboarding case, null if not assigned"
  }

  dimension: assignee_id {
    type: string
    sql: ${TABLE}."ASSIGNEE_ID" ;;
    description: "The user that is assigned to the onboarding case, null if not assigned"
  }

  dimension: created_by_id {
    type: string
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
    timeframes: [raw, time, hour, hour_of_day, date, week, month, quarter, year, day_of_week, day_of_month]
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

  dimension: country_name {
    type: string
    sql: ${TABLE}."COUNTRY_NAME" ;;
    description: "Country name"
  }

  dimension: redirect_to_url {
    type: string
    sql: ${TABLE}."REDIRECT_TO_URL" ;;
    description: "Redirect URL to redirect the user to"
  }

  dimension: team_name {
    type: string
    sql: ${TABLE}."TEAM_NAME" ;;
    description: "Team name of the task configuration"
  }

  dimension_group: escalated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."ESCALATED_AT" AS TIMESTAMP_NTZ) ;;
    description: "First time task status was changed to ESCALATED"
  }

  dimension_group: on_hold_at {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."ON_HOLD_AT" AS TIMESTAMP_NTZ) ;;
    description: "First time task status was changed to ON HOLD"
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

  dimension_group: last_reopened {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."LAST_REOPENED_AT" AS TIMESTAMP_NTZ) ;;
    description: "Most recent timestamp the task was transitioned to status escalated, in progress, on hold, or to do when the task is indicated to be reopened (is_reopened = yes)"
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

  dimension: is_close_to_breach_sla {
    type: yesno
    sql: ${TABLE}."IS_CLOSE_TO_BREACH_SLA" ;;
    description: "True if completed time or current time is closer than 2 days from the due_date"
  }

  dimension: is_healthy_task {
    type: yesno
    sql: (${is_breached_sla} = 'no' AND ${is_close_to_breach_sla} = 'no') ;;
    description: "Checks if task did not breach SLA and is not close to breach SLA"
  }

  dimension: is_reopened {
    type: yesno
    sql: ${TABLE}."IS_REOPENED" ;;
    description: "True if closed or completed at some time in the past and transitioned to escalated, in progress, on hold, or to do at some time after"
  }

  dimension: source_id {
    type: string
    sql: ${TABLE}."SOURCE_ID" ;;
    description: "The source entity for which this task was created"
  }

  dimension: source_type {
    type: string
    sql: ${TABLE}."SOURCE_TYPE" ;;
    description: "Model type of the associated entity based on sourceId"
  }

  dimension: task_type_name {
    type: string
    sql: ${TABLE}."TASK_TYPE_NAME" ;;
    description: "Task type name from task configuration. Same field as shown in Admin."
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
    description: "Task status"
  }

  dimension: custom_status {
    type: string
    sql: ${TABLE}."CUSTOM_STATUS" ;;
    description: "Current custom status of a task"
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

  dimension: time_on_hold_after_in_progress_minutes {
    type: number
    sql: ${TABLE}.time_on_hold_after_in_progress_minutes ;;
    description: "Total time the task remained in ON_HOLD status in minutes, only counting time after the task was moved to IN_PROGRESS."
  }

  dimension: time_in_escalated_after_in_progress_minutes {
    type: number
    sql: ${TABLE}.time_in_escalated_after_in_progress_minutes ;;
    description: "Total time the task remained in ESCALATED status in minutes, only counting time after the task was moved to IN_PROGRESS."
  }

  dimension: time_paused_after_in_progress_minutes {
    type: number
    sql: ${TABLE}.time_paused_after_in_progress_minutes ;;
    description: "Total time the task SLA was paused in minutes (escalated + on hold), only counting time after the task was moved to IN_PROGRESS."
  }

  dimension: time_to_last_reopened_seconds {
    group_label: "Time to Last Reopened"
    type: number
    sql: ${TABLE}."TIME_TO_LAST_REOPENED_SECONDS" ;;
    description: "Seconds between when the task was last reopened and when the task was last closed or completed before that"
  }

  dimension: created_by_user_email {
    type: string
    sql: ${TABLE}."CREATED_BY_USER_EMAIL" ;;
    description: "Email of the user that created the task"
  }

  dimension: creation_actor_type {
    type: string
    sql: ${TABLE}."CREATION_ACTOR_TYPE" ;;
    description: "Checks if task was created by System or User"
  }

  dimension: conclusion_actor_type {
    type: string
    sql: ${TABLE}."CONCLUSION_ACTOR_TYPE" ;;
    description: "Checks if task was concluded by System or User"
  }

  dimension: task_origin {
    type: string
    sql: ${TABLE}."TASK_ORIGIN" ;;
    description: "Indicates origin by which the task was created: internal_request, admin, nats, request_portal or alicia_redirected"
  }

  dimension: is_task_config_archived {
    type: yesno
    sql: ${TABLE}."IS_TASK_CONFIG_ARCHIVED" ;;
    description: "Indicates if task config is archived or not"
  }

  dimension: custom_fields_details {
    type: string
    sql: ${TABLE}."CUSTOM_FIELDS_DETAILS" ;;
    description: "JSON object mapping each custom field name to its corresponding value for the task"
  }

  dimension: custom_fields_details_document_name{
    type: string
    sql: ${TABLE}."CUSTOM_FIELDS_DETAILS":"Document name"::string ;;
    description: "Document name parsed from custom fields details"
  }

  dimension: custom_fields_details_entity_id{
    type: string
    sql: ${TABLE}."CUSTOM_FIELDS_DETAILS":"Entity ID"::string ;;
    description: "Entity ID parsed from custom fields details"
  }

  dimension: custom_fields_details_entity_name{
    type: string
    sql: ${TABLE}."CUSTOM_FIELDS_DETAILS":"Entity Name"::string ;;
    description: "Entity Name parsed from custom fields details"
  }

  dimension: number_of_sales_credits {
    type: number
    sql: ${TABLE}."NUMBER_OF_SALES_CREDITS" ;;
    description: "Count of unique sales credits linked to a Workbench task"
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
}
#}
