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
    type: number
    sql: ${sla_time_seconds} / 3600.0 ;;
    description: "SLA time in hours"
    group_label: "5 - SLA & Performance"
    value_format_name: decimal_1
  }

  dimension: sla_time_days {
    type: number
    sql: ${sla_time_seconds} / 86400.0 ;;
    description: "SLA time in days"
    group_label: "5 - SLA & Performance"
    value_format_name: decimal_2
  }

  dimension: sla_status {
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
    type: duration
    intervals: [hour]
    sql_start: ${schedule_start_timestamp_utc_raw} ;;
    sql_end: ${schedule_end_timestamp_utc_raw} ;;
    description: "Duration of the schedule window"
    group_label: "3 - Schedule Information"
  }

  dimension_group: time_to_completion {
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
    type: count
    description: "Total number of tasks"
    drill_fields: [task_details*]
    group_label: "Totals"
  }

  measure: count_completed_tasks {
    type: count
    filters: [task_status: "COMPLETED,CLOSED"]
    description: "Number of completed tasks"
    drill_fields: [task_details*]
    group_label: "Totals"
  }

  measure: count_in_progress_tasks {
    type: count
    filters: [task_status: "IN_PROGRESS,ASSIGNED"]
    description: "Number of tasks currently in progress"
    drill_fields: [task_details*]
    group_label: "Totals"
  }

  measure: count_not_started_tasks {
    type: count
    filters: [task_status: "TO_DO,OPEN"]
    description: "Number of tasks not yet started"
    drill_fields: [task_details*]
    group_label: "Totals"
  }

  measure: count_breached_sla_tasks {
    type: count
    filters: [is_breached_sla: "yes"]
    description: "Number of tasks that breached SLA"
    drill_fields: [sla_details*]
    group_label: "Totals"
  }

  measure: sla_breach_rate {
    type: number
    sql: ${count_breached_sla_tasks} / NULLIF(${count_tasks}, 0) ;;
    value_format_name: percent_2
    description: "Percentage of tasks that breached SLA"
    drill_fields: [sla_details*]
    group_label: "Totals"
  }

#}

}
