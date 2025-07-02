view: fact_pcc_tasks {
  label: "fact_pcc_tasks"
  sql_table_name:
    -- if dev -- dev_analytics.payroll.fact_pcc_tasks
    -- if prod -- analytics.payroll.fact_pcc_tasks
    ;;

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
    fields: [dim_legal_entity.legal_entity_name, cycle_start_date, cycle_end_date ,task_template_id, task_name, task_completed_at, task_due_date, action_source, completed_by_email, task_completed_ontime]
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

  dimension: legal_entity_id {
    type: string
    sql: ${TABLE}.legal_entity_id ;;
    description: "Legal entity id"
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}.legal_entity_name ;;
    description: "Legal entity name"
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

  dimension: is_prm {
    type: yesno
    sql: ${TABLE}.is_prm ;;
    description: "Boolean field indicates whether the employee completed the task is a prm"
  }

  dimension: task_completed_ontime {
    type: yesno
    sql: ${task_completed_at_date} <= ${task_due_date} ;;
    description: "Boolean field indicates whether the task was completed before or on due date"
  }

  dimension: task_completed_late {
    type: yesno
    sql: ${task_completed_at_date} > ${task_due_date} ;;
    description: "Boolean field indicates whether the task was completed after due date"
  }


  dimension: task_template_id {
    type: number
    sql: ${TABLE}.task_template_id ;;
    description: "Template id for task"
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

  dimension: task_type {
    type: string
    sql: case
          when ${task_template_id} in (6, 7,  30, 9,  10, 11, 12, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 31, 36, 37, 38) then 'Manual'
          when ${task_template_id} in (305, 306,  307, 316, 317,  318,  319,  320,  321,  322, 324, 325,  326,  327,  328,  329,  330,  331, 334, 335, 336) then 'Manual'
          when ${task_template_id} in (13, 14, 26, 27, 28, 35) then 'System'
          when ${task_template_id} in (5, 29) then 'Client Action'
          else null
          end;;
    description: "Type of the task"
  }

  dimension: task_state {
    type: string
    sql: ${TABLE}.task_state ;;
    description: "State of the task"
  }

  # dimension: task_due_at {
  #   type: date
  #   sql: ${TABLE}.task_due_at ;;
  #   description: "Due date of the task"
  # }

  dimension_group: task_due {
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
    description: "Task due date"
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

  dimension: days_till_task_completion {
    type: number
    sql: datediff(day,coalesce(${task_completed_at_raw},current_date()),${task_due_raw}) ;;
    description: "Days from task completed at to task due at"
  }

  dimension: task_overdue {
    type: yesno
    sql: ${days_till_task_completion} < 0 and ${task_state} not in ('done', 'not_applicable', 'disabled');;
    description: "Boolean field indicates whether task is overdue"
  }

  dimension: is_milestone_tasks {
    type: yesno
    sql: ${task_template_id} in (19, 27, 28, 334, 335, 336, 510, 513, 514)  ;;
    description: "Boolean field indicates whether task is a milestone task"
  }

  dimension: is_qa_list_tasks {
    type: yesno
    sql: ${task_template_id} in (54, 11, 56, 58, 60, 318, 351, 339, 350, 348, 347)  ;;
    description: "Boolean field indicates if task is a QA list task"
  }

  dimension: justification_reason {
    type: string
    sql: ${TABLE}.justification_reason ;;
    description: "Reason why there is a justicatification. E.g 'INACTIVE_ENTITY'."
  }

  dimension: justification_ticket_link {
    type: string
    sql: ${TABLE}.justification_ticket_link ;;
    description: "Zendesk ticket linked to the task if applicable"
  }

  dimension: justification_eta {
    type: number
    sql: ${TABLE}.justification_eta ;;
    description: "ETA of when the task is done if it is overdue"
  }

  dimension: overdue_justification {
    type: string
    sql: ${TABLE}.overdue_justification ;;
    description: "Task overdue justificiation description"
  }

  dimension: is_overdue_justfification_pending {
    type: yesno
    sql: case when ${task_template_id} in (27, 317, 323, 325, 334) and ${task_state} not in ('done','not_applicable','overruled') and ${task_completed_at_raw} is null and ${overdue_justification} is null and
    ${task_due_date} < current_date()
    then true else false end;;
    description: "Boolean indicates whether the task is overdue and pending for justification"
  }

  dimension: is_blocked_by_client {
    type: yesno
    sql: case when ${task_template_id} in (19, 29) and ${task_state} not in ('done','not_applicable','overruled') and ${task_completed_at_raw} is null and ${overdue_justification} is null and
          ${task_due_date} < current_date()
          then true else false end;;
    description: "Boolean indicates whether the task is blocked/waiting on client to proceed"
  }

  dimension: has_overdue_justfification_submitted {
    type: yesno
    sql: case when ${task_template_id} in (19, 27, 317, 323, 325, 334) and ${task_completed_at_raw} is null and ${overdue_justification} is not null
      then true else false end;;
    description: "Boolean indicates whether the task has overdue justification submitted"
  }

  dimension: assigned_profile_id {
    type: string
    sql: ${TABLE}.assigned_profile_id ;;
    description: "Task assigned to profile id"
  }

  dimension: assigned_to_name {
    type: string
    sql: ${TABLE}.assigned_to_name ;;
    description: "Task assigned to name"
  }

  dimension: assigned_to_email {
    type: string
    sql: ${TABLE}.assigned_to_email ;;
    description: "Task assigned to email"
  }

  dimension: is_task_assigned {
    type: yesno
    sql:${assigned_profile_id} is not null ;;
    description: "Boolean indicates whether the task is assigned to a PRM"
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

  measure: count_completed_late_tasks {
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

  measure: task_completion_ontime_rate {
    type: number
    value_format_name: percent_2
    sql: ${count_completed_ontime_task}/ NULLIF(${count_task},0) ;;
    description: "Task completion ontime rate"
  }

  measure: task_completion_late_rate {
    type: number
    value_format_name: percent_2
    sql: ${count_completed_late_tasks}/ NULLIF(${count_task},0) ;;
    description: "Task completion late rate"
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

  measure: task_due {
    type: date
    sql: max(${TABLE}.task_due_at) ;;
    description: "Last timestamp the task was completed at"
  }

  measure: count_total_overdue_tasks {
    hidden: no
    type: count_distinct
    sql: ${unique_key};;
    description: "Count of total overdue tasks, regardless of task type"
    drill_fields: [dim_legal_entity.legal_entity_id, dim_legal_entity.legal_entity_name, task_name, task_type, fact_payroll_cycles.experience_type, days_till_task_completion, task_state]
    filters: [days_till_task_completion: "<0", task_state: "-done, -not_applicable, -disabled"]
  }

  measure: count_overdue_publish_payroll_package {
    hidden: no
    type: count_distinct
    sql: ${unique_key};;
    description: "Count of overdue publish payroll packages"
    drill_fields: [dim_legal_entity.legal_entity_id, dim_legal_entity.legal_entity_name, task_name, task_type, fact_payroll_cycles.experience_type, days_till_task_completion, task_state]
    filters: [task_template_id: "19", days_till_task_completion: "<0", task_state: "-done, -not_applicable, -disabled"]
  }

  measure: count_publish_payroll_package {
    hidden: no
    type: count_distinct
    sql: ${unique_key} ;;
    description: "Count of total publish payroll packages"
    filters: [task_template_id: "19"]
    drill_fields: [detail*]
  }

  measure: overdue_publish_payroll_package_rate{
    type: number
    value_format_name: percent_2
    sql: ${count_overdue_publish_payroll_package}/ NULLIF(${count_publish_payroll_package},0) ;;
    description: "% of Publish payroll packages for client review (Task id 19) not completed on time (overdue)"
  }

  measure: count_overdue_upload_payslip {
    hidden: no
    type: count_distinct
    sql: ${unique_key};;
    description: "Count of overdue upload payslips"
    drill_fields: [dim_legal_entity.legal_entity_id, dim_legal_entity.legal_entity_name, task_name, task_type, fact_payroll_cycles.experience_type, days_till_task_completion, task_state]
    filters: [task_template_id: "12", days_till_task_completion: "<0", task_state: "-done, -not_applicable, -disabled"]
  }

  measure: count_upload_payslip {
    hidden: no
    type: count_distinct
    sql: ${unique_key} ;;
    description: "Count total upload payslips"
    filters: [task_template_id: "12"]
    drill_fields: [detail*]
  }

  measure: overdue_upload_payslip_rate{
    type: number
    value_format_name: percent_2
    sql: ${count_overdue_upload_payslip}/ NULLIF(${count_upload_payslip},0) ;;
    description: "% of upload payslips (Task id 12) not completed on time (overdue)"
  }

  measure: count_overdue_payout_package_approval {
    hidden: no
    type: count_distinct
    sql: ${unique_key};;
    description: "Count of overdue payout package approval"
    drill_fields: [dim_legal_entity.legal_entity_id, dim_legal_entity.legal_entity_name, task_name, task_type, fact_payroll_cycles.experience_type, days_till_task_completion, task_state]
    filters: [task_template_id: "31", days_till_task_completion: "<0", task_state: "-done, -not_applicable, -disabled"]
  }

  measure: count_payout_package_approval {
    hidden: no
    type: count_distinct
    sql: ${unique_key} ;;
    description: "Count total payout package approval"
    filters: [task_template_id: "31"]
    drill_fields: [detail*]
  }

  measure: overdue_payout_package_approval_rate{
    type: number
    value_format_name: percent_2
    sql: ${count_overdue_payout_package_approval}/ NULLIF(${count_payout_package_approval},0) ;;
    description: "% of payout package approval (Task id 31) not completed on time (overdue)"
  }

  measure: count_milestone_tasks {
    hidden: no
    type: count_distinct
    sql: ${unique_key} ;;
    description: "Count total milestone tasks"
    filters: [task_template_id: "5, 19, 27, 29"]
    drill_fields: [detail*]
  }

  measure: count_completed_milestone_tasks {
    hidden: no
    type: count_distinct
    sql: ${unique_key} ;;
    description: "Count completed milestone tasks"
    filters: [task_template_id: "5, 19, 27, 29", task_state: "done, not_applicable"]
    drill_fields: [detail*]
  }

  measure: milestone_tasks_completion_rate{
    type: number
    value_format_name: percent_2
    sql: ${count_completed_milestone_tasks}/ NULLIF(${count_milestone_tasks},0) ;;
    description: "% of milestone tasks completed"
  }

  measure: count_manual_tasks {
    hidden: no
    type: count_distinct
    sql: ${unique_key} ;;
    description: "Count total manual tasks"
    filters: [task_type: "Manual"]
    drill_fields: [detail*]
  }

  measure: count_completed_manual_tasks {
    hidden: no
    type: count_distinct
    sql: ${unique_key} ;;
    description: "Count completed manual tasks"
    filters: [ task_type: "Manual",  task_state: "done, not_applicable"]
    drill_fields: [detail*]
  }

  measure: count_completed_manual_tasks_in_pcc {
    hidden: no
    type: count_distinct
    sql: ${unique_key} ;;
    description: "Count completed manual tasks in PCC"
    filters: [ task_type: "Manual",  task_state: "done, not_applicable", action_source: "PCC"]
    drill_fields: [detail*]
  }

  measure: manual_tasks_completion_rate {
    type: number
    value_format_name: percent_2
    sql: ${count_completed_manual_tasks}/ NULLIF(${count_manual_tasks},0) ;;
    description: "% of manual tasks completed"
  }

  measure: pcc_adoption_rate_manual {
    type: number
    value_format_name: percent_2
    sql: ${count_completed_manual_tasks_in_pcc}/ NULLIF(${count_manual_tasks},0) ;;
    description: "% of manual tasks completed in PCC"
  }

  measure: count_tasks_no_due_date {
    hidden: no
    type: count_distinct
    sql: ${unique_key} ;;
    description: "Count total task without due date"
    filters: [task_due_date: "NULL"]
    drill_fields: [detail*]
  }

  measure: count_completed_tasks_no_due_date {
    hidden: no
    type: count_distinct
    sql: ${unique_key} ;;
    description: "Count completed task without due date"
    filters: [task_state: "done, not_applicable", task_due_date: "NULL"]
    drill_fields: [detail*]
  }

  measure: count_completed_tasks_no_timestamp {
    hidden: no
    type: count_distinct
    sql: ${unique_key} ;;
    description: "Count total task without completed timestamp"
    filters: [task_state: "done, not_applicable", task_completed_at_date: "NULL"]
    drill_fields: [detail*]
  }

  measure: count_tasks_with_error {
    hidden: no
    type: count_distinct
    sql: ${unique_key} ;;
    description: "Count tasks with error"
    filters: [task_state: "error"]
    drill_fields: [detail*]
  }

  measure: count_qa_list_task {
    hidden: no
    type: count_distinct
    sql: ${unique_key} ;;
    description: "Count QA list tasks"
    filters: [is_qa_list_tasks: "yes"]
    drill_fields: [dim_legal_entity.legal_entity_name, cycle_start_date, cycle_end_date ,task_template_id, task_name, task_completed_at, task_due_date, task_completed_ontime, completed_by_email]
  }

  measure: task_completed_no_due_date_rate {
    type: number
    value_format_name: percent_2
    sql: ${count_completed_tasks_no_due_date}/ NULLIF(${count_task},0) ;;
    description: "% of tasks completed without due date"
  }

  measure: task_completed_no_timestamp_rate {
    type: number
    value_format_name: percent_2
    sql: ${count_completed_tasks_no_timestamp}/ NULLIF(${count_task},0) ;;
    description: "% of tasks completed without completed timestamp"
    }

  measure: task_with_error_rate {
    type: number
    value_format_name: percent_2
    sql: ${count_tasks_with_error}/ NULLIF(${count_task},0) ;;
    description: "% of tasks with error"
  }

  measure: count_tasks_assigned_to_prm {
    type: count
    description: "Count tasks assigned to prm"
    filters: [is_task_assigned: "yes"]
    drill_fields: [dim_legal_entity.legal_entity_name, cycle_start_date, cycle_end_date ,task_template_id, task_name, task_completed_at, task_due_date, assigned_to_email, assigned_to_name]
  }

  measure: task_assignment_rate {
    type: number
    value_format_name: percent_2
    sql: ${count_tasks_assigned_to_prm}/ NULLIF(${count_task},0) ;;
    description: "% of tasks assigned to prm"
  }



#}

}
