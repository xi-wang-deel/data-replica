view: fact_support_case_events {
  sql_table_name:
     -- if dev -- dev_analytics.ops.fact_support_case_events
     -- if prod -- analytics.ops.fact_support_case_events
     ;;

  ##################
  #---VIEW ADMIN---#
  ##################

  #{

  ## Owner:'HANNAH_WEBB' ;;
  ## Created date:07/24/25;;
  ## Updated date:07/24/25;;
  ## Description:'';;

  #}

  ##################
  #---DIMENSIONS---#
  ##################

  #{

  dimension: root_ticket_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.root_ticket_id ;;
    description: "Unique identifier of the ticket that started the movement chain"
    html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="https://d1eipm3vz40hy0.cloudfront.net/images/logos/zendesk-favicon.ico" height=16 width=16> {{ value }}</a> ;;
  }
  dimension: agent_user_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.agent_user_id ;;
    description: "Name of the agent that is assigned to the support case in this time slice"
  }

  dimension: active_agent_user_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.active_agent_user_id ;;
    description: "The ID of the agent that is active during this time slice. Null when the support case is with the customer."
  }

  dimension: agent_name {
    group_label: "Agent"
    type: string
    sql: ${TABLE}.agent_name ;;
    description: "Name of the agent assigned during this time slice"
  }

  dimension: agent_email {
    group_label: "Agent"
    type: string
    sql: ${TABLE}.agent_email ;;
    description: "Email address of the agent assigned during this time slice"
  }

  dimension: team {
    group_label: "Team"
    type: string
    sql: ${TABLE}.team ;;
    description: "Name of the team that is assigned to the support case in this time slice (Zendesk group category/ subcategory)"
  }

  dimension: ops_department {
    group_label: "Team"
    type: string
    sql: ${TABLE}.ops_department ;;
    description: "Name of the ops department that is assigned to the support case in this time slice. Derived from the group category assigned"
  }

  dimension: team_level {
    group_label: "Team"
    type: string
    sql: ${TABLE}.team_level ;;
    description: "Level of the team that is assigned to the support case in this time slice"
  }

  dimension: zendesk_group {
    group_label: "Team"
    type: string
    sql: ${TABLE}.zendesk_group ;;
    description: "Group that is assigned to the support case in this time slice"
  }

  dimension: process {
    group_label: "Process"
    type: string
    sql: ${TABLE}.process ;;
    description: "The process that the support case is in; customer (idle or no action required), chat, or the team level"
  }

  dimension: side {
    group_label: "Process"
    type: string
    sql: ${TABLE}.side ;;
    description: "The side that the support case is on; customer, internal or chat"
  }

  dimension: active_team {
    group_label: "Team"
    type: string
    sql: ${TABLE}.active_team ;;
    description: "The name of the team that is active during this time slice. Null when the support case is with the customer."
  }

  dimension: event {
    group_label: "Process"
    type: string
    sql: ${TABLE}.event ;;
    description: "Event that is happening on the support case in this time slice
    This includes;
    ai_chat, agent_chat, time_to_assign, (status of the ticket), agent_active"
  }

  dimension: metric {
    group_label: "Process"
    type: string
    sql: ${TABLE}.metric ;;
    description: "agent productive time, customer, chat, time to assign"
  }

  dimension: escalation_group {
    group_label: "Escalation"
    group_item_label: "Group"
    type: string
    sql: ${TABLE}.escalation_group ;;
    description: "Group of escalation that the support case is in in this time slice"
  }

  dimension: escalation_level {
    group_label: "Escalation"
    group_item_label: "Level"
    type: string
    sql: ${TABLE}.escalation_level ;;
    description: "Level of escalation that the support case is in in this time slice"
  }

  dimension: active_ticket_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.active_ticket_id ;;
    description: "Ticket ID that was active at this time"
    html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="https://d1eipm3vz40hy0.cloudfront.net/images/logos/zendesk-favicon.ico" height=16 width=16> {{ value }}</a> ;;
  }

  dimension: escalation_chain_depth {
    group_label: "Escalation"
    group_item_label: "Chain Depth"
    type: string
    sql: ${TABLE}.escalation_chain_depth ;;
    description: "Distance from the root ticket that the support case is with"
  }

  dimension_group: start_at {
    group_label: "Start At Timeframes"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.start_at ;;
    description: "When the time slice starts"
  }

  dimension_group: end_at {
    group_label: "End At Timeframes"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.end_at ;;
    description: "When the time slice ends"
  }

  dimension: duration_seconds {
    group_label: "Duration"
    group_item_label: "Seconds"
    label: "Duration Seconds"
    type: number
    sql: ${TABLE}.duration_seconds ;;
    description: "Length of time that the time slice lasts"
  }

#}

}
