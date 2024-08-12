
view: tickets_history_fact {
  view_label: "Tickets History Fact"
  sql_table_name:
    -- if dev -- dev_analytics.dbt_zendesk_support.zendesk_support_deel__tickets_history_fact
    -- if prod -- analytics.dbt_zendesk_support.zendesk_support_deel__tickets_history_fact
    ;;
##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/21;;
## Updated date:12/14/24;;
## Description:' 'Tickets History Facts Base Model;;

#}



##################
#---DIMENSIONS---#
##################

#{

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

  dimension_group: first_open {
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
    ]
    sql:${TABLE}.first_open ;;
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

  dimension: number_of_assignee_changes_before_first_escalated {
    group_label: "Facts before 1st Escalation"
    type: number
    sql: ${TABLE}.number_of_assignee_changes_before_first_escalated ;;
    description: "Number of times the assignee changed for a ticket before 1st Escalation (including initial assignemnt)"
  }

  dimension: number_of_distinct_assignees_before_first_escalated {
    group_label: "Facts before 1st Escalation"
    type: number
    sql: ${TABLE}.number_of_distinct_assignees_before_first_escalated ;;
    description: "Number of distinct assignees for a ticket before 1st Escalation"
  }

  dimension: number_of_cx_distinct_assignees_before_first_escalated {
    group_label: "Facts before 1st Escalation"
    type: number
    sql: ${TABLE}.number_of_cx_distinct_assignees_before_first_escalated ;;
    description: "Number of distinct CX assignees for a ticket before 1st Escalation"
  }

  dimension: number_of_distinct_groups_before_first_escalated {
    group_label: "Facts before 1st Escalation"
    type: number
    sql: ${TABLE}.number_of_distinct_groups_before_first_escalated ;;
    description: "Number of distinct groups for a ticket before 1st Escalation"
  }

  dimension: number_of_cx_distinct_groups_before_first_escalated {
    group_label: "Facts before 1st Escalation"
    type: number
    sql: ${TABLE}.number_of_cx_distinct_groups_before_first_escalated ;;
    description: "Number of distinct CX groups for a ticket before 1st Escalation"
  }

  dimension: number_of_distinct_assignees_commenting_before_first_escalated {
    group_label: "Facts before 1st Escalation"
    type: number
    sql: ${TABLE}.number_of_distinct_assignees_commenting_before_first_escalated ;;
    description: "Number of distinct Assignees making public comments in the ticket before 1st Escalation"
  }

#}

}
