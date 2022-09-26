view: daily_alerts {
  sql_table_name: "DBT_ALERTING_SYSTEM"."DAILY_ALERTS"
    ;;
  drill_fields: [daily_alert_id]

  dimension: daily_alert_id {
    primary_key: yes
    type: string
    sql: ${TABLE}."DAILY_ALERT_ID" ;;
  }

  dimension: average_support_ticket_rate_historical {
    type: number
    sql: ${TABLE}."AVERAGE_SUPPORT_TICKET_RATE_HISTORICAL" ;;
  }

  dimension: change {
    type: number
    sql: ${TABLE}."CHANGE" ;;
  }

  dimension_group: date {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."DATE" ;;
  }

  dimension: last_chat_load_root_cause {
    type: string
    sql: ${TABLE}."LAST_CHAT_LOAD_ROOT_CAUSE" ;;
  }

  dimension: root_cause_team {
    type: string
    sql: ${TABLE}."ROOT_CAUSE_TEAM" ;;
  }

  dimension: support_ticket_rate_yesterday {
    type: number
    sql: ${TABLE}."SUPPORT_TICKET_RATE_YESTERDAY" ;;
  }

  dimension: total_tickets_historical {
    type: number
    sql: ${TABLE}."TOTAL_TICKETS_HISTORICAL" ;;
  }

  dimension: total_tickets_yesterday {
    type: number
    sql: ${TABLE}."TOTAL_TICKETS_YESTERDAY" ;;
  }

  dimension: weeks_covered_by_root_cause {
    type: number
    sql: ${TABLE}."WEEKS_COVERED_BY_ROOT_CAUSE" ;;
  }

  measure: count {
    type: count
    drill_fields: [daily_alert_id]
  }
}
