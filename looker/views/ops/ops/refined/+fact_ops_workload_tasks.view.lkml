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
  parameter: trt_sla_hours_threshold {
    label: "TRT Custom SLA Threshold (in Hours)"
    group_label: "TRT Custom SLA"
    group_item_label: "Threshold in Hours"
    type: number
    default_value: "24"
  }

  parameter: is_trt_sla_business_hours {
    label: "TRT Custom SLA in Business Hours?"
    group_label: "TRT Custom SLA"
    group_item_label: "In Business Hours?"
    type: yesno
    default_value: "no"
  }

  parameter: tpt_sla_hours_threshold {
    label: "TPT Custom SLA Threshold (in Hours)"
    group_label: "TPT Custom SLA"
    group_item_label: "Threshold in Hours"
    type: number
    default_value: "24"
  }

  parameter: is_tpt_sla_business_hours {
    label: "TPT Custom SLA in Business Hours?"
    group_label: "TPT Custom SLA"
    group_item_label: "In Business Hours?"
    type: yesno
    default_value: "no"
  }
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
    completed_at_time,
    was_fully_ai_handled,
    was_ai_involved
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

dimension: is_trt_breached_custom_sla {
  label: "Is TRT Breached Custom SLA?"
  group_label: "TRT"
  group_item_label: "Is Custom SLA Breached?"
  type: yesno
  sql: case
          when {% parameter is_trt_sla_business_hours %} = true
              then ${resolution_time_business_seconds} > ({% parameter trt_sla_hours_threshold %}*3600)

          else ${resolution_time_calendar_seconds} > ({% parameter trt_sla_hours_threshold %}*3600)
        end ;;
}

  dimension: is_tpt_breached_custom_sla {
    label: "Is TPT Breached Custom SLA?"
    group_label: "TPT"
    group_item_label: "Is Custom SLA Breached?"
    type: yesno
    sql: case
          when {% parameter is_tpt_sla_business_hours %} = true
              then ${processing_time_business_seconds} > ({% parameter tpt_sla_hours_threshold %}*3600)

          else ${processing_time_calendar_seconds} > ({% parameter tpt_sla_hours_threshold %}*3600)
        end ;;
  }

  dimension: has_processing_time_sla_target {
    label: "Has Processing Time SLA?"
    group_label: "TPT"
    type: yesno
    sql: ${processing_time_sla_target_seconds} is not null or ${sla_target_at_raw} is not null ;;
  }

  dimension: has_resolution_time_sla_target {
    label: "Has Resolution Time SLA?"
    group_label: "TRT"
    type: yesno
    sql: ${resolution_time_sla_target_seconds} is not null;;
  }

  dimension: has_on_time_completion_sla_target {
    label: "Has On Time Completion SLA?"
    group_label: "OTC"
    type: yesno
    sql: ${sla_target_at_raw} is not null;;
    description: "Boolean to indicate if the task has a target date for completion"
  }

  dimension: on_time_completion_late_seconds {
    label: "On Time Completion Late Seconds"
    group_item_label: "Late Completion Seconds"
    group_label: "OTC"
    type: number
    sql: case
            when ${is_on_time_completion_sla_breached}
              then datediff(second, ${sla_target_at_raw}, coalesce(${completed_at_raw}, current_timestamp))
            else null
            end;;
    description: "Number of seconds after the target time that the task was completed. Null if there was no delay"
  }

  dimension: on_time_completion_late_minutes {
    label: "On Time Completion Late Minutes"
    group_item_label: "Late Completion Minutes"
    group_label: "OTC"
    type: number
    sql: ${on_time_completion_late_seconds}/60 ;;
    description: "Number of minutes after the target time that the task was completed. Null if there was no delay"
    value_format_name: decimal_1
  }

  dimension: on_time_completion_late_hours {
    label: "On Time Completion Late Hours"
    group_item_label: "Late Completion Hours"
    group_label: "OTC"
    type: number
    sql: ${on_time_completion_late_seconds}/3600 ;;
    description: "Number of hours after the target time that the task was completed. Null if there was no delay"
    value_format_name: decimal_1
  }

  dimension: is_on_time_completion_sla_adhered {
    label: "Is the Task Completed On Time?"
    group_label: "OTC"
    group_item_label: "Is Task Completed On Time?"
    type: yesno
    sql: iff(${has_on_time_completion_sla_target}, not ${is_on_time_completion_sla_breached}, null) ;;
    description: "Boolean to indicate if the task completion time is on or before the 'SLA Target time'. ie. was the task completed late"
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

measure: count_unique_processes {
  group_label: "Process"
  group_item_label: "Count Processes"
  sql: ${task_type} ;;
  type: count_distinct
  description: "Count number of distinct task types across all tools"
  drill_fields: [task_details*]
}

measure: count_unique_ai_processes {
  group_label: "Process"
  group_item_label: "Count Processes using AI"
  sql: ${task_type} ;;
  filters: [was_ai_involved: "yes"]
  type: count_distinct
  description: "Count number of distinct task types across all tools that use AI"
  drill_fields: [task_details*]
}

measure: pct_task_types_using_ai {
  group_label: "AI"
  group_item_label: "% Processes using AI"
  sql: ${count_unique_ai_processes} / ${count_unique_processes};;
  type: number
  value_format_name: percent_1
  description: "Percentage of tasks types that are using AI"
  drill_fields: [task_details*]
}

measure: count_ai_tasks {
  group_label: "Count"
  group_item_label: "AI Tasks"
  sql: ${unique_key} ;;
  filters: [was_fully_ai_handled: "yes"]
  type: count_distinct
  description: "Count number of distinct tasks that were fully handled by AI across all tools"
  drill_fields: [task_details*]
}

measure: count_ai_involved_tasks {
  group_label: "Count"
  group_item_label: "AI Involved Tasks"
  sql: ${unique_key} ;;
  filters: [was_ai_involved: "yes"]
  type: count_distinct
  description: "Count number of distinct tasks where an AI is involved"
  drill_fields: [task_details*]
}

measure: count_human_tasks {
  group_label: "Count"
  group_item_label: "Human Tasks"
  sql: ${unique_key} ;;
  filters: [was_fully_ai_handled: "no"]
  type: count_distinct
  description: "Count number of distinct tasks that were NOT fully handled by AI across all tools"
  drill_fields: [task_details*]
}

measure: pct_fully_ai_tasks {
  group_label: "AI"
  group_item_label: "% Fully AI Tasks"
  sql: ${count_ai_tasks} / ${count_tasks};;
  type: number
  value_format_name: percent_1
  description: "Percentage of tasks that are fully automated by AI"
  drill_fields: [task_details*]
}

measure: pct_ai_involved_tasks {
  group_label: "AI"
  group_item_label: "% AI Involved Tasks"
  sql: ${count_ai_involved_tasks} / ${count_tasks};;
  type: number
  value_format_name: percent_1
  description: "Percentage of tasks that used AI"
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

measure: count_trt_custom_sla_breached_tasks {
  group_label: "SLAs - TRT"
  group_item_label: "TRT breaches - Custom SLA"
  sql: ${unique_key} ;;
  filters: [is_trt_breached_custom_sla: "yes"]
  type: count_distinct
  description: "Count number of distinct tasks that breached the custom TRT SLA"
  drill_fields: [task_details*]
}

measure: count_trt_sla_breached_tasks {
  group_label: "SLAs - TRT"
  group_item_label: "TRT breaches"
  sql: ${unique_key} ;;
  filters: [is_resolution_time_sla_breached: "yes"]
  type: count_distinct
  description: "Count number of distinct tasks that breached the TRT SLA"
  drill_fields: [task_details*]
}

measure: count_tpt_sla_breached_tasks {
  group_label: "SLAs - TPT"
  group_item_label: "TPT breaches"
  sql: ${unique_key} ;;
  filters: [is_processing_time_sla_breached: "yes"]
  type: count_distinct
  description: "Count number of distinct tasks that breached the TPT SLA"
  drill_fields: [task_details*]
}

measure: count_tpt_custom_sla_breached_tasks {
  group_label: "SLAs - TPT"
  group_item_label: "TPT breaches - Custom SLA"
  sql: ${unique_key} ;;
  filters: [is_tpt_breached_custom_sla: "yes"]
  type: count_distinct
  description: "Count number of distinct tasks that breached the custom TPT SLA"
  drill_fields: [task_details*]
}

  measure: count_otc_sla_breached_tasks {
    group_label: "SLAs - OTC"
    group_item_label: "OTC breaches"
    sql: ${unique_key} ;;
    filters: [is_on_time_completion_sla_breached: "yes"]
    type: count_distinct
    description: "Count number of distinct tasks that breached the OTC SLA"
    drill_fields: [task_details*]
  }

measure: count_trt_sla_tasks {
  group_label: "SLAs - TRT"
  group_item_label: "TRT instances"
  sql: ${unique_key} ;;
  filters: [has_resolution_time_sla_target: "yes"]
  type: count_distinct
  description: "Count number of distinct tasks that where the TRT SLA was applied"
  drill_fields: [task_details*]
}

measure: count_tpt_sla_tasks {
  group_label: "SLAs - TPT"
  group_item_label: "TPT instances"
  sql: ${unique_key} ;;
  filters: [has_processing_time_sla_target: "yes"]
  type: count_distinct
  description: "Count number of distinct tasks that where the TPT SLA was applied"
  drill_fields: [task_details*]
}

  measure: count_otc_sla_tasks {
    group_label: "SLAs - OTC"
    group_item_label: "OTC instances"
    sql: ${unique_key} ;;
    filters: [has_on_time_completion_sla_target: "yes"]
    type: count_distinct
    description: "Count number of distinct tasks that where the OTC SLA was applied"
    drill_fields: [task_details*]
  }

measure: pct_trt_sla_breached_tasks {
  label: "% TRT SLA breached tasks"
  group_label: "SLAs - TRT"
  group_item_label: "% TRT breached tasks"
  sql: ${count_trt_sla_breached_tasks}/nullif(${count_trt_sla_tasks}, 0) ;;
  type: number
  description: "Percentage of TRT SLA tasks that breached"
  drill_fields: [task_details*]
  value_format_name: percent_2
}

measure: pct_tpt_sla_breached_tasks {
  label: "% TPT SLA breached tasks"
  group_label: "SLAs - TPT"
  group_item_label: "% TPT breached tasks"
  sql: ${count_tpt_sla_breached_tasks}/nullif(${count_tpt_sla_tasks}, 0) ;;
  type: number
  description: "Percentage of TPT SLA tasks that breached"
  drill_fields: [task_details*]
  value_format_name: percent_2
}

measure: pct_otc_sla_breached_tasks {
  label: "% OTC SLA breached tasks"
  group_label: "SLAs - OTC"
  group_item_label: "% OTC breached tasks"
  sql: ${count_otc_sla_breached_tasks}/nullif(${count_otc_sla_tasks}, 0) ;;
  type: number
  description: "Percentage of OTC SLA tasks that breached"
  drill_fields: [task_details*]
  value_format_name: percent_2
}

measure: pct_otc_sla_adhered_tasks {
  label: "% OTC SLA adhered tasks"
  group_label: "SLAs - OTC"
  group_item_label: "% OTC adhered tasks"
  sql: 1 - ${pct_otc_sla_breached_tasks} ;;
  type: number
  description: "Percentage of OTC SLA tasks that breached"
  drill_fields: [task_details*]
  value_format_name: percent_2
}

measure: pct_trt_custom_sla_breached_tasks {
  hidden: yes
  label: "% TRT Custom SLA breached tasks"
  group_label: "SLAs - TRT"
  group_item_label: "% Custom SLA breached tasks"
  sql: ${count_trt_custom_sla_breached_tasks}/nullif(${count_trt_sla_tasks}, 0) ;;
  type: number
  description: "Percentage of TRT SLA tasks that breached the custom SLA. Only applies to tasks that already have the TRT SLA applied"
  drill_fields: [task_details*]
  value_format_name: percent_2
}

measure: pct_tpt_custom_sla_breached_tasks {
  hidden: yes
  label: "% TPT Custom SLA breached tasks"
  group_label: "SLAs - TPT"
  group_item_label: "% Custom SLA breached tasks"
  sql: ${count_tpt_custom_sla_breached_tasks}/nullif(${count_tpt_sla_tasks}, 0) ;;
  type: number
  description: "Percentage of TPT SLA tasks that breached the custom SLA. Only applies to tasks that already have the TPT SLA applied"
  drill_fields: [task_details*]
  value_format_name: percent_2
}

measure: pct_trt_custom_sla_breached_tasks_out_of_all {
  label: "% tasks with TRT Custom SLA breached"
  group_label: "SLAs - TRT"
  group_item_label: "% Custom SLA breached"
  sql: ${count_trt_custom_sla_breached_tasks}/nullif(${count_tasks}, 0) ;;
  type: number
  description: "Percentage of TRT SLA tasks that breached the custom SLA. Denominator includes ALL tasks"
  drill_fields: [task_details*]
  value_format_name: percent_2
}

measure: pct_tpt_custom_sla_breached_tasks_out_of_all {
  label: "% tasks with TPT Custom SLA breached"
  group_label: "SLAs - TPT"
  group_item_label: "% Custom SLA breached"
  sql: ${count_tpt_custom_sla_breached_tasks}/nullif(${count_tasks}, 0) ;;
  type: number
  description: "Percentage of TPT SLA tasks that breached the custom SLA. Denominator includes ALL tasks"
  drill_fields: [task_details*]
  value_format_name: percent_2
}

measure: pct_tasks_with_trt_sla {
  label: "% Tasks with TRT SLA"
  group_label: "SLAs - TRT"
  sql: ${count_trt_sla_tasks}/nullif(${count_tasks}, 0) ;;
  type: number
  description: "Percentage of tasks with a TRT SLA applied"
  drill_fields: [task_details*]
  value_format_name: percent_2
}

measure: pct_tasks_with_tpt_sla {
  label: "% Tasks with TPT SLA"
  group_label: "SLAs - TPT"
  sql: ${count_tpt_sla_tasks}/nullif(${count_tasks}, 0) ;;
  type: number
  description: "Percentage of tasks with a TPT SLA applied"
  drill_fields: [task_details*]
  value_format_name: percent_2
}

measure: pct_tasks_with_otc_sla {
  label: "% Tasks with OTC SLA"
  group_label: "SLAs - OTC"
  sql: ${count_otc_sla_tasks}/nullif(${count_tasks}, 0) ;;
  type: number
  description: "Percentage of tasks with a OTC SLA applied"
  drill_fields: [task_details*]
  value_format_name: percent_2
}

######################################################
#  Calendar Days - Averages
######################################################
measure: avg_tpt_calendar_days {
  label: "Average TPT Calendar Days"
  description: "Avg. processing time in calendar days"
  group_label: "SLAs - TPT"
  group_item_label: "Average Calendar Days"
  type: average
  sql: ${processing_time_calendar_days} ;;
  value_format_name: decimal_1
  drill_fields: [task_details*]
}

measure: avg_time_to_complete_calendar_days {
  label: "Average Time to Close Calendar Days"
  description: "Avg. time to complete in calendar days"
  group_label: "SLAs - TTC"
  group_item_label: "Average Calendar Days"
  type: average
  sql: ${time_to_complete_calendar_days} ;;
  value_format_name: decimal_1
  drill_fields: [task_details*]
}

measure: avg_trt_calendar_days {
  label: "Average TRT Calendar Days"
  description: "Avg. resolution time in calendar days"
  group_label: "SLAs - TRT"
  group_item_label: "Average Calendar Days"
  type: average
  sql: ${resolution_time_calendar_days} ;;
  value_format_name: decimal_1
  drill_fields: [task_details*]
}

######################################################
#  Calendar Days - Medians
######################################################
measure: median_tpt_calendar_days {
  label: "Median TPT Calendar Days"
  description: "Median processing time in calendar days"
  group_label: "SLAs - TPT"
  group_item_label: "Median Calendar Days"
  type: median
  sql: ${processing_time_calendar_days} ;;
  value_format_name: decimal_1
  drill_fields: [task_details*]
}

measure: median_time_to_complete_calendar_days {
  label: "Median Time to Close Calendar Days"
  description: "Median time to complete in calendar days"
  group_label: "SLAs - TTC"
  group_item_label: "Median Calendar Days"
  type: median
  sql: ${time_to_complete_calendar_days} ;;
  value_format_name: decimal_1
  drill_fields: [task_details*]
}

measure: median_trt_calendar_days {
  label: "Median TRT Calendar Days"
  description: "Median resolution time in calendar days"
  group_label: "SLAs - TRT"
  group_item_label: "Median Calendar Days"
  type: median
  sql: ${resolution_time_calendar_days} ;;
  value_format_name: decimal_1
  drill_fields: [task_details*]
}

######################################################
#  Business Days - Averages
######################################################
measure: avg_tpt_business_days {
  label: "Average TPT Business Days"
  description: "Avg. processing time in business days"
  group_label: "SLAs - TPT"
  group_item_label: "Average Business Days"
  type: average
  sql: ${processing_time_business_days} ;;
  value_format_name: decimal_1
  drill_fields: [task_details*]
}

measure: avg_trt_business_days {
  label: "Average TRT Business Days"
  description: "Avg. resolution time in business days"
  group_label: "SLAs - TRT"
  group_item_label: "Average Business Days"
  type: average
  sql: ${resolution_time_business_days} ;;
  value_format_name: decimal_1
  drill_fields: [task_details*]
}

######################################################
#  Business Days - Medians
######################################################
measure: median_tpt_business_days {
  label: "Median TPT Business Days"
  description: "Median processing time in business days"
  group_label: "SLAs - TPT"
  group_item_label: "Median Business Days"
  type: median
  sql: ${processing_time_business_days} ;;
  value_format_name: decimal_1
  drill_fields: [task_details*]
}

measure: median_trt_business_days {
  label: "Median TRT Business Days"
  description: "Median resolution time in business days"
  group_label: "SLAs - TRT"
  group_item_label: "Median Business Days"
  type: median
  sql: ${resolution_time_business_days} ;;
  value_format_name: decimal_1
  drill_fields: [task_details*]
}

######################################################
#  Calendar Hours - Averages
######################################################
measure: avg_tpt_calendar_hours {
  label: "Average TPT Calendar Hours"
  description: "Avg. processing time in calendar hours"
  group_label: "SLAs - TPT"
  group_item_label: "Average Calendar Hours"
  type: average
  sql: ${processing_time_calendar_hours} ;;
  value_format_name: decimal_1
  drill_fields: [task_details*]
}

measure: avg_time_to_complete_calendar_hours {
  label: "Average Time to Close Calendar Hours"
  description: "Avg. time to complete in calendar hours"
  group_label: "SLAs - TTC"
  group_item_label: "Average Calendar Hours"
  type: average
  sql: ${time_to_complete_calendar_hours} ;;
  value_format_name: decimal_1
  drill_fields: [task_details*]
}

measure: avg_trt_calendar_hours {
  label: "Average TRT Calendar Hours"
  description: "Avg. resolution time in calendar hours"
  group_label: "SLAs - TRT"
  group_item_label: "Average Calendar Hours"
  type: average
  sql: ${resolution_time_calendar_hours} ;;
  value_format_name: decimal_1
  drill_fields: [task_details*]
}

measure: avg_otc_delay_calendar_hours {
  label: "Average OTC Delay Calendar Hours"
  description: "Average On Time Completion delay in calendar hours"
  group_label: "SLAs - OTC"
  group_item_label: "Average Delay Calendar Hours"
  type: average
  sql: ${on_time_completion_late_hours} ;;
  value_format_name: decimal_1
  drill_fields: [task_details*]
}

######################################################
#  Calendar Hours - Medians
######################################################
measure: median_tpt_calendar_hours {
  label: "Median TPT Calendar Hours"
  description: "Median processing time in calendar hours"
  group_label: "SLAs - TPT"
  group_item_label: "Median Calendar Hours"
  type: median
  sql: ${processing_time_calendar_hours} ;;
  value_format_name: decimal_1
  drill_fields: [task_details*]
}

measure: median_time_to_complete_calendar_hours {
  label: "Median Time to Close Calendar Hours"
  description: "Median time to complete in calendar hours"
  group_label: "SLAs - TTC"
  group_item_label: "Median Calendar Hours"
  type: median
  sql: ${time_to_complete_calendar_hours} ;;
  value_format_name: decimal_1
  drill_fields: [task_details*]
}

measure: median_trt_calendar_hours {
  label: "Median TRT Calendar Hours"
  description: "Median resolution time in calendar hours"
  group_label: "SLAs - TRT"
  group_item_label: "Median Calendar Hours"
  type: median
  sql: ${resolution_time_calendar_hours} ;;
  value_format_name: decimal_1
  drill_fields: [task_details*]
}

measure: median_otc_delay_calendar_hours {
  label: "Median OTC Delay Calendar Hours"
  description: "Median On Time Completion delay in calendar hours"
  group_label: "SLAs - OTC"
  group_item_label: "Median Delay Calendar Hours"
  type: median
  sql: ${on_time_completion_late_hours} ;;
  value_format_name: decimal_1
  drill_fields: [task_details*]
}

######################################################
#  Business Hours - Averages
######################################################
measure: avg_tpt_business_hours {
  label: "Average TPT Business Hours"
  description: "Avg. processing time in business hours"
  group_label: "SLAs - TPT"
  group_item_label: "Average Business Hours"
  type: average
  sql: ${processing_time_business_hours} ;;
  value_format_name: decimal_1
  drill_fields: [task_details*]
}


measure: avg_trt_business_hours {
  label: "Average TRT Business Hours"
  description: "Avg. resolution time in business hours"
  group_label: "SLAs - TRT"
  group_item_label: "Average Business Hours"
  type: average
  sql: ${resolution_time_business_hours} ;;
  value_format_name: decimal_1
  drill_fields: [task_details*]
}

######################################################
#  Business Hours - Medians
######################################################
measure: median_tpt_business_hours {
  label: "Median TPT Business Hours"
  description: "Median processing time in business hours"
  group_label: "SLAs - TPT"
  group_item_label: "Median Business Hours"
  type: median
  sql: ${processing_time_business_hours} ;;
  value_format_name: decimal_1
  drill_fields: [task_details*]
}

measure: median_trt_business_hours {
  label: "Median TRT Business Hours"
  description: "Median resolution time in business hours"
  group_label: "SLAs - TRT"
  group_item_label: "Median Business Hours"
  type: median
  sql: ${resolution_time_business_hours} ;;
  value_format_name: decimal_1
  drill_fields: [task_details*]
}

######################################################
#  Calendar Days - P95
######################################################
measure: p95_tpt_calendar_days {
  label: "TPT p95 Calendar Days"
  description: "95th percentile of processing time (calendar days)"
  group_label: "SLAs - TPT"
  group_item_label: "P95 Calendar Days"
  type: percentile
  percentile: 95
  sql: ${processing_time_calendar_days} ;;
  value_format_name: decimal_2
  drill_fields: [task_details*]
}

measure: p95_time_to_complete_calendar_days {
  label: "Time to Close p95 Calendar Days"
  description: "95th percentile of completion time (calendar days)"
  group_label: "SLAs - TTC"
  group_item_label: "P95 Calendar Days"
  type: percentile
  percentile: 95
  sql: ${time_to_complete_calendar_days} ;;
  value_format_name: decimal_2
  drill_fields: [task_details*]
}

measure: p95_trt_calendar_days {
  label: "TRT p95 Calendar Days"
  description: "95th percentile of resolution time (calendar days)"
  group_label: "SLAs - TRT"
  group_item_label: "P95 Calendar Days"
  type: percentile
  percentile: 95
  sql: ${resolution_time_calendar_days} ;;
  value_format_name: decimal_2
  drill_fields: [task_details*]
}

measure: p95_otc_delay_calendar_hours {
  label: "p95 OTC Delay Calendar Hours"
  description: "p95 On Time Completion delay in calendar hours"
  group_label: "SLAs - OTC"
  group_item_label: "p95 Delay Calendar Hours"
  type: percentile
  percentile: 95
  sql: ${on_time_completion_late_hours} ;;
  value_format_name: decimal_1
  drill_fields: [task_details*]
}

######################################################
#  Business Days - P95
######################################################
measure: p95_tpt_business_days {
  label: "TPT p95 Business Days"
  description: "95th percentile of processing time (business days)"
  group_label: "SLAs - TPT"
  group_item_label: "P95 Business Days"
  type: percentile
  percentile: 95
  sql: ${processing_time_business_days} ;;
  value_format_name: decimal_2
  drill_fields: [task_details*]
}

measure: p95_trt_business_days {
  label: "TRT p95 Business Days"
  description: "95th percentile of resolution time (business days)"
  group_label: "SLAs - TRT"
  group_item_label: "P95 Business Days"
  type: percentile
  percentile: 95
  sql: ${resolution_time_business_days} ;;
  value_format_name: decimal_2
  drill_fields: [task_details*]
}

######################################################
#  Calendar Hours - P95
######################################################
measure: p95_tpt_calendar_hours {
  label: "TPT p95 Calendar Hours"
  description: "95th percentile of processing time (calendar hours)"
  group_label: "SLAs - TPT"
  group_item_label: "P95 Calendar Hours"
  type: percentile
  percentile: 95
  sql: ${processing_time_calendar_hours} ;;
  value_format_name: decimal_2
  drill_fields: [task_details*]
}

measure: p95_time_to_complete_calendar_hours {
  label: "Time to Close p95 Calendar Hours"
  description: "95th percentile of completion time (calendar hours)"
  group_label: "SLAs - TTC"
  group_item_label: "P95 Calendar Hours"
  type: percentile
  percentile: 95
  sql: ${time_to_complete_calendar_hours} ;;
  value_format_name: decimal_2
  drill_fields: [task_details*]
}

measure: p95_trt_calendar_hours {
  label: "TRT p95 Calendar Hours"
  description: "95th percentile of resolution time (calendar hours)"
  group_label: "SLAs - TRT"
  group_item_label: "P95 Calendar Hours"
  type: percentile
  percentile: 95
  sql: ${resolution_time_calendar_hours} ;;
  value_format_name: decimal_2
  drill_fields: [task_details*]
}

######################################################
#  Business Hours - P95
######################################################
measure: p95_tpt_business_hours {
  label: "TPT p95 Business Hours"
  description: "95th percentile of processing time (business hours)"
  group_label: "SLAs - TPT"
  group_item_label: "P95 Business Hours"
  type: percentile
  percentile: 95
  sql: ${processing_time_business_hours} ;;
  value_format_name: decimal_2
  drill_fields: [task_details*]
}

measure: p95_trt_business_hours {
  label: "TRT p95 Business Hours"
  description: "95th percentile of resolution time (business hours)"
  group_label: "SLAs - TRT"
  group_item_label: "P95 Business Hours"
  type: percentile
  percentile: 95
  sql: ${resolution_time_business_hours} ;;
  value_format_name: decimal_2
  drill_fields: [task_details*]
}


#}

}
