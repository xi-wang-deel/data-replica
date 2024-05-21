include: "/looker/views/dbt_zendesk/base/zendesk_support_deel__events_history.view.lkml"
view: +zendesk_support_deel__events_history {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HANNAH WEBB' ;;
## Created date:10/05/24;;
## Updated date:10/05/24;;
## Description:' 'Events History Metrics Extended;;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [tickets.ticket_link, ticket_id, agent.name, event_started_at_time, event_ended_at_time, avg_hs_to_handle, response_at_time, avg_hs_to_response]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: is_responded_to {
    type: yesno
    sql: ${response_at_raw} is not null ;;
    description: "True if the handling contains an agent response"
  }

  dimension: event_duration_minutes_formatted {
    group_label: "Event Duration"
    group_item_label: "HH:MM:SS"
    type: number
    sql: ${event_duration_in_seconds}/ 86400.0 ;;
    description: "Time between event started & event ended formatted like HH:MM:SS"
    value_format: "[hh]:mm:ss"
  }

  dimension: event_duration_in_minutes {
    group_label: "Event Duration"
    group_item_label: "Minutes"
    type: number
    value_format_name: duration_minutes
    sql: ${event_duration_in_seconds}/ 60.0 ;;
    description: "Minutes between event started & event ended"
  }

  dimension: event_duration_in_hours {
    group_label: "Event Duration"
    group_item_label: "Hours"
    type: number
    sql: ${event_duration_in_seconds}/ 3600.0 ;;
    description: "Hours between event started & event ended"
    value_format_name: duration_hours
  }

  dimension: event_duration_in_days {
    group_label: "Event Duration"
    group_item_label: "Days"
    type: number
    value_format_name: decimal_1
    sql: ${event_duration_in_seconds}/ 86400.0 ;;
    description: "Days between event started & event ended"
  }

  dimension: response_duration_in_minutes_formatted {
    group_label: "Response Duration"
    group_item_label: "HH:MM:SS"
    type: number
    value_format: "[hh]:mm:ss"
    sql: ${response_time_in_seconds}/ 86400.0 ;;
    description: "Time between event started & response time formatted like HH:MM:SS"
  }

  dimension: response_duration_in_minutes {
    group_label: "Response Duration"
    group_item_label: "Minutes"
    type: number
    value_format_name: decimal_0
    sql: ${response_time_in_seconds}/ 60.0 ;;
    description: "Minutes between event started & response time"
  }

  dimension: response_duration_in_hours {
    group_label: "Response Duration"
    group_item_label: "Hours"
    type: number
    value_format_name: duration_hours
    sql: ${response_time_in_seconds}/ 3600.0 ;;
    description: "Hours between event started & response time"
  }

  dimension: response_duration_in_days {
    group_label: "Response Duration"
    group_item_label: "Days"
    type: number
    value_format_name: decimal_1
    sql: ${response_time_in_seconds}/ 86400.0 ;;
    description: "Days between event started & response time"
  }

  dimension: cx_volume_status {
    type: string
    sql:  case
              when ${event_starting_value_name} = 'first_opened' then 'New'
              when ${is_cx_volume} = true and coalesce(${author_role},'end-user') = 'end_user' then 'Reopened - end_user'
              when ${is_cx_volume} = true and ${author_role} = 'agent' then 'Reopened - agent'
              when ${is_cx_volume} = 'reopened' and ${author_role} = 'jira' then 'Reopened - jira'
          end;;
    description: "Custom Logic to consider a ticket interaction in CX volumne only when is new or reopened. Other statuses combinations are not taken into account - Owner: Yoav Le Ran"
    group_label: "CX dimensions"
  }

  dimension: is_cx_new_volume {
    type: yesno
    sql:  ${is_cx_volume} = true and ${event_starting_value_name} = 'first_opened';;
    description: "Is CX New volume"
    group_label: "CX dimensions"
  }

  dimension: is_cx_reopened_volume {
    type: yesno
    sql:  ${is_cx_volume} = true and ${event_starting_value_name} = 'reopened';;
    description: "Is CX reopened volume"
    group_label: "CX dimensions"
  }

