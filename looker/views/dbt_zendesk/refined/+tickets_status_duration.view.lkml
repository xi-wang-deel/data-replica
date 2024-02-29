include: "/looker/views/dbt_zendesk/base/tickets_status_duration.view.lkml"

view: +tickets_status_duration {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/21;;
## Updated date:12/14/24;;
## Description:' 'Tickets Status Duration Extended;;

#}

##################
#------SETS------#
##################

#{

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: is_open_status_duration_before_first_escalation_higher_20m {
    group_label: "General dimensions"
    type: yesno
    sql: ${TABLE}."OPEN_STATUS_DURATION_HOURS_BEFORE_FIRST_ESCALATION"* 60 > 20 ;;
    description: "Flags as true if Tickets were escalated after being opened for more than 20 minutes"
  }

  dimension: open_status_duration_minutes_before_first_escalation {
    group_label: "General dimensions"
    type: number
    value_format_name: decimal_0
    sql: ${TABLE}."OPEN_STATUS_DURATION_HOURS_BEFORE_FIRST_ESCALATION"* 60 ;;
  }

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

#}

##################
#---MEASURES---  #
##################

#{

  measure: count {
    type: count
    drill_fields: []
  }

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
    drill_fields: [tickets.ticket_detail*, is_open_status_duration_before_first_escalation_higher_20m, open_status_duration_minutes_before_first_escalation]
    description: "Count Tickets that were escalated after being opened for more than 20 minutes"
  }

#}

}
