view: tickets_escalations {
  sql_table_name: "DBT_ZENDESK_SUPPORT"."ZD_TICKETS_ESCALATIONS"
    ;;

  dimension_group: escalated_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."ESCALATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: escalation_type {
    type: string
    sql: ${TABLE}."ESCALATION_TYPE" ;;
  }

  dimension: ticket_id {
    type: number
    sql: ${TABLE}."TICKET_ID" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}