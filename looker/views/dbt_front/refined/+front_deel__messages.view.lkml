include: "/looker/views/dbt_front/base/front_deel__messages.view.lkml"
view: +front_deel__messages {

##################
#---VIEW ADMIN---#
##################

## Owner: Hannah Webb

## Created date: 2024-02-19

## Updated date: 2024-02-20

## Description: What is the purpose of this view?

##################
#---PARAMETERS---#
##################

#{ -- this enables to expand/collapse the code inside

  parameter: sla_breach_hours {
    type: number
    default_value: "24"
  }

  parameter: sla_warning_hours {
    type: number
    default_value: "12"
  }

#}

############
#---SETS---#
############

#{
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  dimension_group: time_until_next_outbound_message {
    type: duration
    intervals: [
      second,
      minute,
      hour,
      day
    ]
    label: "Time Until Next Outbound Message is Sent"
    description: "Only relevant for inbound messages: time until next outbound message is sent"
    sql_start: ${message_created_at_time} ;;
    sql_end: ${next_replied_at_time} ;;
  }

  dimension_group: time_since_previous_incoming_message {
    type: duration
    intervals: [
      second,
      minute,
      hour,
      day
    ]
    label: "Time Since Previous Incoming Message was Sent"
    description: "Only relevant for outbound messages: time since previous inbound message was sent"
    sql_start: ${previous_incoming_message_at_time} ;;
    sql_end: ${message_created_at_time} ;;
  }

  dimension_group: time_since_conversation_assigned {
    type: duration
    intervals: [
      second,
      minute,
      hour,
      day
    ]
    label: "Time Since Conversation Assigned"
    description: "Proxy for Handle Time: the time between the message being sent, and the last time the conversation was assigned to an agent"
    sql_start: ${last_assigned_at_time} ;;
    sql_end: ${message_created_at_time} ;;
  }

  dimension: has_sla_message_breach {
    type: yesno
    sql: (${hours_time_since_previous_incoming_message} > {% parameter sla_breach_hours %}) and ${follow_up_message_without_response} = false ;;
  }

  dimension: has_sla_message_warning {
    type: yesno
    sql: (${hours_time_since_previous_incoming_message} > {% parameter sla_warning_hours %}) and ${follow_up_message_without_response} = false ;;
  }

  dimension: handle_time_minutes {
    group_label: "Handle Time"
    type: number
    sql: ${handle_time_secs} / 60;;
    value_format_name: decimal_0
    description: "Minutes between draft opening and message sent"
  }

  dimension: handle_time_hours {
    group_label: "Handle Time"
    type: number
    sql: ${handle_time_secs} / 3600;;
    value_format_name: decimal_2
    description: "Hours between draft opening and message sent"
  }

#}

#################
#--- MEASURES ---#
#################

#{

measure: average_response_time_secs {
  type: average
  group_label: "Average Response Time"
  sql: ${seconds_time_since_previous_incoming_message} ;;
  filters: {
    field: follow_up_message_without_response
    value: "No"
  }
  value_format_name: decimal_0
  description: "Average Response Time in seconds"
}

  measure: average_response_time_minutes {
    type: average
    group_label: "Average Response Time"
    sql: ${minutes_time_since_previous_incoming_message} ;;
    filters: {
      field: follow_up_message_without_response
      value: "No"
    }
    value_format_name: decimal_0
    description: "Average Response Time in minutes"
  }

  measure: average_response_time_hours {
    type: average
    group_label: "Average Response Time"
    sql: ${hours_time_since_previous_incoming_message} ;;
    filters: {
      field: follow_up_message_without_response
      value: "No"
    }
    value_format_name: decimal_2
    description: "Average Response Time in hours"
  }

  measure: average_handle_time_secs {
    type: average
    group_label: "Average Handle Time"
    sql: ${seconds_time_since_conversation_assigned} ;;
    filters: {
      field: follow_up_message_without_response
      value: "No"
    }
    value_format_name: decimal_0
    description: "Average Handle Time in seconds; measured between conversation assigned and message sent"
  }

  measure: average_handle_time_minutes {
    type: average
    group_label: "Average Handle Time"
    sql: ${minutes_time_since_conversation_assigned} ;;
    filters: {
      field: follow_up_message_without_response
      value: "No"
    }
    value_format_name: decimal_0
    description: "Average Handle Time in minutes; measured between conversation assigned and message sent"
  }

  measure: average_handle_time_hours {
    type: average
    group_label: "Average Handle Time"
    sql: ${hours_time_since_conversation_assigned} ;;
    filters: {
      field: follow_up_message_without_response
      value: "No"
    }
    value_format_name: decimal_2
    description: "Average Handle Time in hours; measured between conversation assigned and message sent"
  }

  measure: sum_handle_time_secs {
    type: sum
    group_label: "Total Processing Time"
    sql: ${seconds_time_since_conversation_assigned} ;;
    filters: {
      field: follow_up_message_without_response
      value: "No"
    }
    value_format_name: decimal_0
    description: "Sum of Handle Time in seconds; measured between conversation assigned and message sent"
  }

  measure: sum_handle_time_minutes {
    type: sum
    group_label: "Total Processing Time"
    sql: ${minutes_time_since_conversation_assigned} ;;
    filters: {
      field: follow_up_message_without_response
      value: "No"
    }
    value_format_name: decimal_0
    description: "Sum of Handle Time in minutes; measured between conversation assigned and message sent"
  }

  measure: sum_handle_time_hours {
    type: sum
    group_label: "Total Processing Time"
    sql: ${hours_time_since_conversation_assigned} ;;
    filters: {
      field: follow_up_message_without_response
      value: "No"
    }
    value_format_name: decimal_2
    description: "Sum of Handle Time in hours; measured between conversation assigned and message sent"
  }

  measure: average_handle_time_secs_business_hours {
    hidden: yes
    type: average
    group_label: "Average Handle Time (business hours)"
    sql: ${handle_time_secs} ;;
    description: "Average Handle Time in seconds; measured between draft opening and message sent"
  }

  measure: average_handle_time_minutes_business_hours {
    hidden: yes
    type: average
    group_label: "Average Handle Time"
    sql: ${handle_time_minutes} ;;
    description: "Average Handle Time in minutes; measured between draft opening and message sent"
  }

  measure: average_handle_time_hours_business_hours {
    hidden: yes
    type: average
    group_label: "Average Handle Time"
    sql: ${handle_time_hours} ;;
    description: "Average Handle Time in hours; measured between draft opening and message sent"
  }

  measure: count_sla_message_breach {
    type: count_distinct
    sql: ${message_id} ;;
    filters: {
      field: has_sla_message_breach
      value: "Yes"
    }
    description: "Number of messages with SLA breaches"
  }

  measure: count_sla_warning_breach {
    type: count_distinct
    sql: ${message_id} ;;
    filters: {
      field: has_sla_message_warning
      value: "Yes"
    }
    description: "Number of messages with SLA warnings"
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
