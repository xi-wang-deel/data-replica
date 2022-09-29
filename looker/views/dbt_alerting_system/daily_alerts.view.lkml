view: daily_alerts {
  sql_table_name: "DBT_ALERTING_SYSTEM"."DAILY_ALERTS"
    ;;
  drill_fields: [daily_alert_id]

  dimension: daily_alert_id {
    primary_key: yes
    type: string
    sql: ${TABLE}."DAILY_ALERT_ID" ;;
  }

  dimension: average_support_ticket_rate_12_weeks {
    type: number
    sql: ${TABLE}."AVERAGE_SUPPORT_TICKET_RATE_12_WEEKS" ;;
  }

  dimension: average_support_ticket_rate_24_weeks {
    type: number
    sql: ${TABLE}."AVERAGE_SUPPORT_TICKET_RATE_24_WEEKS" ;;
  }

  dimension: average_support_ticket_rate_4_weeks {
    type: number
    sql: ${TABLE}."AVERAGE_SUPPORT_TICKET_RATE_4_WEEKS" ;;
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
    link: {
      label: "Support Tickets - Root Cause Deep Dive"
      url: "https://deel.cloud.looker.com/dashboards/194?Date=yesterday&Root+Cause+Team={{ _field._root_cause_team }}&Last+Chat+Load+Root+Cause=%22{{ value }}%22%2C-%22other__internal_email%22%2C-%22other__random%2Fspam__random%2Fspam%22%2C-%22other__duplicate_conversation__duplicate_conversation%22&Form+Name=-Support+Internal+requests&Via+Channel=-%22side_conversation%22&Group+Name=Support+L1%2CNorah"
    }
  }

  dimension: root_cause_team {
    type: string
    sql: ${TABLE}."ROOT_CAUSE_TEAM" ;;
  }

  dimension: support_ticket_rate_yesterday {
    type: number
    sql: ${TABLE}."SUPPORT_TICKET_RATE_YESTERDAY" ;;
  }

  dimension: total_tickets_24_weeks {
    type: number
    sql: ${TABLE}."TOTAL_TICKETS_24_WEEKS" ;;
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
