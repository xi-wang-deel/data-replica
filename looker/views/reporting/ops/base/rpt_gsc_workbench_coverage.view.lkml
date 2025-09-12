view: rpt_gsc_workbench_coverage {
  sql_table_name: 
   -- if dev -- dev_analytics.rpt_ops.rpt_gsc_workbench_coverage
   -- if prod -- analytics.rpt_ops.rpt_gsc_workbench_coverage
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'IGNACIO_CHAIA' ;;
## Created date:09/11/25;;
## Updated date:09/11/25;;
## Description:'Base view for GSC workbench coverage reporting. Maps agent schedules to workbench tasks with SLA tracking and employee context.';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: schedule_task_key {
    type: string
    primary_key: yes
    sql: ${TABLE}.schedule_task_key ;;
    description: "Unique key of the record (schedule x task)"
    group_label: "1 - Keys & IDs"
  }

  dimension: gsc_workbench_schedule_id {
    type: number
    sql: ${TABLE}.gsc_workbench_schedule_id ;;
    description: "Ingest row number, serving as the unique identifier for each GSC workbench schedule record"
    group_label: "1 - Keys & IDs"
  }

  dimension: task_id {
    type: string
    sql: ${TABLE}.task_id ;;
    description: "ID of the Ops Workbench task."
    group_label: "1 - Keys & IDs"
  }

  dimension: task_configuration_id {
    type: string
    sql: ${TABLE}.task_configuration_id ;;
    description: "Task configuration attached to this task. Reference to ops_workbench.task_configurations.id"
    group_label: "1 - Keys & IDs"
  }

  dimension: assignee_user_id {
    type: number
    sql: ${TABLE}.assignee_user_id ;;
    description: "Foreign key to Users table from public schema (public.users.id)"
    group_label: "1 - Keys & IDs"
  }

  dimension: process_step_id {
    type: string
    sql: ${TABLE}.process_step_id ;;
    description: "The ID of the process step."
    group_label: "1 - Keys & IDs"
  }

  dimension: process_id {
    type: string
    sql: ${TABLE}.process_id ;;
    description: "Reference to the Process"
    group_label: "1 - Keys & IDs"
  }

  dimension: deel_people_id {
    type: string
    sql: ${TABLE}.deel_people_id ;;
    description: "HRIS Profile ID of the Worker"
    group_label: "1 - Keys & IDs"
  }

  dimension: agent_slack_user_id {
    type: string
    sql: ${TABLE}.agent_slack_user_id ;;
    description: "User slack id"
    group_label: "1 - Keys & IDs"
  }

  dimension: agent_name {
    type: string
    sql: ${TABLE}.agent_name ;;
    description: "Name of the GSC agent assigned to the schedule window"
    group_label: "2 - Agent Information"
  }

  dimension: agent_email {
    type: string
    sql: ${TABLE}.agent_email ;;
    description: "Email of the GSC agent assigned to the schedule window"
    group_label: "2 - Agent Information"
  }

  dimension: schedule_name {
    type: string
    sql: ${TABLE}.schedule_name ;;
    description: "Friendly name for the schedule configuration (e.g., 'GSC ONB Watchman')."
    group_label: "3 - Schedule Information"
  }

  dimension: agent_manager_name {
    type: string
    sql: ${TABLE}.agent_manager_name ;;
    description: "The preferred name of the worker's manager."
    group_label: "2 - Agent Information"
  }

  dimension: agent_manager_email {
    type: string
    sql: ${TABLE}.agent_manager_email ;;
    description: "The work email of the worker's manager."
    group_label: "2 - Agent Information"
  }

  dimension: agent_department {
    type: string
    sql: ${TABLE}.agent_department ;;
    description: "The worker department"
    group_label: "2 - Agent Information"
  }

  dimension: agent_department_top {
    type: string
    sql: ${TABLE}.agent_department_top ;;
    description: "The top level department in the department hierarchy. Some examples are: R&D, S&M, G&A"
    group_label: "2 - Agent Information"
  }

  dimension: manager_hierarchy {
    type: string
    sql: ${TABLE}.manager_hierarchy ;;
    description: "The hierarchy structure of the managers. It brings the name of every manager beginning from the direct manager all the way up to the CEO."
    group_label: "2 - Agent Information"
  }

  dimension: agent_group {
    type: string
    sql: ${TABLE}.agent_group ;;
    description: "Name of the group that the Worker's contract is in. Groups can be created by a client to organize workers by team, type, or other classification."
    group_label: "2 - Agent Information"
  }

  dimension: source_type {
    type: string
    sql: ${TABLE}.source_type ;;
    description: "Type of task"
    group_label: "4 - Task Details"
  }

  dimension: task_name {
    type: string
    sql: ${TABLE}.task_name ;;
    description: "Task name"
    group_label: "4 - Task Details"
  }

  dimension: task_description {
    type: string
    sql: ${TABLE}.task_description ;;
    description: "Task description, kind of the same as Jira ticket description"
    group_label: "4 - Task Details"
  }

  dimension: task_type_name {
    type: string
    sql: ${TABLE}.task_type_name ;;
    description: "The name of task type."
    group_label: "4 - Task Details"
  }

  dimension: task_status {
    type: string
    sql: ${TABLE}.task_status ;;
    description: "Task status"
    group_label: "4 - Task Details"
  }

  dimension: team_name {
    type: string
    sql: ${TABLE}.team_name ;;
    description: "Team name"
    group_label: "4 - Task Details"
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
    description: "Country code"
    group_label: "4 - Task Details"
  }

  dimension: country_name {
    type: string
    sql: ${TABLE}.country_name ;;
    description: "Country full name"
    group_label: "4 - Task Details"
  }

  dimension: admin_link {
    type: string
    sql: ${TABLE}.admin_link ;;
    description: "Concatenated link to access workbench task in admin directly"
    hidden: yes
    group_label: "4 - Task Details"
  }

  dimension: high_priority {
    type: number
    sql: ${TABLE}.high_priority ;;
    description: "It is only informed when a task is marked as high priority, so that tasks appear at the top of the list to be completed faster. When the priority is removed, the value goes back to 0. It gives the order in which they appear in the list (higher value first)"
    group_label: "5 - SLA & Performance"
  }

  dimension: sla_time_seconds {
    type: number
    sql: ${TABLE}.sla_time_seconds ;;
    description: "SLA time in seconds"
    group_label: "5 - SLA & Performance"
  }

  dimension: sla_time_seconds_historic {
    type: number
    sql: ${TABLE}.sla_time_seconds_historic ;;
    description: "SLA time in seconds at the moment of creating the task"
    group_label: "5 - SLA & Performance"
  }

  dimension: is_breached_sla {
    type: yesno
    sql: ${TABLE}.is_breached_sla ;;
    description: "True if completed time or current time higher than due_at time"
    group_label: "5 - SLA & Performance"
  }

  dimension: is_close_to_breach_sla {
    type: yesno
    sql: ${TABLE}.is_close_to_breach_sla ;;
    description: "True if completed time or current time is closer than 2 days from the due_date."
    group_label: "5 - SLA & Performance"
  }

  dimension: is_reopened {
    type: yesno
    sql: ${TABLE}.is_reopened ;;
    description: "Whether or not the task had status either closed or completed at some point and was transitioned to status escalated, in progress, on hold, or to do at some time after"
    group_label: "5 - SLA & Performance"
  }

  dimension: is_task_config_archived {
    type: yesno
    sql: ${TABLE}.is_task_config_archived ;;
    description: "Indicates whether the task configuration is archived."
    group_label: "5 - SLA & Performance"
  }

  dimension: schedule_start_date {
    type: date
    sql: ${TABLE}.schedule_start_date ;;
    description: "Start date of the schedule assignment"
    group_label: "3 - Schedule Information"
  }

  dimension: schedule_end_date {
    type: date
    sql: ${TABLE}.schedule_end_date ;;
    description: "End date of the schedule assignment"
    group_label: "3 - Schedule Information"
  }

  dimension_group: schedule_start_timestamp_utc {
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
    sql: ${TABLE}.schedule_start_timestamp_utc ;;
    description: "Start timestamp (UTC) of the schedule window, created from schedule_start_date and schedule_start_time"
    group_label: "3 - Schedule Information"
  }

  dimension_group: schedule_end_timestamp_utc {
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
    sql: ${TABLE}.schedule_end_timestamp_utc ;;
    description: "End timestamp (UTC) of the schedule window, created from schedule_end_date and schedule_end_time"
    group_label: "3 - Schedule Information"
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
    group_label: "6 - Task Timeline"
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
    group_label: "6 - Task Timeline"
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
    group_label: "6 - Task Timeline"
  }

  dimension_group: moved_in_progress_at {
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
    sql: ${TABLE}.moved_in_progress_at ;;
    description: "First time task status was changed to 'IN_PROGRESS'"
    group_label: "6 - Task Timeline"
  }

  dimension_group: moved_to_do_at {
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
    sql: ${TABLE}.moved_to_do_at ;;
    description: "First time task status was changed to 'TO_DO'"
    group_label: "6 - Task Timeline"
  }

  dimension_group: assigned_at {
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
    sql: ${TABLE}.assigned_at ;;
    description: "First time task was assigned to agent"
    group_label: "6 - Task Timeline"
  }

  dimension_group: escalated_at {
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
    sql: ${TABLE}.escalated_at ;;
    description: "First time task status was changed to 'ESCALATED'"
    group_label: "6 - Task Timeline"
  }

  dimension_group: on_hold_at {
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
    sql: ${TABLE}.on_hold_at ;;
    description: "First time task status was changed to 'ON HOLD'"
    group_label: "6 - Task Timeline"
  }

  dimension_group: first_status_change_at {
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
    sql: ${TABLE}.first_status_change_at ;;
    description: "First time task status was changed to 'ESCALATED'"
    group_label: "6 - Task Timeline"
  }

  dimension_group: last_reopened_at {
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
    sql: ${TABLE}.last_reopened_at ;;
    description: "This column works in conjunction with `is_reopened` and when `is_reopened = true`. Timestamp when the task was most recently transitioned to status escalated, in progress, on hold, or to do."
    group_label: "6 - Task Timeline"
  }

#}


}
