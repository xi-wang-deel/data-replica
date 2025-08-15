include: "../base/fact_support_case_events.view.lkml"
view: +fact_support_case_events {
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

  set: event_details {
    fields: [
      root_ticket_id,
      active_ticket_id,
      start_at_raw,
      end_at_raw,
      agent_name,
      team,
      team_level,
      zendesk_group,
      ops_department,
      event,
      metric,
      process,
      side,
      escalation_group,
      escalation_level,
      fact_ops_support_cases.closed_at
    ]
  }

#}

############
#---SETS---#
############

#{

dimension: duration_minutes {
  group_label: "Duration"
  group_item_label: "Minutes"
  label: "Duration Minutes"
  sql: ${duration_seconds}/60 ;;
  type: number
  description: "Duration of event in minutes"
  value_format_name: decimal_1
}

dimension: duration_hours {
  group_label: "Duration"
  group_item_label: "Hours"
  label: "Duration Hours"
  sql: ${duration_seconds}/3600 ;;
  type: number
  description: "Duration of event in hours"
  value_format_name: decimal_1
}
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

dimension: duration_minutes {
  group_label: "Duration"
  group_item_label: "Minutes"
  label: "Duration Minutes"
  sql: ${duration_seconds}/60 ;;
  type: number
  description: "Duration of event in minutes"
  value_format_name: decimal_1
}

dimension: duration_hours {
  group_label: "Duration"
  group_item_label: "Hours"
  label: "Duration Hours"
  sql: ${duration_seconds}/3600 ;;
  type: number
  description: "Duration of event in hours"
  value_format_name: decimal_1
}

#}

#################
#--- MEASURES ---#
#################

#{

  measure: sum_duration_seconds {
    label: "Total Duration Seconds"
    group_label: "Total Duration"
    group_item_label: "Seconds"
    type: sum
    sql: ${duration_seconds} ;;
    value_format_name: decimal_1
    description: "Total duration of event in seconds"
    drill_fields: [event_details*]
  }

  measure: sum_duration_minutes {
    label: "Total Duration Minutes"
    group_label: "Total Duration"
    group_item_label: "Minutes"
    type: sum
    sql: ${duration_minutes} ;;
    value_format_name: decimal_1
    description: "Total duration of event in minutes"
    drill_fields: [event_details*]
  }

  measure: sum_duration_hours {
    label: "Total Duration Hours"
    group_label: "Total Duration"
    group_item_label: "Hours"
    type: sum
    sql: ${duration_hours} ;;
    value_format_name: decimal_1
    description: "Total duration of event in hours"
    drill_fields: [event_details*]
  }

  measure: avg_duration_seconds {
    label: "Average Duration Seconds"
    group_label: "Average Duration"
    group_item_label: "Seconds"
    type: number
    sql: ${sum_duration_seconds}/nullif(${count_distinct_support_cases}, 0) ;;
    value_format_name: decimal_1
    description: "Average duration of event in seconds"
    drill_fields: [event_details*]
  }

  measure: avg_duration_minutes {
    label: "Average Duration Minutes"
    group_label: "Average Duration"
    group_item_label: "Minutes"
    type: number
    sql: ${sum_duration_minutes}/nullif(${count_distinct_support_cases}, 0) ;;
    value_format_name: decimal_1
    description: "Average duration of event in minutes"
    drill_fields: [event_details*]
  }

  measure: avg_duration_hours {
    label: "Average Duration Hours"
    group_label: "Average Duration"
    group_item_label: "Hours"
    type: number
    sql: ${sum_duration_hours}/nullif(${count_distinct_support_cases}, 0) ;;
    value_format_name: decimal_1
    description: "Average duration of event in hours"
    drill_fields: [event_details*]
  }

  measure: count_distinct_support_cases {
    label: "Count Support Cases"
    group_label: "Count"
    group_item_label: "Support Cases"
    type: count_distinct
    sql: ${root_ticket_id} ;;
    description: "Count of support cases"
    drill_fields: [event_details*]
  }

#}

}
