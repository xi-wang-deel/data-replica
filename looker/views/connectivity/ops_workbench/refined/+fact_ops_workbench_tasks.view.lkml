include: "../base/fact_ops_workbench_tasks.view.lkml"

view: +fact_ops_workbench_tasks {

##################
#---VIEW ADMIN---#
##################

## Owner: Bohdan Karasov
## Created date: 2023-09-20
## Updated date: 2024-03-14
## Description: This view stores information about WorkBench tasks that the Ops team needs to measure workflow performance that has been migrated to Admin.


##################
#---PARAMETERS---#
##################

#{

  parameter: frt_threshold_minutes {
    type: number
    default_value: "60"
    description: "Threshold in minutes for first response time"
  }

#}

############
#---SETS---#
############

#{

  set: drill_details_2 {
    fields: [
      task_id,
      admin_link,
      name,
      task_type_name,
      assignee_email,
      country,
      avg_resolution_time,
      avg_first_response_time,
      avg_handling_time_from_in_progress,
      avg_resolution_time_excluding_escalated_and_on_hold,
      first_response_time_minutes,
      resolution_time_excluding_on_hold_days
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: time_to_last_reopened_minutes {
    group_label: "Time to Last Reopened"
    type: number
    sql: ${TABLE}."TIME_TO_LAST_REOPENED_SECONDS" / 60.0 ;;
    description: "Minutes between when the task was last reopened and when the task was last closed or completed before that"
  }

  dimension: time_to_last_reopened_hours {
    group_label: "Time to Last Reopened"
    type: number
    sql: ${TABLE}."TIME_TO_LAST_REOPENED_SECONDS" / 60.0 / 60.0 ;;
    description: "Hours between when the task was last reopened and when the task was last closed or completed before that"
  }

  dimension: time_to_last_reopened_days {
    group_label: "Time to Last Reopened"
    type: number
    sql: ${TABLE}."TIME_TO_LAST_REOPENED_SECONDS" / 60.0 / 60.0 / 24.0 ;;
    description: "Days between when the task was last reopened and when the task was last closed or completed before that"
  }

  dimension: days_since_task_update {
    type: number
    sql: DATEDIFF('DAY', CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ), CURRENT_TIMESTAMP()) ;;
    label: "Days since the task was updated for the last time"
  }

  dimension: days_since_task_creation {
    type: number
    sql: DATEDIFF('DAY', CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ), CURRENT_TIMESTAMP()) ;;
    label: "Days since the task was created"
  }

  dimension: first_response_time_minutes {
    type: number
    sql: datediff(minutes, ${created_raw}, ${first_status_change_raw});;
    description: "Time from the creation to first status change in minutes"
  }

  dimension: resolution_time_excluding_on_hold_days {
    type: number
    sql: datediff(days, ${created_raw}, ${completed_raw}) - coalesce(${time_on_hold_minutes}/1440, 0);;
    description: "Time from the creation to resolution excluding time task was in ON_HOLD status in days"
    value_format_name: decimal_0
  }

#}

#################
#--- MEASURES ---#
#################

#{

  measure: count_tasks_updated_more_7_days {
    type: count_distinct
    sql: CASE
         WHEN ${days_since_task_update} > 7
          AND ${TABLE}."STATUS" IN ('TO_DO', 'IN_PROGRESS')
         THEN ${task_id}
       END ;;
    drill_fields: [drill_details_2*]
    description: "The number of active tasks that were updated more than 7 days ago"
    value_format_name: decimal_0
  }

  measure: pct_tasks_updated_more_7_days {
    type: number
    sql:
    COUNT(DISTINCT CASE
      WHEN ${days_since_task_update} > 7
       AND ${TABLE}."STATUS" IN ('TO_DO', 'IN_PROGRESS')
      THEN ${task_id}
    END)
    /
    COUNT(DISTINCT CASE
      WHEN ${TABLE}."STATUS" IN ('TO_DO', 'IN_PROGRESS')
      THEN ${task_id}
    END) ;;
    drill_fields: [drill_details_2*]
    description: "The share of active tasks that were updated more than 7 days ago"
    value_format_name: percent_1
  }

  measure: avg_days_since_task_creation {
    type: average
    sql: ${days_since_task_creation};;
    filters: [status: "TO_DO,IN_PROGRESS"]
    drill_fields: [drill_details_2*]
    description: "Average days since task creation for active tasks"
    value_format_name: decimal_0
  }

  measure: count_breached_sla_tasks {
    type: count_distinct
    sql: ${task_id};;
    filters: [is_breached_sla: "yes"]
    drill_fields: [drill_details_2*]
    description: "The number of tasks that breached SLA"
    value_format_name: decimal_0
  }

  measure: count_close_to_breach_sla_tasks {
    type: count_distinct
    sql: ${task_id};;
    filters: [is_close_to_breach_sla: "yes"]
    drill_fields: [drill_details_2*]
    description: "The number of tasks close to breach SLA"
    value_format_name: decimal_0
  }

  measure: count_healthy_tasks {
    type: count_distinct
    sql: ${task_id};;
    filters: [is_healthy_task: "yes"]
    drill_fields: [drill_details_2*]
    description: "The number of tasks that are not breaching or not close to breaching SLA"
    value_format_name: decimal_0
  }

  measure: count_reopened_tasks {
    type: count_distinct
    sql: ${task_id};;
    filters: [is_reopened: "yes"]
    drill_fields: [drill_details_2*]
    description: "The number of tasks that were reopened"
    value_format_name: decimal_0
  }

  measure: count_source_types {
    type: count_distinct
    sql: ${source_type};;
    drill_fields: [drill_details_2*]
    description: "The number of distinct source types"
    value_format_name: decimal_0
  }

  measure: avg_handling_time {
    type: average
    sql: datediff(minutes, ${assigned_raw}, ${completed_raw});;
    drill_fields: [drill_details_2*]
    description: "Time case was first assigned till DONE status in minutes"
    value_format_name: decimal_0
  }

  measure: avg_handling_time_excluding_on_hold {
    type: average
    sql: datediff(minutes, ${assigned_raw}, ${completed_raw}) - coalesce(${time_on_hold_minutes}, 0);;
    drill_fields: [drill_details_2*]
    description: "Time case was first assigned till COMPLETED status excluding time task was in ON_HOLD status in minutes"
    value_format_name: decimal_0
  }

  measure: avg_handling_time_excluding_escalated_and_on_hold {
    type: average
    sql: datediff(minutes, ${assigned_raw}, ${completed_raw}) - coalesce(${time_in_escalated_minutes},0) - coalesce(${time_on_hold_minutes},0);;
    drill_fields: [drill_details_2*]
    description: "Time case was first assigned till COMPLETED excluding escalated and on hold time in minutes"
    value_format_name: decimal_0
  }

  measure: avg_handling_time_from_in_progress {
    type: average
    sql: datediff(minutes, ${moved_in_progress_raw}, ${completed_raw});;
    drill_fields: [drill_details_2*]
    description: "Time case was first moved to IN PROGRESS till DONE status in minutes"
    value_format_name: decimal_0
  }

  measure: avg_handling_time_from_in_progress_excluding_escalated_and_on_hold {
    type: average
    sql: GREATEST(
    DATEDIFF('minute', ${moved_in_progress_raw}, ${completed_raw})
    - COALESCE(${time_on_hold_after_in_progress_minutes}, 0)
    - COALESCE(${time_in_escalated_after_in_progress_minutes}, 0)
    , 0) ;;
    drill_fields: [drill_details_2*]
    description: "Time case was first moved to IN PROGRESS till DONE status, excluding escalated and on hold time if those happened after it was moved to IN PROGRESS"
    value_format_name: decimal_0
  }

  measure: sum_handling_time_hours {
    type: sum
    sql: datediff(hours, ${assigned_raw}, ${completed_raw});;
    drill_fields: [drill_details_2*]
    description: "Sum of time case was first assigned till DONE status in hours"
    value_format_name: decimal_1
  }

  measure: sum_handling_time_excluding_on_hold_hours {
    type: sum
    sql: (datediff(minutes, ${assigned_raw}, ${completed_raw}) - coalesce(${time_on_hold_minutes}, 0))/60;;
    drill_fields: [drill_details_2*]
    description: "Sum of time case was first assigned till COMPLETED status excluding time task was in ON_HOLD status in hours"
    value_format_name: decimal_0
  }

  measure: sum_handling_time_from_in_progress_hours {
    type: sum
    sql: datediff(hours, ${moved_in_progress_raw}, ${completed_raw});;
    drill_fields: [drill_details_2*]
    description: "Sum of time case was first moved to IN PROGRESS till DONE status in hours"
    value_format_name: decimal_1
  }

  measure: avg_resolution_time {
    type: average
    sql: datediff(minutes, ${created_raw}, ${completed_raw});;
    drill_fields: [drill_details_2*]
    description: "Time from the creation to resolution in minutes"
    value_format_name: decimal_0
  }

  measure: avg_resolution_time_hs {
    label: "Avg Resolution Time Hs"
    type: average
    sql: datediff(hours, ${created_raw}, ${completed_raw});;
    drill_fields: [drill_details_2*]
    description: "Time from the creation to resolution in Hs"
    value_format_name: decimal_0
  }

  measure: avg_resolution_time_excluding_escalated {
    type: average
    sql: datediff(minutes, ${created_raw}, ${completed_raw}) - coalesce(${time_in_escalated_minutes}, 0);;
    drill_fields: [drill_details_2*]
    description: "Time from the creation to resolution excluding time task was in ESCALATED status in minutes"
    value_format_name: decimal_0
  }

  measure: avg_resolution_time_excluding_escalated_and_on_hold {
    type: average
    sql: datediff(minutes, ${created_raw}, ${completed_raw}) - coalesce(${time_in_escalated_minutes}, 0) - coalesce(${time_on_hold_minutes}, 0);;
    drill_fields: [drill_details_2*]
    description: "Time from the creation to resolution excluding time task was in ESCALATED and ON_HOLD status in minutes"
    value_format_name: decimal_0
  }

  measure: avg_escalated_time {
    type: average
    sql: ${time_in_escalated_minutes};;
    drill_fields: [drill_details_2*]
    description: "Time task was in ESCALATED status in minutes"
    value_format_name: decimal_0
  }

  measure: avg_on_hold_time {
    type: average
    sql: ${time_on_hold_minutes};;
    drill_fields: [drill_details_2*]
    description: "Time task was in ON_HOLD status in minutes"
    value_format_name: decimal_0
  }

  measure: avg_first_assign_time {
    type: average
    sql: datediff(minutes, ${created_raw}, ${assigned_raw});;
    drill_fields: [drill_details_2*]
    description: "Time from the creation to first assign in minutes"
    value_format_name: decimal_0
  }

  measure: avg_first_response_time {
    type: average
    sql: datediff(minutes, ${created_raw}, ${first_status_change_raw});;
    drill_fields: [drill_details_2*]
    description: "Time from the creation to first status change in minutes"
    value_format_name: decimal_0
  }

  measure: avg_time_to_moved_in_progress {
    type: average
    sql: datediff(minutes, ${created_raw}, ${moved_in_progress_raw});;
    drill_fields: [drill_details_2*]
    description: "Time from the creation to moved in progress in minutes"
    value_format_name: decimal_0
  }

  measure: pct_breached_sla {
    type: number
    sql: ${count_breached_sla_tasks}/${count_tasks};;
    drill_fields: [drill_details_2*]
    description: "The share of tasks that breached SLA"
    value_format_name: percent_1
  }

  measure: pct_close_to_breach_sla {
    type: number
    sql: ${count_close_to_breach_sla_tasks} / ${count_tasks};;
    drill_fields: [drill_details_2*]
    description: "The share of tasks close to breach SLA "
    value_format_name: percent_1
  }

  measure: pct_healthy_tasks {
    type: number
    sql: ${count_healthy_tasks} / ${count_tasks};;
    drill_fields: [drill_details_2*]
    description: "The share of tasks not breaching or not close to breaching SLA"
    value_format_name: percent_1
  }

  measure: avg_time_to_complete_after_breached_sla_hours {
    type: average
    sql: datediff(hour, ${due_raw}, ${completed_raw});;
    drill_fields: [drill_details_2*]
    description: "Hours between when the task breached SLA and completed afterwards"
    filters: [is_breached_sla: "yes"]
    value_format_name: decimal_0
  }

  measure: count_completed_tasks {
    type: count_distinct
    sql: ${task_id};;
    filters: [status: "COMPLETED"]
    drill_fields: [drill_details_2*]
    description: "The number of completed status tasks"
    value_format_name: decimal_0
  }

  measure: count_closed_tasks {
    type: count_distinct
    sql: ${task_id};;
    filters: [status: "CLOSED"]
    drill_fields: [drill_details_2*]
    description: "The number of CLOSED status tasks"
    value_format_name: decimal_0
  }

  measure: count_on_hold_tasks {
    type: count_distinct
    sql: ${task_id};;
    filters: [status: "ON_HOLD"]
    drill_fields: [drill_details_2*]
    description: "The number of ON_HOLD status tasks"
    value_format_name: decimal_0
  }

  measure: count_escalated_tasks {
    type: count_distinct
    sql: ${task_id};;
    filters: [status: "ESCALATED"]
    drill_fields: [drill_details_2*]
    description: "The number of ESCALATED status tasks"
    value_format_name: decimal_0
  }

  measure: count_in_progress_tasks {
    type: count_distinct
    sql: ${task_id};;
    filters: [status: "IN_PROGRESS"]
    drill_fields: [drill_details_2*]
    description: "The number of IN_PROGRESS status tasks"
    value_format_name: decimal_0
  }

  measure: count_to_do_tasks {
    type: count_distinct
    sql: ${task_id};;
    filters: [status: "TO_DO"]
    drill_fields: [drill_details_2*]
    description: "The number of TO_DO status tasks"
    value_format_name: decimal_0
  }

  measure: count_active_tasks {
    type: count_distinct
    sql: ${task_id} ;;
    filters: [status: "TO_DO,IN_PROGRESS"]
    drill_fields: [drill_details_2*]
    description: "The number of active tasks"
    value_format_name: decimal_0
  }

  measure: count_active_breached_sla_tasks {
    type: count_distinct
    sql: ${task_id} ;;
    filters: [status: "TO_DO,IN_PROGRESS", is_breached_sla: "yes"]
    drill_fields: [drill_details_2*]
    description: "The number of active tasks that breached SLA"
    value_format_name: decimal_0
  }

  measure: pct_user_created_task{
    type: number
    sql: div0(
  COUNT(DISTINCT CASE WHEN ${creation_actor_type} = 'USER' THEN ${task_id} ELSE NULL END),
  COUNT(DISTINCT ${task_id}));;
    description: "Percentage of tasks created by users"
    value_format: "0.0%"
  }

  measure: pct_user_concluded_task {
    type: number
    sql: div0(
  COUNT(DISTINCT CASE WHEN ${conclusion_actor_type} = 'USER' THEN ${task_id} ELSE NULL END),
  COUNT(DISTINCT ${task_id})) ;;
    description: "Percentage of tasks concluded by users"
    value_format: "0.0%"
  }

  #########################################
  #-- FRT THREASHOLDS COUNT --------------#
  #########################################

  # Parameterized (ad-hoc) threshold count
  measure: count_tasks_over_selected_threshold {
    group_label: "FRT Threasholds Count"
    type: count_distinct
    sql:
      CASE
        WHEN ${first_response_time_minutes} > ${frt_threshold_minutes}
        THEN ${task_id}
      END ;;
    drill_fields: [drill_details_2*]
    description: "Distinct tasks where FRT > selected threshold (minutes)"
    value_format_name: decimal_0
  }

  # Fixed thresholds
  measure: count_tasks_over_15min_frt {
    group_label: "FRT Threasholds Count"
    type: count_distinct
    sql: CASE WHEN ${first_response_time_minutes} > 15 THEN ${task_id} END ;;
    drill_fields: [drill_details_2*]
    description: "Distinct tasks where FRT > 15 minutes"
    value_format_name: decimal_0
  }

  measure: count_tasks_over_30min_frt {
    group_label: "FRT Threasholds Count"
    type: count_distinct
    sql: CASE WHEN ${first_response_time_minutes} > 30 THEN ${task_id} END ;;
    drill_fields: [drill_details_2*]
    description: "Distinct tasks where FRT > 30 minutes"
    value_format_name: decimal_0
  }

  measure: count_tasks_over_45min_frt {
    group_label: "FRT Threasholds Count"
    type: count_distinct
    sql: CASE WHEN ${first_response_time_minutes} > 45 THEN ${task_id} END ;;
    drill_fields: [drill_details_2*]
    description: "Distinct tasks where FRT > 45 minutes"
    value_format_name: decimal_0
  }

  measure: count_tasks_over_60min_frt {
    group_label: "FRT Threasholds Count"
    type: count_distinct
    sql: CASE WHEN ${first_response_time_minutes} > 60 THEN ${task_id} END ;;
    drill_fields: [drill_details_2*]
    description: "Distinct tasks where FRT > 60 minutes"
    value_format_name: decimal_0
  }

  measure: count_tasks_over_120min_frt {
    group_label: "FRT Threasholds Count"
    type: count_distinct
    sql: CASE WHEN ${first_response_time_minutes} > 120 THEN ${task_id} END ;;
    drill_fields: [drill_details_2*]
    description: "Distinct tasks where FRT > 120 minutes"
    value_format_name: decimal_0
  }

#}

#########################################
#---FinCrime Custom Measures         ---#
#########################################
#{

  dimension: transaction_type_classification {
    label: "Transaction Monitoring Type"
    group_label: "FinCrime"
    type: string
    sql: CASE
          WHEN ${source_type} = 'TRANSACTION_MONITORING' AND ${name} LIKE '%Withdrawals%' THEN 'Withdrawals'
          WHEN ${source_type} = 'TRANSACTION_MONITORING' AND ${name} LIKE '%Payments%' THEN 'Payments'
          ELSE NULL
        END ;;
    description: "Classifies the task name as Withdrawals or Payments based on content"
  }

  measure: count_withdrawals {
    label: "Withdrawals #"
    group_label: "FinCrime"
    type: number
    sql: COUNT(DISTINCT CASE WHEN ${name} LIKE '%Withdrawals%' AND ${source_type} = 'TRANSACTION_MONITORING' THEN ${task_id} ELSE NULL END) ;;
    drill_fields: [drill_details_2*]
    description: "The number of Withdrawals"
    value_format_name: decimal_0
  }

  measure: count_payments {
    label: "Payments #"
    group_label: "FinCrime"
    type: number
    sql: COUNT(DISTINCT CASE WHEN ${name} LIKE '%Payments%' AND ${source_type} = 'TRANSACTION_MONITORING' THEN ${task_id} ELSE NULL END) ;;
    drill_fields: [drill_details_2*]
    description: "The number of Payments"
    value_format_name: decimal_0
  }

  measure: count_external_rfis_alviere_peo_vendor {
    label: "External RFIs(Alviere) #"
    group_label: "FinCrime"
    type: number
    sql: COUNT(DISTINCT CASE WHEN ${task_type_name} = 'US PAYROLL RFI' THEN ${task_id} ELSE NULL END) ;;
    drill_fields: [drill_details_2*]
    description: "The number of External RFIs with PEO Vendor Alviere"
    value_format_name: decimal_0
  }

#}

#########################################
#-- MYSALES METRICS---#
#########################################
#{

  measure: avg_credits_per_ticket {
    label: "Average Credits per Ticket"
    group_label: "MySales"
    type: number
    sql: SUM(${number_of_sales_credits})/COUNT(DISTINCT CASE WHEN ${number_of_sales_credits} > 0 THEN ${task_id} ELSE NULL END) ;;
    drill_fields: [drill_details_2*]
    description: "Average number of credits per ticket. Only considers tickets that contain credits"
    value_format_name: decimal_1
  }

#}

#########################################
#-- NATIVE PAYROLL ENGINE METRICS---#
#########################################
#{

  measure: count_tasks_higher_30min_frt {
    group_label: "Native Payroll"
    type: count_distinct
    sql: CASE
         WHEN ${first_response_time_minutes} > 30
         THEN ${task_id}
       END ;;
    drill_fields: [drill_details_2*]
    description: "Count tasks with first response time higher than 30 mins"
    value_format_name: decimal_0
  }

  measure: pct_tasks_higher_30min_frt {
    group_label: "Native Payroll"
    type: number
    sql: ${count_tasks_higher_30min_frt} / ${count_tasks};;
    drill_fields: [drill_details_2*]
    description: "The share of tasks with first response time higher than 30 mins"
    value_format_name: percent_1
  }

  measure: count_tasks_higher_1d_resolution {
    group_label: "Native Payroll"
    type: count_distinct
    sql: CASE
         WHEN ${resolution_time_excluding_on_hold_days} > 1
         THEN ${task_id}
       END ;;
    drill_fields: [drill_details_2*]
    description: "Count tasks with resolution_time_excluding_on_hold_days higher than 1 day"
    value_format_name: decimal_0
  }

  measure: count_tasks_higher_10d_resolution {
    group_label: "Native Payroll"
    type: count_distinct
    sql: CASE
         WHEN ${resolution_time_excluding_on_hold_days} > 10
         THEN ${task_id}
       END ;;
    drill_fields: [drill_details_2*]
    description: "Count tasks with resolution_time_excluding_on_hold_days higher than 10 days"
    value_format_name: decimal_0
  }

  measure: pct_tasks_higher_1d_resolution {
    group_label: "Native Payroll"
    type: number
    sql: ${count_tasks_higher_1d_resolution} / ${count_tasks};;
    drill_fields: [drill_details_2*]
    description: "The share of tasks with resolution_time_excluding_on_hold_days higher than 1 days"
    value_format_name: percent_1
  }

  measure: pct_tasks_higher_10d_resolution {
    group_label: "Native Payroll"
    type: number
    sql: ${count_tasks_higher_10d_resolution} / ${count_tasks};;
    drill_fields: [drill_details_2*]
    description: "The share of tasks with resolution_time_excluding_on_hold_days higher than 10 days"
    value_format_name: percent_1
  }

  measure: avg_resolution_time_excluding_on_hold_days {
    group_label: "Native Payroll"
    type: average
    sql: ${resolution_time_excluding_on_hold_days};;
    drill_fields: [drill_details_2*]
    description: "Time from the creation to resolution excluding time task was ON_HOLD status in minutes"
    value_format_name: decimal_0
  }
#}
#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
