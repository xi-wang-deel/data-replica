view: fact_ops_workbench_process_steps {
  sql_table_name:
   -- if dev -- dev_analytics.ops_workbench.fact_ops_workbench_process_steps
   -- if prod -- analytics.ops_workbench.fact_ops_workbench_process_steps
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LUIZ_BRITO' ;;
## Created date:10/28/24;;
## Updated date:10/28/24;;
## Description:'View stores data of workbench long processes on a step level';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: process_step_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.process_step_id ;;
    description: "The ID of the process step."
  }

  dimension: process_id {
    type: string
    sql: ${TABLE}.process_id ;;
    link: {
      label: "Deel Admin"
      url: "https://admin.deel.network/ops-workbench-processes/{{ value }}"
    }
    description: "fk of table - process_id"
  }

  dimension: ops_team_id {
    type: string
    sql: ${TABLE}.ops_team_id ;;
    description: "The ID of the Ops team."
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The Organization which owns this Process"
  }

  dimension: worker_hris_profile_id {
    type: string
    sql: ${TABLE}.worker_hris_profile_id ;;
    description: "The Worker profile associated to this Process"
  }

  dimension: task_id {
    type: string
    sql: ${TABLE}.task_id ;;
    description: "Primary key"
  }

  dimension: assignee_id {
    type: string
    sql: ${TABLE}.assignee_id ;;
    description: "The user that is assigned to the case, null if not assigned. Reference to ops_workbench.ops_users.id"
  }

  dimension: assignee_user_id {
    type: number
    sql: ${TABLE}.assignee_user_id ;;
    description: "Foreign key to Users table from public schema (public.users.id)"
  }

  dimension: process_template_name {
    type: string
    sql: ${TABLE}.process_template_name ;;
    description: "Process template name."
  }

  dimension: process_name {
    type: string
    sql: ${TABLE}.process_name ;;
    description: "Process name"
  }

  dimension: process_status {
    type: string
    sql: ${TABLE}.process_status ;;
    description: "The status of the process. Can be `not_started`, `in_progress`, `closed` or `completed`."
  }

  dimension: process_url {
    type: string
    sql: ${TABLE}.process_url ;;
    description: "URL of the process in Deel Admin."
  }

  dimension: process_internal_description {
    type: string
    sql: ${TABLE}.process_internal_description ;;
    description: "Process internal description"
  }

  dimension: process_country {
    type: string
    sql: ${TABLE}.process_country ;;
    description: "Country code of the process."
  }

  dimension: team_name {
    type: string
    sql: ${TABLE}.team_name ;;
    description: "The name of the team associated with the process template."
  }

  dimension: step_type {
    type: string
    sql: ${TABLE}.step_type ;;
    description: "The process step type, can be internal or external."
  }

  dimension: task_url {
    type: string
    sql: ${TABLE}.task_url ;;
    description: "Concatenated link to access workbench task in admin directly"
  }

  dimension: task_status {
    type: string
    sql: ${TABLE}.task_status ;;
    description: "Task status"
  }

  dimension: task_description {
    type: string
    sql: ${TABLE}.task_description ;;
    description: "Task description, kind of the same as Jira ticket description"
  }

  dimension: step_number {
    type: number
    sql: ${TABLE}.step_number ;;
    value_format_name: decimal_0
    description: "The process step number"
  }

  dimension: activation_delay_hours {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.activation_delay_hours ;;
    description: "Activation delay in hours for the process step.
    Managers can set a delay for the next task to begin after the current task is completed. This delay can be applied to any task except the first in the sequence, for which it is disabled."
  }

  dimension: is_process_completed {
    type: yesno
    sql: ${TABLE}.is_process_completed ;;
    description: "Flags if the process has been completed or closed."
  }

  dimension: is_process_sla_breached {
    type: yesno
    sql: ${TABLE}.is_process_sla_breached ;;
    description: "Flags if the process has breached its SLA based on due dates and completion times."
  }

  dimension: is_task_completed {
    type: yesno
    sql: ${TABLE}.is_task_completed ;;
    description: "Indicates if the task has been marked as completed or closed."
  }

  dimension: is_task_sla_breached {
    type: yesno
    sql: ${TABLE}.is_task_sla_breached ;;
    description: "True if completed or current time higher than due_at time"
  }

  dimension: process_owner_email {
    type: string
    sql: ${TABLE}.process_owner_email ;;
    description: "Email of the process owner"
  }

  dimension: ops_owner_user_id {
    type: string
    sql: ${TABLE}.ops_owner_user_id ;;
    description: "user_id of the process owner"
  }

  dimension: assignee_email {
    type: string
    sql: ${TABLE}.assignee_email ;;
    description: "Email of the assigne of the task"
  }

  dimension_group: process_started_at {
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
    sql: ${TABLE}.process_started_at ;;
    description: "Timestamp when the process started"
  }

  dimension_group: process_estimated_due_at {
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
    sql: ${TABLE}.process_estimated_due_at ;;
    description: "Estimated due date for the process"
  }

  dimension_group: process_completed_at {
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
    sql: ${TABLE}.process_completed_at ;;
    description: "Timestamp when the process was completed."
  }

  dimension_group: process_created_at {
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
    sql: ${TABLE}.process_created_at ;;
    description: "Timestamp from when the Process was created."
  }

  dimension_group: process_updated_at {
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
    sql: ${TABLE}.process_updated_at ;;
    description: "Timestamp from the last time the Process was updated"
  }

  dimension_group: task_created_at {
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
    sql: ${TABLE}.task_created_at ;;
    description: "Timestamp when the task was created"
  }

  dimension_group: task_updated_at {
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
    sql: ${TABLE}.task_updated_at ;;
    description: "Timestamp when the task was updated"
  }

  dimension_group: task_due_at {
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
    sql: ${TABLE}.task_due_at ;;
    description: "Timestamp when the task is due"
  }

  dimension_group: task_completed_at {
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
    sql: ${TABLE}.task_completed_at ;;
    description: "Timestamp when the task was marked as completed"
  }

#}

#}

#}

#################
#--- MEASURES---#
#################

#{
  measure: count_distinct_steps {
    type: count_distinct
    sql: ${process_step_id} ;;
    description: "The number of distinct steps"
    value_format_name: decimal_0
  }

#{
  measure: count_distinct_processes {
    type: count_distinct
    sql: ${process_id} ;;
    description: "The number of distinct processes"
    value_format_name: decimal_0
  }

#{
  measure: count_distinct_tasks {
    type: count_distinct
    sql: ${task_id} ;;
    description: "The number of distinct tasks"
    value_format_name: decimal_0
  }
}
#}
