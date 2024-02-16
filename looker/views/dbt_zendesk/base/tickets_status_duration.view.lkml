view: tickets_status_duration {
  sql_table_name: dbt_zendesk_support.zendesk_support_deel__tickets_status_duration
    ;;

  dimension: closed_status_duration_hours {
    group_label: "General dimensions"
    type: number
    sql: ${TABLE}."CLOSED_STATUS_DURATION_HOURS" ;;
  }

  dimension: ex_closed_status_duration_hours {
    group_label: "Employee experience dimensions"
    type: number
    sql: ${TABLE}."EX_CLOSED_STATUS_DURATION_HOURS" ;;
  }

  dimension: ex_hold_status_duration_hours {
    group_label: "Employee experience dimensions"
    type: number
    sql: ${TABLE}."EX_HOLD_STATUS_DURATION_HOURS" ;;
  }

  dimension: ex_new_status_duration_hours {
    group_label: "Employee experience dimensions"
    type: number
    sql: ${TABLE}."EX_NEW_STATUS_DURATION_HOURS" ;;
  }

  dimension: ex_open_status_duration_hours {
    group_label: "Employee experience dimensions"
    type: number
    sql: ${TABLE}."EX_OPEN_STATUS_DURATION_HOURS" ;;
  }

  dimension: ex_pending_status_duration_hours {
    group_label: "Employee experience dimensions"
    type: number
    sql: ${TABLE}."EX_PENDING_STATUS_DURATION_HOURS" ;;
  }

  dimension: ex_solved_status_duration_hours {
    group_label: "Employee experience dimensions"
    type: number
    sql: ${TABLE}."EX_SOLVED_STATUS_DURATION_HOURS" ;;
  }

  dimension: hold_status_duration_hours {
    group_label: "General dimensions"
    type: number
    sql: ${TABLE}."HOLD_STATUS_DURATION_HOURS" ;;
  }

  dimension: new_status_duration_hours {
    group_label: "General dimensions"
    type: number
    sql: ${TABLE}."NEW_STATUS_DURATION_HOURS" ;;
  }

  dimension: open_status_duration_hours {
    group_label: "General dimensions"
    type: number
    sql: ${TABLE}."OPEN_STATUS_DURATION_HOURS" ;;
  }

  dimension: pending_status_duration_hours {
    group_label: "General dimensions"
    type: number
    sql: ${TABLE}."PENDING_STATUS_DURATION_HOURS" ;;
  }

  dimension: solved_status_duration_hours {
    group_label: "General dimensions"
    type: number
    sql: ${TABLE}."SOLVED_STATUS_DURATION_HOURS" ;;
  }

  dimension: partial_inbetween_solved_status_duration_hours {
    group_label: "General dimensions"
    type: number
    sql: ${TABLE}."PARTIAL_INBETWEEN_SOLVED_STATUS_DURATION_HOURS" ;;
  }

  dimension: open_status_duration_hours_before_first_escalation {
    group_label: "General dimensions"
    type: number
    sql: ${TABLE}."OPEN_STATUS_DURATION_HOURS_BEFORE_FIRST_ESCALATION" ;;
  }

  dimension: is_open_status_duration_before_first_escalation_higher_20m {
    group_label: "General dimensions"
    type: yesno
    sql: ${TABLE}."OPEN_STATUS_DURATION_HOURS_BEFORE_FIRST_ESCALATION"* 60 > 20 ;;
    description: "Flags as true if Tickets were escalated after being opened for more than 20 minutes"
  }

  dimension: ticket_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."TICKET_ID" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }

  ### CUSTOM DIMENSIONS ###

  dimension: ex_actionable_duration_hours {
    group_label: "Employee experience dimensions"
    type: number
    sql: coalesce(${TABLE}."OPEN_STATUS_DURATION_HOURS",0) + coalesce(${TABLE}."NEW_STATUS_DURATION_HOURS",0);;
    value_format_name: duration_hours
  }

  dimension: actionable_duration_hours {
    group_label: "General dimensions"
    type: number
    sql: ifnull(${TABLE}."OPEN_STATUS_DURATION_HOURS",0) + ifnull(${TABLE}."NEW_STATUS_DURATION_HOURS",0) + ifnull(${TABLE}."PENDING_STATUS_DURATION_HOURS",0) + ifnull(${TABLE}."HOLD_STATUS_DURATION_HOURS",0) ;;
    value_format_name: duration_hours
  }

  ### MEASURES ###

  measure: avg_closed_status_duration_hours {
    group_label: "General measures"
    type: average
    sql: ${closed_status_duration_hours} ;;
    value_format_name: duration_hours
  }

  measure: avg_ex_closed_status_duration_hours {
    group_label: "Employee experience measures"
    type: average
    sql: ${ex_closed_status_duration_hours} ;;
    value_format_name: duration_hours
  }

  measure: avg_ex_hold_status_duration_hours {
    group_label: "Employee experience measures"
    type: average
    sql: ${ex_hold_status_duration_hours} ;;
    value_format_name: duration_hours
  }

  measure: avg_ex_new_status_duration_hours {
    group_label: "Employee experience measures"
    type: average
    sql: ${ex_new_status_duration_hours} ;;
    value_format_name: duration_hours
  }

  measure: avg_ex_open_status_duration_hours {
    group_label: "Employee experience measures"
    type: average
    sql: ${ex_open_status_duration_hours} ;;
    value_format_name: duration_hours
  }

  measure: avg_ex_pending_status_duration_hours {
    group_label: "Employee experience measures"
    type: average
    sql: ${ex_pending_status_duration_hours} ;;
    value_format_name: duration_hours
  }

  measure: avg_ex_solved_status_duration_hours {
    group_label: "Employee experience measures"
    type: average
    sql: ${ex_solved_status_duration_hours} ;;
    value_format_name: duration_hours
  }

  measure: avg_ex_actionable_duration_hours {
    group_label: "Employee experience measures"
    type: average
    sql: ${ex_actionable_duration_hours} ;;
    value_format_name: duration_hours
  }

  measure: median_ex_actionable_duration_hours {
    group_label: "Employee experience measures"
    type: number
    sql: median(${ex_actionable_duration_hours}) ;;
    value_format_name: duration_hours
  }

  measure: avg_actionable_duration_hours {
    group_label: "General measures"
    type: average
    sql: ${actionable_duration_hours} ;;
    value_format_name: duration_hours
  }

  measure: median_actionable_duration_hours {
    group_label: "General measures"
    type: number
    sql: median(${actionable_duration_hours}) ;;
    value_format_name: duration_hours
  }

  measure: avg_hold_status_duration_hours {
    group_label: "General measures"
    type: average
    sql: ${hold_status_duration_hours} ;;
    value_format_name: duration_hours
  }

  measure: avg_new_status_duration_hours {
    group_label: "General measures"
    type: average
    sql: ${new_status_duration_hours} ;;
    value_format_name: duration_hours
  }

  measure: avg_open_status_duration_hours {
    group_label: "General measures"
    type: average
    sql: ${open_status_duration_hours} ;;
    value_format_name: duration_hours
  }

  measure: avg_pending_status_duration_hours {
    group_label: "General measures"
    type: average
    sql: ${pending_status_duration_hours} ;;
    value_format_name: duration_hours
  }

  measure: avg_solved_status_duration_hours {
    group_label: "General measures"
    type: average
    sql: ${solved_status_duration_hours} ;;
    value_format_name: duration_hours
  }

  measure: avg_partial_inbetween_solved_status_duration_hours {
    group_label: "General measures"
    type: average
    sql: ${partial_inbetween_solved_status_duration_hours} ;;
    value_format_name: duration_hours
  }


  measure: count_open_status_duration_before_first_escalation_higher_20m {
    group_label: "General dimensions"
    label: "Count Tickets escalated after opened for more than 20 minutes"
    type: count_distinct
    sql: ${ticket_id} ;;
    filters: [is_open_status_duration_before_first_escalation_higher_20m: "Yes"]
    description: "Count Tickets that were escalated after being opened for more than 20 minutes"
  }

}
