view: tickets_status_duration {
  sql_table_name: "DBT_ZENDESK_SUPPORT"."ZD_TICKETS_STATUS_DURATION"
    ;;

  dimension: closed_status_duration_hours {
    type: number
    sql: ${TABLE}."CLOSED_STATUS_DURATION_HOURS" ;;
  }

  dimension: ex_closed_status_duration_hours {
    type: number
    sql: ${TABLE}."EX_CLOSED_STATUS_DURATION_HOURS" ;;
  }

  dimension: ex_hold_status_duration_hours {
    type: number
    sql: ${TABLE}."EX_HOLD_STATUS_DURATION_HOURS" ;;
  }

  dimension: ex_new_status_duration_hours {
    type: number
    sql: ${TABLE}."EX_NEW_STATUS_DURATION_HOURS" ;;
  }

  dimension: ex_open_status_duration_hours {
    type: number
    sql: ${TABLE}."EX_OPEN_STATUS_DURATION_HOURS" ;;
  }

  dimension: ex_pending_status_duration_hours {
    type: number
    sql: ${TABLE}."EX_PENDING_STATUS_DURATION_HOURS" ;;
  }

  dimension: ex_solved_status_duration_hours {
    type: number
    sql: ${TABLE}."EX_SOLVED_STATUS_DURATION_HOURS" ;;
  }

  dimension: hold_status_duration_hours {
    type: number
    sql: ${TABLE}."HOLD_STATUS_DURATION_HOURS" ;;
  }

  dimension: new_status_duration_hours {
    type: number
    sql: ${TABLE}."NEW_STATUS_DURATION_HOURS" ;;
  }

  dimension: open_status_duration_hours {
    type: number
    sql: ${TABLE}."OPEN_STATUS_DURATION_HOURS" ;;
  }

  dimension: pending_status_duration_hours {
    type: number
    sql: ${TABLE}."PENDING_STATUS_DURATION_HOURS" ;;
  }

  dimension: solved_status_duration_hours {
    type: number
    sql: ${TABLE}."SOLVED_STATUS_DURATION_HOURS" ;;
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
}
