view: tickets_status_duration {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_zendesk_support.zendesk_support_deel__tickets_status_duration
    -- if prod -- analytics.dbt_zendesk_support.zendesk_support_deel__tickets_status_duration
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
    sql: ${TABLE}.closed_status_duration_hours ;;
  }

  dimension: ex_closed_status_duration_hours {
    group_label: "Employee experience dimensions"
    type: number
    sql: ${TABLE}.ex_closed_status_duration_hours ;;
  }

  dimension: ex_hold_status_duration_hours {
    group_label: "Employee experience dimensions"
    type: number
    sql: ${TABLE}.ex_hold_status_duration_hours ;;
  }

  dimension: ex_new_status_duration_hours {
    group_label: "Employee experience dimensions"
    type: number
    sql: ${TABLE}.ex_new_status_duration_hours ;;
  }

  dimension: ex_open_status_duration_hours {
    group_label: "Employee experience dimensions"
    type: number
    sql: ${TABLE}.ex_open_status_duration_hours ;;
  }

  dimension: ex_pending_status_duration_hours {
    group_label: "Employee experience dimensions"
    type: number
    sql: ${TABLE}.ex_pending_status_duration_hours ;;
  }

  dimension: ex_solved_status_duration_hours {
    group_label: "Employee experience dimensions"
    type: number
    sql: ${TABLE}.ex_solved_status_duration_hours ;;
  }

  dimension: hold_status_duration_hours {
    group_label: "General dimensions"
    type: number
    sql: ${TABLE}.hold_status_duration_hours ;;
  }

  dimension: new_status_duration_hours {
    group_label: "General dimensions"
    type: number
    sql: ${TABLE}.new_status_duration_hours ;;
  }

  dimension: open_status_duration_hours {
    group_label: "General dimensions"
    type: number
    sql: ${TABLE}.open_status_duration_hours ;;
  }

  dimension: pending_status_duration_hours {
    group_label: "General dimensions"
    type: number
    sql: ${TABLE}.pending_status_duration_hours ;;
  }

  dimension: solved_status_duration_hours {
    group_label: "General dimensions"
    type: number
    sql: ${TABLE}.solved_status_duration_hours ;;
  }

  dimension: partial_inbetween_solved_status_duration_hours {
    group_label: "General dimensions"
    type: number
    sql: ${TABLE}.partial_inbetween_solved_status_duration_hours ;;
  }

  dimension: open_status_duration_hours_before_first_escalation {
    group_label: "General dimensions"
    type: number
    sql: ${TABLE}.open_status_duration_hours_before_first_escalation ;;
  }

  dimension: ticket_id {
    primary_key: yes
    type: number
    sql: ${TABLE}.ticket_id ;;
  }

}
