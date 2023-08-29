view: agent_handling_time {
  view_label: "Agent Handling Time"
  sql_table_name: dbt_zendesk_support.zendesk_support_deel__agent_handling_time ;;

  dimension: key {
    group_label: "PK"
    hidden: yes
    primary_key: yes
    type: number
    sql: ${TABLE}.key ;;
    description: "Primary Key"
  }


  dimension: ticket_id {
    type: number
    sql: ${TABLE}.ticket_id ;;
    hidden: yes
    description: "Zendesk Unique Identifier"
  }

  dimension: agent_id {
    type: number
    hidden: yes
    sql: ${TABLE}.agent_id ;;
    description: "Zendesk Agent/User Identifier"
  }

  dimension: group_assigned {
    type: string
    sql: ${TABLE}.group_assigned ;;
    description: "Group Assigned to the ticket at the moment the handling happened"
  }

  dimension: group_assigned_category {
    type: string
    sql: ${TABLE}.group_assigned_category ;;
    description: "Category (L1,L2, etc) of Group Assigned to the ticket at the moment of handling"
  }

  dimension_group: handled_at {
    label: "Handling Started at"
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      time,
      date,
      week,
      week_of_year,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.handled_at ;;
    description: "Moment where the handling starts.
    Agent handling starts when the Agent is assigned or when the agent was already assigned and the Ticket is reopened.
    If a ticket is reopened when an agent is OOO, the interaction wont be considered as a ticket handling"
  }


  dimension_group: handling_ended_at {
    label: "Handling Ended at"
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      time,
      date,
      week,
      week_of_year,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.handling_ended_at ;;
    description: "Moment where the handling ends. Agent handling ends when the Ticket Status is updated or a new agent is assigned."
  }

  dimension_group: response_time_at {
    label: "Response Time"
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      time,
      date,
      week,
      week_of_year,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.response_time_at ;;
    description: "Moment where the agent replies after the ticket is opened/reopened."
  }

  dimension: handling_starting_event {
    type: string
    sql: ${TABLE}.handling_starting_event ;;
    description: "Indicates the event(status name or assignment) that initiated the agent interaction at the moment of handling"
  }

  dimension: handling_ending_event {
    type: string
    sql: ${TABLE}.handling_ending_event ;;
    description: "Indicates the event(status name or assignment) that ended the agent interaction at the moment of handling"
  }

  dimension: is_agent_ooo {
    label: "Is Agent OOO? (Yes/No)"
    type: yesno
    sql: ${TABLE}.is_agent_ooo ;;
    description: "True if handling agent is OOO. Filter created to exclude/include these cases as necessary"
  }

  dimension: handling_rank {
    type: number
    sql: ${TABLE}.handling_rank ;;
    description: "Indicates the handling interaction order"
  }


  ####### CUSTOM DIMENSIONS #########

  dimension: is_responded_to {
    type: yesno
    sql: ${response_time_at_raw} is not null ;;
    description: "True if ticket handling was the first interaction by an agent"
  }

  dimension: is_first_handling {
    type: yesno
    sql: ${handling_rank} = 1 ;;
    description: "True if handling has at least one comment or response"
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



  ########## #####   MEASURES    ####################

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
    description: "Average Hours between ticket handling started(Status Open/Assigment) & handling ended(Status Update or Reassigment)"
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
    description: "Average Hours between ticket handling started(Status Open/Assigment) & Response"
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


  set: detail {
    fields: [tickets.ticket_link, agent.name, handled_at_time, handling_ended_at_time, avg_hs_to_handle, response_time_at_time, avg_hs_to_response]
  }


}
