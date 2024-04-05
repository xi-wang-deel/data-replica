
view: tickets_field_history {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_zendesk_support.zendesk_support_deel__tickets_field_history
    -- if prod -- analytics.dbt_zendesk_support.zendesk_support_deel__tickets_field_history
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/21;;
## Updated date:12/14/24;;
## Description:' 'Tickets Field history base table;;

#}


##################
#---DIMENSIONS---#
##################

#{

  dimension: field_name {
    type: string
    sql: ${TABLE}.field_name ;;
    description: "Shows the name for the updated field"
  }

  dimension: value {
    type: string
    sql: ${TABLE}.value ;;
    description: "Value selected for the updated field"
  }

  dimension: ticket_id {
    type: number
    primary_key: yes
     hidden: yes
    sql: ${TABLE}.ticket_id ;;
  }

  dimension: ticket_id_link {
    type: number
    sql: ${TABLE}.ticket_id;;
    html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.zendesk.com" height=16 width=16> {{ value }}</a> ;;
    link: {
      label: "Zendesk Ticket"
      url: "https://letsdeel.zendesk.com/agent/tickets/{{ value }}"
      icon_url: "https://d1eipm3vz40hy0.cloudfront.net/images/logos/zendesk-favicon.ico"
    }
    description: "Hyperlink to view ticket in Zendesk"
  }

  dimension_group: updated {
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      time,
      hour_of_day,
      time_of_day,
      day_of_week,
      day_of_month,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.updated ;;
    description: "Timestamp for the moment the update happened"
  }

 dimension: updated_30m_interval {
  type: date_time
   sql: ${TABLE}.updated_half_interval ;;
  html: {{ rendered_value | date: "%R" }};;
  description: "Categorize Timestamp in intervals of 30 minutes for the moment the update happened"
 }

 dimension: user_id {
   type: number
    hidden: yes
   sql: ${TABLE}.user_id ;;
 }

 dimension: user_name {
   type: string
   # hidden: yes
   sql: ${TABLE}.user_name ;;
  description: "User who did the update in the field"
 }

 dimension: user_is_agent {
   type: yesno
   # hidden: yes
   sql: ${TABLE}.user_role = 'agent' ;;
  description: "True if User who did the update in the field is a Deel Agent"
 }

  dimension: cx_ticket_status {
    type: string
    sql: ${TABLE}.new_status ;;
    description: "Custom Logic to consider a ticket interaction in CX volumne only when is new or reopened. Other statuses combinations are not taken into account - Owner: Yoav Le Ran"
  }

 dimension_group: following_status_update{
  hidden: yes
   type: time
   datatype: timestamp
   timeframes: [
     raw,
     time,
     hour_of_day,
     day_of_week,
     day_of_month,
     date,
     week,
     month,
     quarter,
     year
   ]
   sql: ${TABLE}.following_status_update ;;
 }

  dimension: support_team {
    type: string
    sql: ${TABLE}.SUPPORT_TEAM_LEAD ;;
    description: "Agents CX Support Team. Assigned manually in Zendesk. Owner: Yoav Le Ran"
  }

  dimension: was_reopened {
    type: yesno
    sql: ${TABLE}.was_reopened ;;
    description: "True if ticket is reopened by a customer reply, by an agent after the ticket was already marked as solved, by the jira automation or by the 'long_on_hold'/'short_on_hold' automation macro"
  }

  dimension: reopened_by {
    type: string
    sql: ${TABLE}.reopened_by ;;
    description: "Indicates who reopened the ticket: end_user/customer, agent, jira automation or onhold automation. Is reopened by a customer reply, by an agent after the ticket was already marked as solved, by the jira automation or by the 'long_on_hold'/'short_on_hold' automation macro"

  }

  dimension: group_assigned {
    type: string
    sql: ${TABLE}.group_assigned ;;
    description: "Group assigned to the ticket at the moment the update took place"
  }

  dimension: group_assigned_category {
    type: string
    sql: ${TABLE}.group_assigned_category ;;
    description: "Group Category for the Group assigned to the ticket at the moment the update took place"
  }

  dimension: assigned_agent_id {
    type: string
    hidden: yes
    sql: ${TABLE}.assigned_agent_id ;;
  }

  dimension: assigned_agent {
    type: string
    sql: ${TABLE}.assigned_agent ;;
    description: "Assigned agent to the ticket at the moment the update took place"
  }

  dimension: assigned_agent_role {
    type: string
    sql: ${TABLE}.assigned_agent_role ;;
    description: "Role of the Assigned agent to the ticket at the moment the update took place"
  }

  dimension: assigned_agent_team_lead {
    type: string
    sql: ${TABLE}.assigned_agent_team_lead ;;
    description: "Team of the Assigned agent to the ticket at the moment the update took place"
  }

  dimension: assigned_agent_pod {
    type: string
    sql: ${TABLE}.assigned_agent_pod ;;
    description: "POD of the Assigned agent to the ticket at the moment the update took place"
  }

  dimension: assigned_agent_age {
    type: string
    sql: ${TABLE}.assigned_agent_age ;;
    description: "Age of the Assigned agent to the ticket at the moment the update took place"
  }

  dimension_group: assigned_agent_cohort {
    type: time
    sql: ${TABLE}.assigned_agent_cohort ;;
    description: "Cohort of the Assigned agent to the ticket at the moment the update took place"
  }

  dimension_group: agent_cohort_starting_flag {
    type: time
    sql: ${TABLE}.agent_cohort_starting_flag ;;
    description: "Role of the Assigned agent  to the ticket at the moment the update took place"
  }

  dimension: assigned_agent_cohort_flag {
    type: yesno
    sql: ${TABLE}.assigned_agent_cohort_flag ;;
    description: "Time when agents' cohort training period ends"
  }

  dimension_group: response {
    hidden: yes
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      time,
      hour_of_day,
      day_of_week,
      day_of_month,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.response_time ;;
  }

  dimension_group: assignment_time {
    hidden: yes
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      time,
      hour_of_day,
      day_of_week,
      day_of_month,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.assignment_time ;;
  }

  dimension: assigned_agent_requested_internal_help {
    type: yesno
    sql: ${TABLE}.requested_internal_help ;;
    description: "Agent who requested internal help"
  }

  dimension: internal_help_request_type {
    type: string
    sql: ${TABLE}.internal_help_request_type ;;
    description: "Category for the internal help request"
  }

  dimension: days_since_ticket_created {
    type: number
    sql: ${TABLE}.days_since_created  ;;
    description: "Days between ticket creation & today"
  }

  dimension: incremental_count_assignees {
    type: number
    sql: ${TABLE}.incremental_count_assignees  ;;
    description: "Counts each assignee change in the ticket"
  }

  dimension: incremental_count_cx_assignees {
    type: number
    sql: ${TABLE}.incremental_count_cx_assignees  ;;
    description: "Counts each CX assignee change in the ticket"
  }

  dimension: incremental_count_distinct_cx_assignees {
    type: number
    sql: ${TABLE}.incremental_count_distinct_cx_assignees  ;;
    description: "Counts each different CX assignee change in the ticket"
  }

  dimension: sla_name {
    type: string
    label: "SLA Name"
    group_label: "SLAs"
    sql: ${TABLE}.sla_name ;;
   description: "When historical field is an sla metric will indicate the SLA Name"
  }

  dimension_group: sla_breached_at {
    label: "SLA Breached at"
    group_label: "SLAs"
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      time,
      hour_of_day,
      time_of_day,
      day_of_week,
      day_of_month,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.sla_breached_at ;;
   description: "SLA breached_at timestamp"
  }

  #}


}