#}

##################
#---MEASURES---  #
##################

#{

  measure: count {
    hidden: yes
    type: count
    drill_fields: [detail*]
  }

  measure: count_status_changes {
    description: "Count the number of status changes"
    type: count
    filters: [event_category: "status"]
    drill_fields: [detail*]
  }

  measure: count_assignee_changes {
    description: "Count the number of assignee changes"
    type: count
    filters: [event_category: "assign"]
    drill_fields: [detail*]
  }

  measure: count_handlings {
    description: "Count the number of status changes"
    type: count
    filters: [event_category: "handling"]
    drill_fields: [detail*]
  }

  measure: count_distinct_tickets {
    label: "Count Distinct Tickets"
    type: count_distinct
    sql: ${ticket_id} ;;
    drill_fields: [detail*]
    description: "Count distinct tickets IDs"
  }

  measure: count_unique_reopened_tickets {
    label: "Distinct Tickets Count Reopened"
    type: count_distinct
    sql: case when ${event_starting_value_name} = 'reopened' then ${ticket_id} end;;
    drill_fields: [detail*]
    description: "Count tickets considered that have been opened after being 'hold' or 'solved' as 'reopened' - Owner: Yoav Le Ran"
  }

  measure: count_cx_volume {
    label: "CX Volume"
    group_label: "CX measures"
    type: count_distinct
    sql: ${tickets_field_history_unique_id};;
    filters: [
      is_cx_volume: "yes"
    ]
    drill_fields: [detail*]
    description: "Count number of CX ticket openings. See 'is_cx_volume' description for details"
  }

  measure: count_cx_new_volume {
    type: count_distinct
    group_label: "CX measures"
    filters:  [is_cx_new_volume: "yes"]
    sql: ${tickets_field_history_unique_id} ;;
    drill_fields: [detail*]
    description: "Count tickets considered as new in an CX Interaction"
  }

  measure: count_cx_reopened_volume {
    type: count_distinct
    group_label: "CX measures"
    filters:  [is_cx_reopened_volume: "yes"]
    sql: ${tickets_field_history_unique_id};;
    description: "Count tickets considered as reopened in an CX Interaction"
  }

  measure: avg_hs_to_handle {
    type: average
    group_label: "Handling Metrics (only for 'handling' events)"
    label: "Average hs to Handle"
    sql: ${event_duration_in_hours};;
    drill_fields: [detail*]
    tags: ["Relevant KPI"]
    description: "Average Hours between ticket handling started(Status Open/Assigment) & handling ended(Status Update or Reassigment)
    Calculates the time duration between:
    A) Moment an agent is assigned or the ticket reopens
    B) Until the ticket's status is changed or ticket is reassigned"
    filters: [event_category: "handling"]
    value_format_name: duration_hours
  }

  measure: median_hs_to_handle {
    type: median
    group_label: "Handling Metrics (only for 'handling' events)"
    label: "Median hs to Handle"
    sql: ${event_duration_in_hours};;
    drill_fields: [detail*]
    filters: [event_category: "handling"]
    description: "Median Hours between ticket handling started(Status Open/Assigment) & handling ended(Status Update or Reassigment)"
    value_format_name: duration_hours
  }


  measure: avg_hs_to_response {
    type: average
    value_format: "[hh]:mm:ss"
    group_label: "Time to Response [hs]"
    label: "Average hs to Reponse"
    sql: ${response_duration_in_minutes};;
    drill_fields: [detail*]
    tags: ["Relevant KPI", "Time Processing"]
    description: "Average Hours between ticket handling started(Status Open/Assigment) & Response
    Calculates the time duration between:
    A) Moment an agent is assigned to a ticket or the ticket reopens
    B) Until the agent responds publicly in the ticket"
  }

  measure: median_hs_to_response {
    type: number
    value_format: "[hh]:mm:ss"
    group_label: "Time to Response [hs]"
    label: "Median hs to Reponse"
    sql: median(${response_duration_in_minutes});;
    drill_fields: [detail*]
    description: "Median Hours between ticket handling started(Status Open/Assigment) & Response"
  }

#}

}
