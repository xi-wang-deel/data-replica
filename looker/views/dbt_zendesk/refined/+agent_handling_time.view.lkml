include: "/looker/views/dbt_zendesk/base/agent_handling_time.view.lkml"
view: +agent_handling_time {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/21;;
## Updated date:12/14/24;;
## Description:' 'Agent Handling Metrics Extended;;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [tickets.ticket_link, agent.name, handled_at_time, handling_ended_at_time, avg_hs_to_handle, response_time_at_time, avg_hs_to_response]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: is_responded_to {
    type: yesno
    sql: ${response_time_at_raw} is not null ;;
    description: "True if ticket handling was the first interaction by an agent"
  }

  dimension: is_first_handling {
    type: yesno
    sql: ${handling_rank} = 1 ;;
    description: "True if handling was the first interaction the ticket had"
  }

  dimension: minutes_to_handle {
    type: number
    value_format: "[hh]:mm:ss"
    sql: 1.00 * TIMESTAMPDIFF(seconds,${handled_at_raw}, ${handling_ended_at_raw})/ 86400.0 ;;
    group_label: "Processing times"
    description: "Minutes between ticket handling started(Status Open/Assigment) & handling ended(Status Update or Reassigment)"
  }

  dimension: minutes_to_response {
    type: number
    value_format: "[hh]:mm:ss"
    sql: 1.00 * TIMESTAMPDIFF(seconds,${handled_at_raw}, ${response_time_at_raw})/ 86400.0 ;;
    group_label: "Processing times"
    description: "Minutes between ticket handling started(Status Open/Assigment) & Response"
  }

#}

##################
#---MEASURES---  #
##################

#{

  measure: count {
    label: "Count Handlings"
    type: count
    drill_fields: [detail*]
  }

  measure: count_distinct_tickets {
    label: "Count Distinct Tickets"
    type: count_distinct
    sql: ${ticket_id} ;;
    drill_fields: [detail*]
    description: "Count distinct tickets IDs"
  }

  measure: avg_hs_to_handle {
    type: average
    value_format: "[hh]:mm:ss"
    group_label: "Time to Handle [hs]"
    label: "Average hs to Handle"
    sql: ${minutes_to_handle}/60/24;;
    drill_fields: [detail*]
    tags: ["Relevant KPI"]
    description: "Average Hours between ticket handling started(Status Open/Assigment) & handling ended(Status Update or Reassigment)
    Calculates the time duration between:
    A) Moment an agent is assigned or the ticket reopens
    B) Until the ticket's status is changed or ticket is reassigned"
  }

  measure: median_hs_to_handle {
    type: number
    value_format: "[hh]:mm:ss"
    group_label: "Time to Handle [hs]"
    label: "Median hs to Handle"
    sql: median(${minutes_to_handle});;
    drill_fields: [detail*]
    description: "Median Hours between ticket handling started(Status Open/Assigment) & handling ended(Status Update or Reassigment)"
  }


  measure: avg_hs_to_response {
    type: average
    value_format: "[hh]:mm:ss"
    group_label: "Time to Response [hs]"
    label: "Average hs to Reponse"
    sql: ${minutes_to_response};;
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
    sql: median(${minutes_to_response});;
    drill_fields: [detail*]
    description: "Median Hours between ticket handling started(Status Open/Assigment) & Response"
  }

#}

   }
