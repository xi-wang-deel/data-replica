#include: "../base/front_deel__messages.view.lkml"
#view: +front_deel__messages {
#
###################
##---VIEW ADMIN---#
###################
#
### Owner: Hannah Webb
#
### Created date: 2024-02-19
#
### Updated date: 2024-02-20
#
### Description: What is the purpose of this view?
#
###################
##---PARAMETERS---#
###################
#
##{ -- this enables to expand/collapse the code inside
#
#  parameter: sla_breach_hours {
#    type: number
#    default_value: "24"
#  }
#
#  parameter: sla_warning_hours {
#    type: number
#    default_value: "12"
#  }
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
#  set: message_details {
#    fields: [message_link, conversation_link, front_deel__teammates.teammate_email, message_created_at_time, #message_direction]
#  }
#
#  set: sla_details {
#    fields: [message_link, conversation_link, message_created_at_time, message_direction, #hours_time_since_previous_incoming_message, first_outbound_message_in_conversation, #follow_up_message_without_response, has_sla_message_breach_business_hours]
#  }
#
#  set: handle_time_details {
#    fields: [message_link, conversation_link, message_created_at_time, message_direction, #last_assigned_at_time, follow_up_message_without_response]
#  }
##}
#
##########################
##---CUSTOM DIMENSIONS---#
##########################
#
##{
#
#  dimension: message_link {
#    type: string
#    sql: ${message_id}  ;;
#    html: <a href="https://app.frontapp.com/open/{{ value }}?key=XwPcM_LMHJOTTXWKY7kpDDg6JIJ6E-nk" target#="_blank"><img src="http://www.google.com/s2/favicons?domain=www.front.com" height=16 width=16> {{ #value }}</a> ;;
#    label: "Message Link"
#    description: "Front Message Hyperlink"
#  }
#
#  dimension: conversation_link {
#    type: string
#    sql: ${conversation_id}  ;;
#    html: <a href="https://app.frontapp.com/open/{{ value }}?key=69qTKk7j32Gfw4muIxshtpwYusxXdF_s" target#="_blank"><img src="http://www.google.com/s2/favicons?domain=www.front.com" height=16 width=16> {{ #value }}</a> ;;
#    label: "Conversation Link"
#    description: "Front Conversation Hyperlink"
#  }
#
#  dimension_group: time_until_next_outbound_message {
#    type: duration
#    intervals: [
#      second,
#      minute,
#      hour,
#      day
#    ]
#    label: "Time Until Next Outbound Message is Sent"
#    description: "Only relevant for inbound messages: time until next outbound message is sent"
#    sql_start: ${message_created_at_time} ;;
#    sql_end: ${next_replied_at_time} ;;
#  }
#
#  dimension_group: time_since_previous_incoming_message {
#    type: duration
#    intervals: [
#      second,
#      minute,
#      hour,
#      day
#    ]
#    label: "Time Since Previous Incoming Message was Sent"
#    description: "Only relevant for outbound messages: time since previous inbound message was sent"
#    sql_start: ${previous_incoming_message_at_time} ;;
#    sql_end: ${message_created_at_time} ;;
#  }
#
#  dimension: dynamic_timeframe_message_created_at {
#    sql:
#    case
#      when {% parameter timeframe_picker %} = 'Date' then to_char(${message_created_at_date})
#      when {% parameter timeframe_picker %} = 'Week' then to_char(${message_created_at_week})
#      when {% parameter timeframe_picker %} = 'Month' then to_char(${message_created_at_month})
#      when {% parameter timeframe_picker %} = 'Quarter' then to_char(${message_created_at_quarter})
#    end ;;
#  }
#
#  dimension_group: time_since_conversation_assigned {
#    type: duration
#    intervals: [
#      second,
#      minute,
#      hour,
#      day
#    ]
#    label: "Time Since Conversation Assigned"
#    description: "Proxy for Handle Time: the time between the message being sent, and the last time the #conversation was assigned to an agent"
#    sql_start: ${last_assigned_at_time} ;;
#    sql_end: ${message_created_at_time} ;;
#  }
#
#  dimension: has_sla_message_breach_business_hours {
#    group_label: "SLA flags"
#    type: yesno
#    sql: (${business_hours_since_previous_incoming_message} > {% parameter sla_breach_hours %})
#          and ${follow_up_message_without_response} = false
#          and ${message_direction} = 'outbound' ;;
#  }
#
#  dimension: has_sla_message_warning_business_hours {
#    group_label: "SLA flags"
#    type: yesno
#    sql: (${business_hours_since_previous_incoming_message} > {% parameter sla_warning_hours %})
#          and ${follow_up_message_without_response} = false
#          and ${message_direction} = 'outbound' ;;
#  }
#
#  dimension: has_sla_message_breach {
#    group_label: "SLA flags"
#    type: yesno
#    sql: (${hours_time_since_previous_incoming_message} > {% parameter sla_breach_hours %})
#          and ${follow_up_message_without_response} = false
#          and ${message_direction} = 'outbound' ;;
#  }
#
#  dimension: has_sla_message_warning {
#    group_label: "SLA flags"
#    type: yesno
#    sql: (${hours_time_since_previous_incoming_message} > {% parameter sla_warning_hours %})
#          and ${follow_up_message_without_response} = false
#          and ${message_direction} = 'outbound' ;;
#  }
#
#  dimension: handle_time_minutes {
#    group_label: "Handle Time"
#    type: number
#    sql: ${handle_time_secs} / 60;;
#    value_format_name: decimal_0
#    description: "Minutes between draft opening and message sent"
#  }
#
#  dimension: handle_time_hours {
#    group_label: "Handle Time"
#    type: number
#    sql: ${handle_time_secs} / 3600;;
#    value_format_name: decimal_2
#    description: "Hours between draft opening and message sent"
#  }
#
##}
#
##################
##--- MEASURES ---#
##################
#
##{
#
#  measure: count {
#    hidden: no
#    type: count
#    drill_fields: [message_details*]
#  }
#
##}
#
#
#measure: average_response_time_secs {
#  hidden: yes
#  type: average
#  group_label: "Average Response Time"
#  sql: ${seconds_time_since_previous_incoming_message} ;;
#  filters: {
#    field: follow_up_message_without_response
#    value: "No"
#  }
#  value_format_name: decimal_0
#  description: "Average Response Time in seconds"
#  drill_fields: [sla_details*]
#}
#
#  measure: average_response_time_minutes {
#    hidden: yes
#    type: average
#    group_label: "Average Response Time"
#    sql: ${minutes_time_since_previous_incoming_message} ;;
#    filters: {
#      field: follow_up_message_without_response
#      value: "No"
#    }
#    value_format_name: decimal_0
#    description: "Average Response Time in minutes"
#    drill_fields: [sla_details*]
#  }
#
#  measure: average_response_time_hours {
#    type: average
#    group_label: "Average Response Time"
#    sql: ${hours_time_since_previous_incoming_message} ;;
#    filters: {
#      field: follow_up_message_without_response
#      value: "No"
#    }
#    value_format_name: decimal_2
#    description: "Average Response Time in hours"
#    drill_fields: [sla_details*]
#  }
#
#  measure: average_response_time_business_hours {
#    type: average
#    group_label: "Average Response Time"
#    sql: ${business_hours_since_previous_incoming_message} ;;
#    filters: {
#      field: follow_up_message_without_response
#      value: "No"
#    }
#    value_format_name: decimal_2
#    description: "Average Response Time in business hours"
#    drill_fields: [sla_details*]
#  }
#
#  measure: average_first_response_time_secs {
#    hidden: yes
#    type: average
#    group_label: "Average First Response Time"
#    sql: ${seconds_time_since_previous_incoming_message} ;;
#    filters: {
#      field: first_outbound_message_in_conversation
#      value: "Yes"
#    }
#    value_format_name: decimal_0
#    description: "Average First Response Time in seconds"
#    drill_fields: [sla_details*]
#  }
#
#  measure: average_first_response_time_minutes {
#    hidden: yes
#    type: average
#    group_label: "Average First Response Time"
#    sql: ${minutes_time_since_previous_incoming_message} ;;
#    filters: {
#      field: first_outbound_message_in_conversation
#      value: "Yes"
#    }
#    value_format_name: decimal_0
#    description: "Average First Response Time in minutes"
#    drill_fields: [sla_details*]
#  }
#
#  measure: average_first_response_time_hours {
#    type: average
#    group_label: "Average First Response Time"
#    sql: ${hours_time_since_previous_incoming_message} ;;
#    filters: {
#      field: first_outbound_message_in_conversation
#      value: "Yes"
#    }
#    value_format_name: decimal_2
#    description: "Average First Response Time in hours"
#    drill_fields: [sla_details*]
#  }
#
#  measure: average_first_response_time_business_hours {
#    type: average
#    group_label: "Average First Response Time"
#    sql: ${business_hours_since_previous_incoming_message} ;;
#    filters: {
#      field: first_outbound_message_in_conversation
#      value: "Yes"
#    }
#    value_format_name: decimal_2
#    description: "Average First Response Time in business hours"
#    drill_fields: [handle_time_details*]
#  }
#
#  measure: average_handle_time_secs {
#    type: average
#    group_label: "Average Handle Time"
#    sql: ${seconds_time_since_conversation_assigned} ;;
#    filters: {
#      field: follow_up_message_without_response
#      value: "No"
#    }
#    value_format_name: decimal_0
#    description: "Average Handle Time in seconds; measured between conversation assigned and message sent"
#    drill_fields: [handle_time_details*]
#  }
#
#  measure: average_handle_time_minutes {
#    type: average
#    group_label: "Average Handle Time"
#    sql: ${minutes_time_since_conversation_assigned} ;;
#    filters: {
#      field: follow_up_message_without_response
#      value: "No"
#    }
#    value_format_name: decimal_0
#    description: "Average Handle Time in minutes; measured between conversation assigned and message sent"
#    drill_fields: [handle_time_details*]
#  }
#
#  measure: average_handle_time_hours {
#    type: average
#    group_label: "Average Handle Time"
#    sql: ${hours_time_since_conversation_assigned} ;;
#    filters: {
#      field: follow_up_message_without_response
#      value: "No"
#    }
#    value_format_name: decimal_2
#    description: "Average Handle Time in hours; measured between conversation assigned and message sent"
#    drill_fields: [handle_time_details*]
#  }
#
#  measure: sum_handle_time_secs {
#    type: sum
#    group_label: "Total Processing Time"
#    sql: ${seconds_time_since_conversation_assigned} ;;
#    filters: {
#      field: follow_up_message_without_response
#      value: "No"
#    }
#    value_format_name: decimal_0
#    description: "Sum of Handle Time in seconds; measured between conversation assigned and message sent"
#    drill_fields: [handle_time_details*]
#  }
#
#  measure: sum_handle_time_minutes {
#    type: sum
#    group_label: "Total Processing Time"
#    sql: ${minutes_time_since_conversation_assigned} ;;
#    filters: {
#      field: follow_up_message_without_response
#      value: "No"
#    }
#    value_format_name: decimal_0
#    description: "Sum of Handle Time in minutes; measured between conversation assigned and message sent"
#    drill_fields: [handle_time_details*]
#  }
#
#  measure: sum_handle_time_hours {
#    type: sum
#    group_label: "Total Processing Time"
#    sql: ${hours_time_since_conversation_assigned} ;;
#    filters: {
#      field: follow_up_message_without_response
#      value: "No"
#    }
#    value_format_name: decimal_2
#    description: "Sum of Handle Time in hours; measured between conversation assigned and message sent"
#    drill_fields: [handle_time_details*]
#  }
#
#  measure: average_handle_time_secs_business_hours {
#    hidden: yes
#    type: average
#    group_label: "Average Handle Time (business hours)"
#    sql: ${handle_time_secs} ;;
#    description: "Average Handle Time in seconds; measured between draft opening and message sent"
#  }
#
#  measure: average_handle_time_minutes_business_hours {
#    hidden: yes
#    type: average
#    group_label: "Average Handle Time"
#    sql: ${handle_time_minutes} ;;
#    description: "Average Handle Time in minutes; measured between draft opening and message sent"
#  }
#
#  measure: average_handle_time_hours_business_hours {
#    hidden: yes
#    type: average
#    group_label: "Average Handle Time"
#    sql: ${handle_time_hours} ;;
#    description: "Average Handle Time in hours; measured between draft opening and message sent"
#  }
#
#  measure: count_sla_message_breach_business_hours {
#    type: count_distinct
#    sql: ${message_id} ;;
#    filters: {
#      field: has_sla_message_breach_business_hours
#      value: "Yes"
#    }
#    group_label: "SLA Counts"
#    description: "Number of messages with SLA breaches, excluding weekends"
#    drill_fields: [sla_details*]
#  }
#
#  measure: count_sla_message_breach {
#    label: "Count SLA Message Breach (24/7)"
#    type: count_distinct
#    sql: ${message_id} ;;
#    filters: {
#      field: has_sla_message_breach
#      value: "Yes"
#    }
#    group_label: "SLA Counts"
#    description: "Number of messages with SLA breaches, including weekends"
#    drill_fields: [sla_details*]
#  }
#
#  measure: count_sla_message_warning_business_hours {
#    type: count_distinct
#    sql: ${message_id} ;;
#    filters: {
#      field: has_sla_message_warning_business_hours
#      value: "Yes"
#    }
#    group_label: "SLA Counts"
#    description: "Number of messages with SLA warnings, excluding weekends"
#    drill_fields: [sla_details*]
#  }
#
#  measure: count_sla_message_warning {
#    label: "Count SLA Message Warning (24/7)"
#    type: count_distinct
#    sql: ${message_id} ;;
#    filters: {
#      field: has_sla_message_warning
#      value: "Yes"
#    }
#    group_label: "SLA Counts"
#    description: "Number of messages with SLA warnings, including weekends"
#    drill_fields: [sla_details*]
#  }
#
#  measure: count_inbound_messages {
#    type: count_distinct
#    sql: ${message_id} ;;
#    filters: {
#      field: message_direction
#      value: "inbound"
#    }
#    group_label: "Message Counts"
#    description: "Number of inbound messages, either initiating the conversation or replying"
#    drill_fields: [message_details*]
#  }
#
#  measure: count_outbound_messages {
#    type: count_distinct
#    sql: ${message_id} ;;
#    filters: {
#      field: message_direction
#      value: "outbound"
#    }
#    group_label: "Message Counts"
#    description: "Number of outbound messages, either initiating the conversation or replying"
#    drill_fields: [message_details*]
#  }
#
#  measure: count_outbound_replies {
#    type: count_distinct
#    sql: ${message_id} ;;
#    filters: [
#      message_direction: "outbound",
#      first_message_in_conversation: "no"
#    ]
#    group_label: "Message Counts"
#    description: "Number of outbound messages, replying to an inbound message"
#    drill_fields: [message_details*]
#  }
#
#  measure: count_inbound_replies {
#    type: count_distinct
#    sql: ${message_id} ;;
#    filters: [
#      message_direction: "inbound",
#      first_message_in_conversation: "no"
#    ]
#    group_label: "Message Counts"
#    description: "Number of inbound messages, replying to an outbound message"
#    drill_fields: [message_details*]
#  }
#
#  measure: perc_sla_breaches_business_hours {
#    label: "% SLA Breaches"
#    type: number
#    sql: ${count_sla_message_breach_business_hours} / nullif(${count_outbound_replies},0) ;;
#    description: "SLA breaches excluding weekends. Numerator: number of messages with SLA breaches, #denominator: number of outbound messages sent as a reply"
#    value_format_name: percent_1
#    drill_fields: [sla_details*]
#  }
#
#  measure: perc_sla_breaches {
#    label: "% SLA Breaches (24/7)"
#    type: number
#    sql: ${count_sla_message_breach} / nullif(${count_outbound_replies},0) ;;
#    description: "SLA breaches including weekends. Numerator: number of messages with SLA breaches, #denominator: number of outbound messages sent as a reply"
#    value_format_name: percent_1
#    drill_fields: [sla_details*]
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
