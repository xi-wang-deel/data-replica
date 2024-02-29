view: fact_pcc_tasks {
  label: "payroll"
  sql_table_name: dbt_payroll.fact_pcc_tasks ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:1/5/2024;;
## Updated date:01/05/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      payroll_event_id,
      task_template_id,
      task_name,
      task_type,
      task_state,
      task_due_at,
      task_completed_at,
      completed_by_name,
      action_source]
    }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Primary key. Concatenation of payroll_event_id and task's template_id
    "
  }

  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}.payroll_event_id ;;
    description: "Payroll event id"
  }

  dimension_group: cycle_start {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.cycle_start ;;
    description: "Payroll cycle start date"
  }

  dimension_group: cycle_end {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.cycle_end ;;
    description: "Payroll cycle end date"
  }

  dimension: phase_done {
    type: yesno
    sql: ${TABLE}.phase_done ;;
    description: "Boolean field indicates whether the phase is completed"
  }

  dimension: is_prm {
    type: yesno
    sql: ${TABLE}.is_prm ;;
    description: "Boolean field indicates whether the employee completed the task is a prm"
  }

  dimension: task_completed_ontime {
    type: yesno
    sql: ${task_completed_at_date} <= ${task_due_at} ;;
    description: "Boolean field indicates whether the task was completed before or on due date"
  }

  dimension: task_completed_late {
    type: yesno
    sql: ${task_completed_at_date} > ${task_due_at} ;;
    description: "Boolean field indicates whether the task was completed after due date"
  }

  dimension_group: phase_started {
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
    sql: ${TABLE}.phase_started ;;
    description: "Phase started timestamp"
  }

  dimension: task_template_id {
    type: number
    sql: ${TABLE}.task_template_id ;;
    description: "Template id for task"
  }

  dimension: phase_order {
    type: number
    sql: ${TABLE}.phase_order ;;
    description: "Order of the phase"
  }

  dimension: phase_name {
    type: string
    sql: ${TABLE}.phase_name ;;
    description: "Name of the task's phase"
  }

  dimension: group_name {
    type: string
    sql: ${TABLE}.group_name ;;
    description: "Group name of the task"
  }

  dimension: task_order {
    type: number
    sql: ${TABLE}.task_order ;;
    description: "Order of the task in payroll workflow"
  }

  dimension: task_name {
    type: string
    sql: ${TABLE}.task_name ;;
    description: "Name of the task"
  }

  dimension: task_label {
    type: string
    sql: ${TABLE}.task_label ;;
    description: "Label of the task"
  }

  dimension: task_type {
    type: string
    sql: case
          when ${task_template_id} in (6, 7,  30, 9,  10, 11, 12, 15, 16, 17, 18, 20, 21, 22, 23, 24, 25, 31) then 'Manual'
          when ${task_template_id} in (13, 14, 26, 27, 28) then 'System'
          when ${task_template_id} in (5, 19, 29) then 'Client Action'
          else ${task_label}
          end;;
    description: "Type of the task"
  }

  dimension: task_state {
    type: string
    sql: ${TABLE}.task_state ;;
    description: "State of the task"
  }

  dimension: task_due_at {
    type: date
    sql: ${TABLE}.task_due_at ;;
    description: "Due date of the task"
  }

  dimension_group: task_started_at {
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
    sql: ${TABLE}.task_started_at ;;
    description: "Timestamp the task was started at"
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
    description: "Timestamp the task was completed at"
  }

  dimension: assigned_to {
    type: number
    sql: ${TABLE}.assigned_to ;;
    description: "User id of the Deel employee that task was assigned to"
  }

  dimension: completed_by {
    type: number
    sql: ${TABLE}.completed_by ;;
    description: "User id of the Deel employee that completed the task"
  }

  dimension: department {
    type: string
    sql: ${TABLE}.department ;;
    description: "Department of the Deel employee who completed the task"
  }

  dimension: completed_by_name {
    type: string
    sql: ${TABLE}.completed_by_name ;;
    description: "Name of the Deel employee who completed the task"
  }

  dimension: completed_by_email {
    type: string
    sql: ${TABLE}.completed_by_email ;;
    description: "Email of the user who completed the task, coule be internal email or client email"
  }

  dimension: is_deel_internal {
    type: yesno
    sql: ${TABLE}.completed_by_email ilike '%deel.com%';;
    description: "Boolean field indicates whether the user who completed the task is a deel employee"
  }

  dimension: completed_by_title {
    type: string
    sql: ${TABLE}.completed_by_title ;;
    description: "Job title of the Deel employee who completed the task"
  }

  dimension: task_name_formatted {
    type: string
    sql: concat(${TABLE}.task_template_id, ':', ${TABLE}.task_name) ;;
    description: "Order of the task and task name"
  }

  dimension: action_source {
    type: string
    sql: ${TABLE}.action_source ;;
    description: "Source of the task completion action. e.g, PCC"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_task {
    hidden: no
    type: count_distinct
    sql: ${unique_key} ;;
    description: "Count of total tasks"
    drill_fields: [detail*]
    }

  measure: count_completed_task {
    hidden: no
    type: count_distinct
    sql: ${unique_key} ;;
    description: "Count of completed tasks"
    filters: [task_state: "done, not_applicable"]
    drill_fields: [detail*]
  }

  measure: count_completed_in_pcc_task {
    hidden: no
    type: count_distinct
    sql: ${unique_key} ;;
    description: "Count of completed tasks in PCC"
    filters: [task_state: "done, not_applicable", action_source: "PCC"]
    drill_fields: [detail*]
  }


  measure: count_completed_ontime_task {
    hidden: no
    type: count_distinct
    sql: ${unique_key} ;;
    description: "Count of completed on-time tasks"
    filters: [task_state: "done, not_applicable", task_completed_ontime: "yes"]
    drill_fields: [detail*]
  }

  measure: count_completed_ontime_in_pcc_task {
    hidden: no
    type: count_distinct
    sql: ${unique_key} ;;
    description: "Count of completed on-time tasks in PCC"
    filters: [task_state: "done, not_applicable", task_completed_ontime: "yes", action_source: "PCC"]
    drill_fields: [detail*]
  }

  measure: count_completed_late_task {
    hidden: no
    type: count_distinct
    sql: ${unique_key} ;;
    description: "Count of completed late tasks"
    filters: [task_state: "done, not_applicable", task_completed_late: "yes"]
    drill_fields: [detail*]
  }

  measure: task_completion_rate {
    type: number
    value_format_name: percent_2
    sql: ${count_completed_task}/ NULLIF(${count_task},0) ;;
    description: "Task completion rate"
  }

  measure: pcc_adoption_rate{
    type: number
    value_format_name: percent_2
    sql: ${count_completed_in_pcc_task}/ NULLIF(${count_task},0) ;;
    description: "Task completion in PCC rate, also PCC adoption rate"
  }

  measure: prm_pcc_adoption_rate{
    type: number
    value_format_name: percent_2
    sql: ${count_completed_in_pcc_task}/ NULLIF(${count_completed_task},0) ;;
    description: "Task completion in PCC/ all tasks completed"
  }

  measure: task_started_at {
    type: date
    sql: max(${TABLE}.task_started_at) ;;
    description: "Last timestamp the task was started at"
  }

  measure: task_completed_at {
    type: date
    sql: max(${TABLE}.task_completed_at) ;;
    description: "Last timestamp the task was completed at"
  }

  measure: task_due_date {
    type: date
    sql: max(${TABLE}.task_due_at) ;;
    description: "Last timestamp the task was completed at"
  }


#}

}
