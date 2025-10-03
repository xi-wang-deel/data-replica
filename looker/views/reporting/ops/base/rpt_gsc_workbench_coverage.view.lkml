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
## Description:'Base view for GSC workbench coverage reporting. Maps agent schedules to workbench tasks with SLA tracking, employee context, and previous agent analysis for tasks due within 1 hour of schedule start.';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: schedule_task_key {
    label: "Schedule Task Key"
    type: string
    primary_key: yes
    sql: ${TABLE}.schedule_task_key ;;
    description: "Unique key of the record (schedule x task)"
    group_label: "1 - Keys & IDs"
  }

  dimension: gsc_workbench_schedule_id {
    label: "Schedule ID"
    type: number
    sql: ${TABLE}.gsc_workbench_schedule_id ;;
    description: "Ingest row number, serving as the unique identifier for each GSC workbench schedule record"
    group_label: "1 - Keys & IDs"
  }

  dimension: previous_gsc_workbench_schedule_id {
    label: "Previous Schedule ID"
    type: number
    sql: ${TABLE}.previous_gsc_workbench_schedule_id ;;
    description: "Unique identifier of the previous GSC workbench schedule that ended before this task's due time. Only populated for tasks due within 1 hour of the current schedule start."
    group_label: "1 - Keys & IDs"
  }

  dimension: task_id {
    label: "Task ID"
    type: string
    sql: ${TABLE}.task_id ;;
    description: "ID of the Ops Workbench task."
    group_label: "1 - Keys & IDs"
  }

  dimension: task_configuration_id {
    label: "Task Configuration ID"
    type: string
    sql: ${TABLE}.task_configuration_id ;;
    description: "Task configuration attached to this task. Reference to ops_workbench.task_configurations.id"
    group_label: "1 - Keys & IDs"
  }

  dimension: assignee_user_id {
    label: "Assignee User ID"
    type: number
    sql: ${TABLE}.assignee_user_id ;;
    description: "Foreign key to Users table from public schema (public.users.id)"
    group_label: "1 - Keys & IDs"
  }

  dimension: process_step_id {
    label: "Process Step ID"
    type: string
    sql: ${TABLE}.process_step_id ;;
    description: "The ID of the process step."
    group_label: "1 - Keys & IDs"
  }

  dimension: process_id {
    label: "Process ID"
    type: string
    sql: ${TABLE}.process_id ;;
    description: "Reference to the Process"
    group_label: "1 - Keys & IDs"
  }

  dimension: deel_people_id {
    label: "Deel People ID"
    type: string
    sql: ${TABLE}.deel_people_id ;;
    description: "HRIS Profile ID of the Worker"
    group_label: "1 - Keys & IDs"
  }

  dimension: agent_slack_user_id {
    label: "Agent Slack User ID"
    type: string
    sql: ${TABLE}.agent_slack_user_id ;;
    description: "User slack id"
    group_label: "1 - Keys & IDs"
  }

  dimension: agent_name {
    label: "Agent Name"
    type: string
    sql: ${TABLE}.agent_name ;;
    description: "Name of the GSC agent assigned to the schedule window"
    group_label: "2 - Agent Information"
  }

  dimension: agent_email {
    label: "Agent Email"
    type: string
    sql: ${TABLE}.agent_email ;;
    description: "Email of the GSC agent assigned to the schedule window"
    group_label: "2 - Agent Information"
  }

  dimension: previous_agent_name {
    label: "Previous Agent Name"
    type: string
    sql: ${TABLE}.previous_agent_name ;;
    description: "Name of the agent who was scheduled in the previous shift. Shows 'Not Scheduled' when no previous schedule exists within 1 hour of the task due time."
    group_label: "2 - Agent Information"
  }

  dimension: previous_agent_email {
    label: "Previous Agent Email"
    type: string
    sql: ${TABLE}.previous_agent_email ;;
    description: "Email address of the agent who was scheduled in the previous shift. Shows 'not_scheduled' when no previous schedule exists within 1 hour of the task due time."
    group_label: "2 - Agent Information"
  }

  dimension: schedule_name {
    label: "Schedule Name"
    type: string
    sql: ${TABLE}.schedule_name ;;
    description: "Friendly name for the schedule configuration (e.g., 'GSC ONB Watchman')."
    group_label: "3 - Schedule Information"
  }

  dimension: previous_schedule_name {
    label: "Previous Schedule Name"
    type: string
    sql: ${TABLE}.previous_schedule_name ;;
    description: "Name of the previous schedule that ended before this task's due time. Only populated for tasks due within 1 hour of the current schedule start."
    group_label: "3 - Schedule Information"
  }

  dimension: agent_manager_name {
    label: "Agent Manager Name"
    type: string
    sql: ${TABLE}.agent_manager_name ;;
    description: "The preferred name of the worker's manager."
    group_label: "2 - Agent Information"
  }

  dimension: agent_manager_email {
    label: "Agent Manager Email"
    type: string
    sql: ${TABLE}.agent_manager_email ;;
    description: "The work email of the worker's manager."
    group_label: "2 - Agent Information"
  }

  dimension: agent_department {
    label: "Agent Department"
    type: string
    sql: ${TABLE}.agent_department ;;
    description: "The worker department"
    group_label: "2 - Agent Information"
  }

  dimension: agent_department_top {
    label: "Agent Department Top"
    type: string
    sql: ${TABLE}.agent_department_top ;;
    description: "The top level department in the department hierarchy. Some examples are: R&D, S&M, G&A"
    group_label: "2 - Agent Information"
  }

  dimension: manager_hierarchy {
    label: "Manager Hierarchy"
    type: string
    sql: ${TABLE}.manager_hierarchy ;;
    description: "The hierarchy structure of the managers. It brings the name of every manager beginning from the direct manager all the way up to the CEO."
    group_label: "2 - Agent Information"
  }

  dimension: agent_group {
    label: "Agent Group"
    type: string
    sql: ${TABLE}.agent_group ;;
    description: "Name of the group that the Worker's contract is in. Groups can be created by a client to organize workers by team, type, or other classification."
    group_label: "2 - Agent Information"
  }

  dimension: source_type {
    label: "Source Type"
    type: string
    sql: ${TABLE}.source_type ;;
    description: "Type of task"
    group_label: "4 - Task Details"
  }

  dimension: task_name {
    label: "Task Name"
    type: string
    sql: ${TABLE}.task_name ;;
    description: "Task name"
    group_label: "4 - Task Details"
  }

  dimension: task_description {
    label: "Task Description"
    type: string
    sql: ${TABLE}.task_description ;;
    description: "Task description, kind of the same as Jira ticket description"
    group_label: "4 - Task Details"
  }

  dimension: task_type_name {
    label: "Task Type Name"
    type: string
    sql: ${TABLE}.task_type_name ;;
    description: "The name of task type."
    group_label: "4 - Task Details"
  }

  dimension: task_status {
    label: "Task Status"
    type: string
    sql: ${TABLE}.task_status ;;
    description: "Task status"
    group_label: "4 - Task Details"
  }

  dimension: team_name {
    label: "Team Name"
    type: string
    sql: ${TABLE}.team_name ;;
    description: "Team name"
    group_label: "4 - Task Details"
  }

  dimension: country {
    label: "Country Code"
    type: string
    sql: ${TABLE}.country ;;
    description: "Country code"
    group_label: "4 - Task Details"
  }

  dimension: country_name {
    label: "Country Name"
    type: string
    sql: ${TABLE}.country_name ;;
    description: "Country full name"
    group_label: "4 - Task Details"
  }

  dimension: admin_link {
    label: "Admin Link"
    type: string
    sql: ${TABLE}.admin_link ;;
    description: "Concatenated link to access workbench task in admin directly"
    hidden: yes
    group_label: "4 - Task Details"
  }

  dimension: high_priority {
    label: "High Priority"
    type: number
    sql: ${TABLE}.high_priority ;;
    description: "It is only informed when a task is marked as high priority, so that tasks appear at the top of the list to be completed faster. When the priority is removed, the value goes back to 0. It gives the order in which they appear in the list (higher value first)"
    group_label: "5 - SLA & Performance"
  }

  dimension: sla_time_seconds {
    label: "SLA Time Seconds"
    type: number
    sql: ${TABLE}.sla_time_seconds ;;
    description: "SLA time in seconds"
    group_label: "5 - SLA & Performance"
  }

  dimension: sla_time_seconds_historic {
    label: "SLA Time Seconds Historic"
    type: number
    sql: ${TABLE}.sla_time_seconds_historic ;;
    description: "SLA time in seconds at the moment of creating the task"
    group_label: "5 - SLA & Performance"
  }

  dimension: minutes_from_schedule_start_to_due {
    label: "Minutes From Schedule Start To Due"
    type: number
    sql: ${TABLE}.minutes_from_schedule_start_to_due ;;
    description: "Time difference in minutes between the schedule start timestamp and the task due timestamp. Positive values indicate the task is due after the schedule starts."
    group_label: "5 - SLA & Performance"
  }

  dimension: minutes_since_previous_schedule_end {
    label: "Minutes Since Previous Schedule End"
    type: number
    sql: ${TABLE}.minutes_since_previous_schedule_end ;;
    description: "Time difference in minutes between when the previous schedule ended and when this task is due. Only populated for tasks due within 1 hour of the current schedule start."
    group_label: "5 - SLA & Performance"
  }

  dimension: is_breached_sla {
    label: "Is Breached SLA?"
    type: yesno
    sql: ${TABLE}.is_breached_sla ;;
    description: "True if completed time or current time higher than due_at time"
    group_label: "5 - SLA & Performance"
  }

  dimension: is_close_to_breach_sla {
    label: "Is Close to Breach SLA?"
    type: yesno
    sql: ${TABLE}.is_close_to_breach_sla ;;
    description: "True if completed time or current time is closer than 2 days from the due_date."
    group_label: "5 - SLA & Performance"
  }

  dimension: is_reopened {
    label: "Is Reopened?"
    type: yesno
    sql: ${TABLE}.is_reopened ;;
    description: "Whether or not the task had status either closed or completed at some point and was transitioned to status escalated, in progress, on hold, or to do at some time after"
    group_label: "5 - SLA & Performance"
  }

  dimension: has_schedule_config {
    label: "Has Schedule Config?"
    type: yesno
    sql: ${TABLE}.has_schedule_config ;;
    description: "Boolean flag indicating whether the task was matched to a schedule configuration."
    group_label: "3 - Schedule Information"
  }

  dimension: is_due_within_hour_of_schedule_start {
    label: "Is Due Within Hour Of Schedule Start?"
    type: yesno
    sql: ${TABLE}.is_due_within_hour_of_schedule_start ;;
    description: "Boolean flag indicating whether the task is due within 1 hour (60 minutes) of the schedule start time. Used to identify tasks that may need previous agent context."
    group_label: "3 - Schedule Information"
  }

  dimension: schedule_start_date {
    label: "Schedule Start Date"
    type: date
    sql: ${TABLE}.schedule_start_date ;;
    description: "Start date of the schedule assignment"
    group_label: "3 - Schedule Information"
  }

  dimension: schedule_end_date {
    label: "Schedule End Date"
    type: date
    sql: ${TABLE}.schedule_end_date ;;
    description: "End date of the schedule assignment"
    group_label: "3 - Schedule Information"
  }

  dimension_group: schedule_start_timestamp_utc {
    label: "Schedule Start"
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
    label: "Schedule End"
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

  dimension_group: previous_schedule_end_timestamp_utc {
    label: "Previous Schedule End"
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
    sql: ${TABLE}.previous_schedule_end_timestamp_utc ;;
    description: "UTC timestamp when the previous schedule ended. Only populated for tasks due within 1 hour of the current schedule start."
    group_label: "3 - Schedule Information"
  }

  dimension_group: task_created_at {
    label: "Task Created"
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
    label: "Task Due"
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
    label: "Task Completed"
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
    label: "Moved In Progress"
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
    label: "Moved To Do"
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
    label: "Assigned"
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
    label: "Escalated"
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
    label: "On Hold"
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
    label: "First Status Change"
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
    label: "Last Reopened"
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
