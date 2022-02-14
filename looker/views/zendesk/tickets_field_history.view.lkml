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
    # hidden: yes
    sql: ${TABLE}.ticket_id ;;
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
    type: number
    # hidden: yes
    sql: ${TABLE}.user_name ;;
  }

  dimension: user_role {
    type: number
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



  ########### MEASURES #################

  measure: count {
    type: count
    drill_fields: [field_name, users.id, users.custom_lead_or_contact_first_name, users.name, tickets.id]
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

  measure: avg_handle_time {
    type: average
    sql: ${time_handling_in_minutes} ;;
    value_format_name: decimal_2
  }


}
