include: "tickets_field_history.view.lkml"
include: "users.view.lkml"

view: tickets_field_history {
  sql_table_name: dbt_zendesk_support.zd_tickets_field_history ;;

  dimension: field_name {
    type: string
    sql: ${TABLE}.field_name ;;
  }

  dimension: root_cause {
    type: string
    sql: ${TABLE}.root_cause ;;
  }

  dimension: root_cause_team {
    type: string
    sql: ${TABLE}.root_cause_team ;;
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
  }

  dimension_group: updated {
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
    sql: ${TABLE}.updated ;;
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
  }

  dimension: user_role {
    type: string
    # hidden: yes
    sql: ${TABLE}.user_role ;;
  }

  dimension: user_is_agent {
    type: yesno
    # hidden: yes
    sql: ${TABLE}.user_role = 'agent' ;;
  }

  dimension: value {
    type: string
    sql: ${TABLE}.value ;;
  }

  dimension: cx_ticket_status {
    type: string
    sql: ${TABLE}.new_status ;;
  }

  dimension_group: previous_status_update{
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
    sql: ${TABLE}.previous_status_update ;;
  }


  dimension: time_handling_in_seconds_minutes {
    type: number
    hidden: yes
    value_format: "mm:ss"
    sql: ${TABLE}.time_handling / 86400.0 ;;
  }

  dimension: time_handling_in_minutes{
    type: number
    value_format: "0.00"
    sql: 1.00 * TIMESTAMPDIFF(minute,${previous_status_update_raw}, ${updated_raw}) ;;
  }

  dimension: support_team {
    type: string
    sql: ${TABLE}.SUPPORT_TEAM_LEAD ;;
    description: "Agents CX Support Team"
  }

  dimension: was_reopened {
    type: yesno
    sql: ${TABLE}.was_reopened ;;
  }

  ########### MEASURES #################

  measure: count {
    type: count
    drill_fields: [tickets.ticket_link, field_name, user_name, cx_ticket_status, updated_raw]
  }

  measure: count_distinct_tickets {
    label: "Count Distinct Tickets"
    type: count_distinct
    sql: ${ticket_id} ;;
    drill_fields: [tickets.ticket_detail*]
  }

  measure: count_distinct_agents {
    label: "Count Distinct Agents"
    type: count_distinct
    sql: case when ${user_is_agent} = 'Yes' then ${user_id} end ;;
    filters: {
      field: user_is_agent
      value: "yes"
    }
    drill_fields: [tickets.ticket_detail*]
  }


  measure: max_updated_time {
    type: date
    sql: MAX(${updated_raw}) ;;
    convert_tz: no
  }

  dimension: is_support_l1 {
    type: yesno
    sql: ${TABLE}.is_support_l1_group = 'Yes' ;;
  }

  measure: avg_handle_time {
    type: average
    sql: ${time_handling_in_minutes} ;;
    value_format_name: decimal_2
    drill_fields: [tickets.ticket_link, user_name, cx_ticket_status, avg_handle_time]
  }

  measure: count_distinct_dates {
    label: "Count Distinct Dates"
    type: count_distinct
    sql: ${updated_date} ;;
    drill_fields: [tickets.ticket_link, user_name, cx_ticket_status, updated_date ]
  }

###
}
