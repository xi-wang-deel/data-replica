include: "../base/fact_ops_workload_tasks.view.lkml"
view: +fact_ops_workload_tasks {
##################
#---VIEW ADMIN---#
##################

## Owner: Analyst Name
## Created date: yyyy-mm-dd
## Updated date: yyyy-mm-dd
## Description: What is the purpose of this view?


##################
#---PARAMETERS---#
##################

#{ -- this enables to expand/collapse the code inside
#}

############
#---SETS---#
############

#{
set: task_details {
  fields: [
    task_id,
    tool,
    task_type,
    task_subtype,
    started_at_time,
    completed_at_time
  ]
}
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
dimension: time_to_complete_calendar_hours {
  group_label: "TTC"
  group_item_label: "Hours"
  type: number
  sql: ${time_to_complete_calendar_seconds}/3600 ;;
  description: "Time taken for the task to be completed in calendar hours.
  This is the raw time between the created_at and completed_at timestamp. Null if the task is not yet completed."
  value_format_name: decimal_0
}

dimension: time_to_complete_calendar_days {
  group_label: "TTC"
  group_item_label: "Days"
  type: number
  sql: ${time_to_complete_calendar_seconds}/86400 ;;
  description: "Time taken for the task to be completed in calendar days.
  This is the raw time between the created_at and completed_at timestamp. Null if the task is not yet completed."
  value_format_name: decimal_0
}

dimension: resolution_time_calendar_hours {
  group_label: "TRT"
  group_item_label: "Calendar Hours"
  type: number
  sql: ${resolution_time_calendar_seconds}/3600 ;;
  description: "Time taken for the task to be resolved in calendar hours.
  This is not necessarily the raw time between created and completed as the resolution time may pause or start later after the task is created.
  Null if the task is not yet completed.
  Including weekends."
  value_format_name: decimal_0
}

dimension: resolution_time_calendar_days {
  group_label: "TRT"
  group_item_label: "Calendar Days"
  type: number
  sql: ${resolution_time_calendar_seconds}/86400 ;;
  description: "Time taken for the task to be resolved in calendar days.
  This is not necessarily the raw time between created and completed as the resolution time may pause or start later after the task is created.
  Null if the task is not yet completed.
  Including weekends."
  value_format_name: decimal_0
}

dimension: resolution_time_business_hours {
  group_label: "TRT"
  group_item_label: "Business Hours"
  type: number
  sql: ${resolution_time_business_seconds}/3600 ;;
  description: "Time taken for the task to be resolved in business hours.
  This is not necessarily the raw time between created and completed as the resolution time may pause or start later after the task is created.
  Null if the task is not yet completed.
  Excluding weekends."
  value_format_name: decimal_0
}

dimension: resolution_time_business_days {
  group_label: "TRT"
  group_item_label: "Business Days"
  type: number
  sql: ${resolution_time_business_seconds}/86400 ;;
  description: "Time taken for the task to be resolved in business days.
  This is not necessarily the raw time between created and completed as the resolution time may pause or start later after the task is created.
  Null if the task is not yet completed.
  Excluding weekends."
  value_format_name: decimal_0
}

dimension: processing_time_calendar_hours {
  group_label: "TPT"
  group_item_label: "Calendar Hours"
  type: number
  sql: ${processing_time_calendar_seconds}/3600 ;;
  description: "Time taken for the task to be processed in calendar hours. This is the time spent working on the task.
  This is not necessarily the raw time between created and completed as the processing time may pause or start later after the task is created.
  Null if the task is not yet completed.
  Including weekends."
  value_format_name: decimal_0
}

dimension: processing_time_calendar_days {
  group_label: "TPT"
  group_item_label: "Calendar Days"
  type: number
  sql: ${processing_time_calendar_seconds}/86400 ;;
  description: "Time taken for the task to be processed in calendar days. This is the time spent working on the task.
  This is not necessarily the raw time between created and completed as the processing time may pause or start later after the task is created.
  Null if the task is not yet completed.
  Including weekends."
  value_format_name: decimal_0
}

dimension: processing_time_business_hours {
  group_label: "TPT"
  group_item_label: "Business Hours"
  type: number
  sql: ${processing_time_business_seconds}/3600 ;;
  description: "Time taken for the task to be processed in business hours. This is the time spent working on the task.
  This is not necessarily the raw time between created and completed as the processing time may pause or start later after the task is created.
  Null if the task is not yet completed.
  Excluding weekends."
  value_format_name: decimal_0
}

dimension: processing_time_business_days {
  group_label: "TPT"
  group_item_label: "Business Days"
  type: number
  sql: ${processing_time_business_seconds}/86400 ;;
  description: "Time taken for the task to be processed in business days. This is the time spent working on the task.
  This is not necessarily the raw time between created and completed as the processing time may pause or start later after the task is created.
  Null if the task is not yet completed.
  Excluding weekends."
  value_format_name: decimal_0
}

dimension: resolution_time_sla_target_hours {
  group_label: "TRT"
  group_item_label: "SLA Target Hours"
  type: number
  sql: ${resolution_time_sla_target_seconds}/3600 ;;
  description: "Number of target hours for the resolution time SLA."
  value_format_name: decimal_0
}

dimension: processing_time_sla_target_hours {
  group_label: "TPT"
  group_item_label: "SLA Target Hours"
  type: number
  sql: ${processing_time_sla_target_seconds}/3600 ;;
  description: "Number of target hours for the processing time SLA."
  value_format_name: decimal_0
}
#}

#################
#--- MEASURES ---#
#################

#{
measure: count_tasks {
  group_label: "Count"
  group_item_label: "All Tasks"
  sql: ${unique_key} ;;
  type: count_distinct
  description: "Count number of distinct tasks across all tools"
  drill_fields: [task_details*]
}

measure: count_admin_tasks {
  group_label: "Count"
  group_item_label: "Admin Tasks"
  sql: ${unique_key} ;;
  filters: [tool: "admin"]
  type: count_distinct
  description: "Count number of distinct tasks on admin"
  drill_fields: [task_details*]
}

measure: count_zendesk_tasks {
  group_label: "Count"
  group_item_label: "Zendesk Tasks"
  sql: ${unique_key} ;;
  filters: [tool: "zendesk"]
  type: count_distinct
  description: "Count number of distinct tasks across on Zendesk"
  drill_fields: [task_details*]
}

measure: count_jira_tasks {
  group_label: "Count"
  group_item_label: "Jira Tasks"
  sql: ${unique_key} ;;
  filters: [tool: "jira"]
  type: count_distinct
  description: "Count number of distinct tasks across Jira"
  drill_fields: [task_details*]
}

measure: count_workbench_tasks {
  group_label: "Count"
  group_item_label: "Workbench Tasks"
  sql: ${unique_key} ;;
  filters: [tool: "workbench"]
  type: count_distinct
  description: "Count number of distinct tasks across Workbench"
  drill_fields: [task_details*]
}

measure: count_trt_sla_breached_tasks {
  group_label: "SLAs"
  group_item_label: "TRT breaches"
  sql: ${unique_key} ;;
  filters: [is_resolution_time_sla_breached: "yes"]
  type: count_distinct
  description: "Count number of distinct tasks that breached the TRT SLA"
  drill_fields: [task_details*]
}

measure: count_tpt_sla_breached_tasks {
  group_label: "SLAs"
  group_item_label: "TPT breaches"
  sql: ${unique_key} ;;
  filters: [is_processing_time_sla_breached: "yes"]
  type: count_distinct
  description: "Count number of distinct tasks that breached the TPT SLA"
  drill_fields: [task_details*]
}

measure: count_trt_sla_tasks {
  group_label: "SLAs"
  group_item_label: "TRT instances"
  sql: ${unique_key} ;;
  filters: [resolution_time_sla_target_hours: "not null"]
  type: count_distinct
  description: "Count number of distinct tasks that where the TRT SLA was applied"
  drill_fields: [task_details*]
}

measure: count_tpt_sla_tasks {
  group_label: "SLAs"
  group_item_label: "TPT instances"
  sql: ${unique_key} ;;
  filters: [processing_time_sla_target_hours: "not null"]
  type: count_distinct
  description: "Count number of distinct tasks that where the TPT SLA was applied"
  drill_fields: [task_details*]
}

measure: pct_trt_sla_breached_tasks {
  label: "% TRT SLA breached tasks"
  group_label: "SLAs"
  group_item_label: "% TRT breached tasks"
  sql: ${count_trt_sla_breached_tasks}/nullif(${count_trt_sla_tasks}, 0) ;;
  type: number
  description: "Percentage of TRT SLA tasks that breached"
  drill_fields: [task_details*]
  value_format_name: percent_2
}

measure: pct_tpt_sla_breached_tasks {
  label: "% TPT SLA breached tasks"
  group_label: "SLAs"
  group_item_label: "% TPT breached tasks"
  sql: ${count_tpt_sla_breached_tasks}/nullif(${count_tpt_sla_tasks}, 0) ;;
  type: number
  description: "Percentage of TPT SLA tasks that breached"
  drill_fields: [task_details*]
  value_format_name: percent_2
}

measure: pct_tasks_with_trt_sla {
  label: "% Tasks with TRT SLA"
  group_label: "SLAs"
  sql: ${count_trt_sla_tasks}/nullif(${count_tasks}, 0) ;;
  type: number
  description: "Percentage of tasks with a TRT SLA applied"
  drill_fields: [task_details*]
  value_format_name: percent_2
}

measure: pct_tasks_with_tpt_sla {
  label: "% Tasks with TPT SLA"
  group_label: "SLAs"
  sql: ${count_tpt_sla_tasks}/nullif(${count_tasks}, 0) ;;
  type: number
  description: "Percentage of tasks with a TPT SLA applied"
  drill_fields: [task_details*]
  value_format_name: percent_2
}
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}