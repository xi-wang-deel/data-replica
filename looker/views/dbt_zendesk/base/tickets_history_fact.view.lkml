include: "tickets_history_fact.view.lkml"

view: tickets_history_fact {
  view_label: "Tickets History Fact"
  sql_table_name: dbt_zendesk_support.zendesk_support_deel__tickets_history_fact ;;

####### proxy temporary calculaiton for chats
 #dimension_group: chats_proxy_first_assigment {
 #  type: time
 #  datatype: timestamp
 #  timeframes: [
 #    raw,
 #    time,
 #    date,
 #    week,
 #    week_of_year,
 #    month,
 #    quarter,
 #    year
 #  ]
 #  sql: ${TABLE}.chats_proxy_first_assigment ;;
 #}



#######




  dimension_group: first_response {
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
    sql: ${TABLE}.first_response ;;
  }

  dimension: ticket_id {
    type: number
    sql: ${TABLE}.ticket_id ;;
    hidden: yes
    primary_key: yes
  }

  dimension_group: first_updated_status {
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
    sql: ${TABLE}.first_updated_status ;;
  }

  dimension_group: last_updated_status {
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
    sql: ${TABLE}.last_updated_status ;;
  }

  dimension_group: updated {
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
    sql: ${TABLE}.updated;;
    hidden: yes
    # why is this not = to the field on ticket on some occasions? should be redundant.
  }

  dimension_group: last_updated_by_assignee {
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
    sql: ${TABLE}.last_updated_by_assignee;;
  }

  dimension_group: last_updated_by_requester {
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
    sql: ${TABLE}.last_updated_by_assignee ;;
  }

  dimension_group: solved {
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
    sql:${TABLE}.solved ;;
  }

  dimension_group: closed {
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
    sql:${TABLE}.closed ;;
  }

  dimension_group: first_solved {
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
    sql:${TABLE}.first_solved ;;
  }

  dimension_group: first_solved_or_closed {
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
    sql:${TABLE}.first_solved_or_closed ;;
  }

  dimension_group: first_solved_by_ex {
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
    sql:${TABLE}.first_solved_by_ex ;;
  }

  dimension_group: first_closed {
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
    sql:${TABLE}.first_closed ;;
  }

  dimension_group: first_closed_by_ex {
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
    sql:${TABLE}.first_closed_by_ex ;;
  }

  dimension_group: initially_assigned {
    type: time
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
    sql: ${TABLE}.initially_assigned ;;
  }

  dimension_group: initially_assigned_to_ex {
    type: time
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
    sql: ${TABLE}.initially_assigned_to_ex ;;
  }

  dimension: number_of_assignee_changes {
    type: number
    sql: ${TABLE}.number_of_assignee_changes ;;
    description: "Number of times the assignee changed for a ticket (including initial assignemnt)"
  }

  dimension: number_of_distinct_assignees {
    type: number
    sql: ${TABLE}.number_of_distinct_assignees ;;
    description: "Number of distinct assignees for a ticket"
  }

  dimension: number_of_cx_distinct_assignees {
    type: number
    sql: ${TABLE}.number_of_cx_distinct_assignees ;;
    description: "Number of distinct CX assignees for a ticket"
  }

  dimension: number_of_distinct_groups {
    type: number
    sql: ${TABLE}.number_of_distinct_groups ;;
    description: "Number of distinct groups for a ticket"
  }

  dimension: number_of_cx_distinct_groups {
    type: number
    sql: ${TABLE}.number_of_cx_distinct_groups ;;
    description: "Number of distinct CX groups for a ticket"
  }


  measure: total_number_of_distinct_assignees {
    group_label: "Distinct Assignees"
    type: sum
    sql: ${number_of_distinct_assignees} ;;
    drill_fields: [detail*]
  }

  measure: average_number_of_distinct_assignees {
    group_label: "Distinct Assignees"
    type: average
    sql: ${number_of_distinct_assignees} ;;
    value_format_name: decimal_2
    drill_fields: [detail*]
  }

  measure: median_number_of_distinct_assignees {
    group_label: "Distinct Assignees"
    type: median
    sql: ${number_of_distinct_assignees} ;;
    drill_fields: [detail*]
  }

  measure: number_of_distinct_assignees_p90 {
    group_label: "Distinct Assignees"
    type: percentile
    percentile: 90
    sql: ${number_of_distinct_assignees};;
    drill_fields: [detail*]
  }

  measure: number_of_distinct_assignees_p95 {
    group_label: "Distinct Assignees"
    type: percentile
    percentile: 95
    sql: ${number_of_distinct_assignees};;
    drill_fields: [detail*]
  }

  measure: average_number_of_cx_distinct_assignees {
    group_label: "Distinct Assignees"
    type: average
    sql: ${number_of_cx_distinct_assignees} ;;
    value_format_name: decimal_2
    drill_fields: [detail*]
  }

  measure: median_number_of_cx_distinct_assignees {
    group_label: "Distinct Assignees"
    type: median
    sql: ${number_of_cx_distinct_assignees} ;;
    drill_fields: [detail*]
  }

  measure: total_number_of_assignee_changes {
    group_label: "Assignee Changes"
    type: sum
    sql: ${number_of_assignee_changes} ;;
    drill_fields: [detail*]
  }

  measure: avg_number_of_assignee_changes {
    group_label: "Assignee Changes"
    type: average
    sql: ${number_of_assignee_changes} ;;
    value_format_name: decimal_2
    drill_fields: [detail*]
  }

  measure: median_number_of_assignee_changes {
    group_label: "Assignee Changes"
    type: median
    sql: ${number_of_assignee_changes} ;;
    drill_fields: [detail*]
  }

  measure: total_number_of_distinct_groups {
    group_label: "Distinct Groups"
    type: sum
    sql: ${number_of_distinct_groups} ;;
    drill_fields: [detail*]
  }

  measure: avg_number_of_distinct_groups {
    group_label: "Distinct Groups"
    type: average
    sql: ${number_of_distinct_groups} ;;
    value_format_name: decimal_2
    drill_fields: [detail*]
  }

  measure: median_number_of_distinct_groups {
    group_label: "Distinct Groups"
    type: median
    sql: ${number_of_distinct_groups} ;;
    drill_fields: [detail*]
  }

  measure: total_number_of_cx_distinct_groups {
    group_label: "Distinct CX Groups"
    type: sum
    sql: ${number_of_cx_distinct_groups} ;;
    drill_fields: [detail*]
  }

  measure: avg_number_of_cx_distinct_groups {
    group_label: "Distinct CX Groups"
    type: average
    sql: ${number_of_cx_distinct_groups} ;;
    value_format_name: decimal_2
    drill_fields: [detail*]
  }

  measure: median_number_of_cx_distinct_groups {
    group_label: "Distinct CX Groups"
    type: median
    sql: ${number_of_cx_distinct_groups} ;;
    drill_fields: [detail*]
  }

  set: detail {
    fields: [tickets.ticket_link, tickets.created_date, tickets.status, tickets.via_channel, requester.name, tickets.subject, assignee.name, groups.name, tickets_reopened.reopened, tickets.hours_to_first_response,tickets.days_to_solve, tickets_rating.score, tickets_rating.comment, tickets.minutes_to_solve]
  }

}
