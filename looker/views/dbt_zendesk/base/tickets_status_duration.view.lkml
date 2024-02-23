view: tickets_status_duration {
  sql_table_name: dbt_zendesk_support.zendesk_support_deel__tickets_status_duration
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/21;;
## Updated date:12/14/24;;
## Description:' 'Tickets Statuses Duration base model;;

#}

##################
#---DIMENSIONS---#
##################

#{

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

  dimension: ticket_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."TICKET_ID" ;;
  }

}
