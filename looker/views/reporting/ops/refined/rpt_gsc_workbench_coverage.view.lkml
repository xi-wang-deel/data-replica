include: "/looker/views/reporting/ops/base/rpt_gsc_workbench_coverage.view.lkml"

view: +rpt_gsc_workbench_coverage {

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'IGNACIO_CHAIA' ;;
## Created date:09/11/25;;
## Updated date:09/11/25;;
## Description:'Refined view for GSC workbench coverage with business logic, derived dimensions, measures, and drill sets.';;

#}

##################
#---DRILL SETS---#
##################

#{

  set: task_details {
    fields: [
      task_id,
      task_name,
      task_status,
      source_type,
      task_type_name,
      task_due_at_date,
      agent_name,
      schedule_name
    ]
  }

  set: agent_details {
    fields: [
      agent_name,
      agent_email,
      agent_department,
      agent_department_top,
      agent_manager_name,
      count_tasks
    ]
  }

  set: sla_details {
    fields: [
      task_id,
      task_name,
      agent_name,
      task_due_at_date,
      is_breached_sla,
      is_close_to_breach_sla,
      sla_time_hours,
      task_status
    ]
  }

  set: schedule_details {
    fields: [
      schedule_name,
      agent_name,
      schedule_start_timestamp_utc_date,
      schedule_end_timestamp_utc_date,
      count_tasks,
      sla_breach_rate
    ]
  }

  set: timeline_details {
    fields: [
      task_id,
      task_name,
      task_created_at_date,
      task_due_at_date,
      task_completed_at_date,
      assigned_at_date,
      agent_name,
      task_status
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: sla_time_hours {
    label: "SLA Time Hours"
    type: number
    sql: ${sla_time_seconds} / 3600.0 ;;
    description: "SLA time in hours"
    group_label: "5 - SLA & Performance"
    value_format_name: decimal_1
  }

  dimension: sla_time_days {
    label: "SLA Time Days"
    type: number
    sql: ${sla_time_seconds} / 86400.0 ;;
    description: "SLA time in days"
    group_label: "5 - SLA & Performance"
    value_format_name: decimal_2
  }

  dimension: sla_status {
    label: "SLA Status"
    type: string
    sql: CASE 
           WHEN ${is_breached_sla} THEN 'Breached'
           WHEN ${is_close_to_breach_sla} THEN 'At Risk'
           ELSE 'On Track'
         END ;;
    description: "SLA status classification"
    group_label: "5 - SLA & Performance"
  }

  dimension: is_weekend_schedule {
    label: "Is Weekend Schedule?"
    type: yesno
    sql: DAYOFWEEK(${schedule_start_timestamp_utc_date}) IN (1, 7) 
         OR DAYOFWEEK(${schedule_end_timestamp_utc_date}) IN (1, 7) ;;
    description: "Whether the schedule includes weekend days"
    group_label: "3 - Schedule Information"
  }

  dimension: admin_link_html {
    type: string
    label: "View task in WorkBench"
    sql: ${admin_link} ;;
    html: <a href="{{ value }}" target="_blank">
            <img src="http://www.google.com/s2/favicons?domain=admin.deel.network" width="16" height="16"> 
            View Task in WorkBench
          </a> ;;
    description: "Link to view task in WorkBench"
    group_label: "4 - Task Details"
  }

  dimension_group: schedule_window_duration {
    label: "Schedule Window Duration"
    type: duration
    intervals: [hour]
    sql_start: ${schedule_start_timestamp_utc_raw} ;;
    sql_end: ${schedule_end_timestamp_utc_raw} ;;
    description: "Duration of the schedule window"
    group_label: "3 - Schedule Information"
  }

  dimension_group: time_to_completion {
    label: "Time to Completion"
    type: duration
    intervals: [hour, day]
    sql_start: ${task_created_at_raw} ;;
    sql_end: ${task_completed_at_raw} ;;
    description: "Time from task creation to completion"
    group_label: "6 - Task Timeline"
  }

#}

##################
#---MEASURES---#
##################

#{

  measure: count_tasks {
    label: "Tasks #"
    type: count
    description: "Total number of tasks"
    drill_fields: [task_details*]
    group_label: "Totals"
  }

  measure: count_completed_tasks {
    label: "Tasks Completed #"
    type: count
    filters: [task_status: "COMPLETED,CLOSED"]
    description: "Number of completed tasks"
    drill_fields: [task_details*]
    group_label: "Totals"
  }

  measure: count_in_progress_tasks {
    label: "Tasks In Progress #"
    type: count
    filters: [task_status: "IN_PROGRESS,ASSIGNED"]
    description: "Number of tasks currently in progress"
    drill_fields: [task_details*]
    group_label: "Totals"
  }

  measure: count_not_started_tasks {
    label: "Tasks Not Started #"
    type: count
    filters: [task_status: "TO_DO,OPEN"]
    description: "Number of tasks not yet started"
    drill_fields: [task_details*]
    group_label: "Totals"
  }

  measure: count_breached_sla_tasks {
    label: "Tasks Breached SLA #"
    type: count
    filters: [is_breached_sla: "yes"]
    description: "Number of tasks that breached SLA"
    drill_fields: [sla_details*]
    group_label: "Totals"
  }

  measure: sla_breach_rate {
    label: "SLA Breach Rate %"
    type: number
    sql: ${count_breached_sla_tasks} / NULLIF(${count_tasks}, 0) ;;
    value_format_name: percent_2
    description: "Percentage of tasks that breached SLA"
    drill_fields: [sla_details*]
    group_label: "Totals"
  }

  # SCHEDULED TASKS MEASURES
  measure: count_scheduled_tasks {
    label: "Scheduled Tasks #"
    type: count
    filters: [has_schedule_config: "yes"]
    description: "Total number of tasks with schedule configuration"
    drill_fields: [task_details*]
    group_label: "Scheduled Tasks"
  }

  measure: count_scheduled_completed_tasks {
    label: "Scheduled Tasks Completed #"
    type: count
    filters: [
      has_schedule_config: "yes",
      task_status: "COMPLETED,CLOSED"
    ]
    description: "Number of scheduled tasks that were completed"
    drill_fields: [task_details*]
    group_label: "Scheduled Tasks"
  }

  measure: count_scheduled_in_progress_tasks {
    label: "Scheduled Tasks In Progress #"
    type: count
    filters: [
      has_schedule_config: "yes",
      task_status: "IN_PROGRESS,ASSIGNED"
    ]
    description: "Number of scheduled tasks currently in progress"
    drill_fields: [task_details*]
    group_label: "Scheduled Tasks"
  }

  measure: count_scheduled_not_started_tasks {
    label: "Scheduled Tasks Not Started #"
    type: count
    filters: [
      has_schedule_config: "yes",
      task_status: "TO_DO,OPEN"
    ]
    description: "Number of scheduled tasks not yet started"
    drill_fields: [task_details*]
    group_label: "Scheduled Tasks"
  }

  measure: count_scheduled_breached_sla_tasks {
    label: "Scheduled Tasks Breached SLA #"
    type: count
    filters: [
      has_schedule_config: "yes",
      is_breached_sla: "yes"
    ]
    description: "Number of scheduled tasks that breached SLA"
    drill_fields: [sla_details*]
    group_label: "Scheduled Tasks"
  }

  measure: scheduled_sla_breach_rate {
    label: "Scheduled SLA Breach Rate %"
    type: number
    sql: ${count_scheduled_breached_sla_tasks} / NULLIF(${count_scheduled_tasks}, 0) ;;
    value_format_name: percent_2
    description: "Percentage of scheduled tasks that breached SLA"
    drill_fields: [sla_details*]
    group_label: "Scheduled Tasks"
  }

  # NOT SCHEDULED TASKS MEASURES
  measure: count_not_scheduled_tasks {
    label: "Not Scheduled Tasks #"
    type: count
    filters: [has_schedule_config: "no"]
    description: "Total number of tasks without schedule configuration (coverage gaps)"
    drill_fields: [task_details*]
    group_label: "Not Scheduled Tasks"
  }

  measure: count_not_scheduled_completed_tasks {
    label: "Not Scheduled Tasks Completed #"
    type: count
    filters: [
      has_schedule_config: "no",
      task_status: "COMPLETED,CLOSED"
    ]
    description: "Number of unscheduled tasks that were completed"
    drill_fields: [task_details*]
    group_label: "Not Scheduled Tasks"
  }

  measure: count_not_scheduled_in_progress_tasks {
    label: "Not Scheduled Tasks In Progress #"
    type: count
    filters: [
      has_schedule_config: "no",
      task_status: "IN_PROGRESS,ASSIGNED"
    ]
    description: "Number of unscheduled tasks currently in progress"
    drill_fields: [task_details*]
    group_label: "Not Scheduled Tasks"
  }

  measure: count_not_scheduled_not_started_tasks {
    label: "Not Scheduled Tasks Not Started #"
    type: count
    filters: [
      has_schedule_config: "no",
      task_status: "TO_DO,OPEN"
    ]
    description: "Number of unscheduled tasks not yet started"
    drill_fields: [task_details*]
    group_label: "Not Scheduled Tasks"
  }

  measure: count_not_scheduled_breached_sla_tasks {
    label: "Not Scheduled Tasks Breached SLA #"
    type: count
    filters: [
      has_schedule_config: "no",
      is_breached_sla: "yes"
    ]
    description: "Number of unscheduled tasks that breached SLA"
    drill_fields: [sla_details*]
    group_label: "Not Scheduled Tasks"
  }

  measure: not_scheduled_sla_breach_rate {
    label: "Not Scheduled SLA Breach Rate %"
    type: number
    sql: ${count_not_scheduled_breached_sla_tasks} / NULLIF(${count_not_scheduled_tasks}, 0) ;;
    value_format_name: percent_2
    description: "Percentage of unscheduled tasks that breached SLA"
    drill_fields: [sla_details*]
    group_label: "Not Scheduled Tasks"
  }
  
#}

}
