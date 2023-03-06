view: zd_tickets_analysis_keywords_count {
  sql_table_name: "DBT_MACHINE_LEARNING"."ZD_TICKETS_ANALYSIS_KEYWORDS_COUNT"
    ;;

  dimension_group: created {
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
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension: domain {
    type: string
    sql: ${TABLE}."DOMAIN" ;;
  }

  dimension: keyword {
    type: string
    sql: ${TABLE}."KEYWORD" ;;
  }

  dimension: keywords {
    type: string
    sql: ${TABLE}."KEYWORDS" ;;
  }

  dimension: ticket_id {
    type: number
    sql: ${TABLE}."TICKET_ID" ;;
    primary_key: yes
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
