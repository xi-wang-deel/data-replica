include: "tickets_field_history.view.lkml"

view: tickets_field_history {
  sql_table_name: dbt_zendesk_support.zd_tickets_field_history ;;

  dimension: field_name {
    type: string
    sql: ${TABLE}.field_name ;;
  }

  dimension: root_cause {
    type: string
    sql: CASE WHEN ${TABLE}.field_name in ('360026775198') THEN ${TABLE}.value
    END;;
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
    # hidden: yes
    sql: ${TABLE}.user_id ;;
  }

  dimension: value {
    type: string
    sql: ${TABLE}.value ;;
  }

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


  measure: max_updated_time {
    type: date
    sql: MAX(${updated_raw}) ;;
    convert_tz: no
  }
}
