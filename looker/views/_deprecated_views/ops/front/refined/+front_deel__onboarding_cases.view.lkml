include: "../base/front_deel__onboarding_cases.view.lkml"
#view: +front_deel__onboarding_cases {
#
###################
##---VIEW ADMIN---#
###################
#
### Owner: Hannah Webb
#
### Created date: 2024-04-09
#
### Updated date: 2024-04-09
#
### Description: "Front Deel Onboarding Cases" surfaces the workload of the GSC Onboarding team. Each case can #span multiple messages and conversations and therefore has to be identified by a common receiver of the #messages (the person being onboarded or the "case recipient"). Each onboarding case begins with the same #message and ends with the same message, so we use these to flag the open and closing timestamps of the Case#. Messages sent to the case recipient in between this opening and closing message are also assigned to the #same onboarding case. We can use this to determine resolution time of each onboarding case.
#
###################
##---PARAMETERS---#
###################
#
##{ -- this enables to expand/collapse the code inside
#
#  parameter: timeframe_picker {
#    label: "Date Aggregation"
#    description: "Parameter to use in the dynamic timeframes which lets you have different date aggregations #(Date, Week, Month, etc)"
#    type: string
#    allowed_value: { value: "Date" }
#    allowed_value: { value: "Week" }
#    allowed_value: { value: "Month" }
#    allowed_value: { value: "Quarter" }
#    default_value: "Date"
#  }
#
##}
#
#############
##---SETS---#
#############
#
##{
#  set: case_details {
#    fields: [onboarding_case_id, onboarding_case_opened_at_time, onboarding_case_closed_at_time, #inbound_message_count, outbound_message_count]
#  }
##}
#
##########################
##---CUSTOM DIMENSIONS---#
##########################
#
##{
#  dimension: dynamic_timeframe_onboarding_case_opened_at {
#    sql:
#    case
#      when {% parameter timeframe_picker %} = 'Date' then to_char(${onboarding_case_opened_at_date})
#      when {% parameter timeframe_picker %} = 'Week' then to_char(${onboarding_case_opened_at_week})
#      when {% parameter timeframe_picker %} = 'Month' then to_char(${onboarding_case_opened_at_month})
#      when {% parameter timeframe_picker %} = 'Quarter' then to_char(${onboarding_case_opened_at_quarter})
#    end ;;
#    description: "Dynamic timeframe for Onboarding Case Opened At time, filtered using 'date picker' filter"
#  }
#
#  dimension_group: onboarding_case_resolution {
#    label: "Case Resolution Time (Hours)"
#    group_label: "Total Resolution Time (TRT)"
#    type: duration
#    intervals: [
#      second,
#      minute,
#      hour,
#      day,
#      week,
#      month
#    ]
#    sql_start: ${onboarding_case_opened_at_raw} ;;
#    sql_end: ${onboarding_case_closed_at_raw} ;;
#    description: "Time between the onboarding case opening and closing, including weekends"
#  }
#
##}
#
##################
##--- MEASURES ---#
##################
#
##{
#  measure: unique_onboarding_case_count {
#    type: count_distinct
#    sql: ${onboarding_case_id} ;;
#    drill_fields: [case_details*]
#  }
#
#  measure: avg_total_resolution_time_hours {
#    type: average
#    group_label: "Average Total Resolution Time (TRT)"
#    sql: ${hours_onboarding_case_resolution} ;;
#    drill_fields: [case_details*]
#    value_format_name: decimal_2
#    description: "Average hours between case opened and case closed, including weekends"
#  }
#
#  measure: avg_total_resolution_time_business_hours {
#    type: average
#    group_label: "Average Total Resolution Time (TRT)"
#    sql: ${business_hours_onboarding_case_open_to_closed} ;;
#    drill_fields: [case_details*]
#    value_format_name: decimal_2
#    description: "Average hours between case opened and case closed, excluding weekends"
#  }
#
##}
#
##########################################
##---DUMMY MEASURES - FOR DRILL DOWN SETS---#
##########################################
#
##{
##}
#
#}
#
