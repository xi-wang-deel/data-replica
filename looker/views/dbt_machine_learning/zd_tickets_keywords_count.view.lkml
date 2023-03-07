view: zd_tickets_keywords_count {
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

  dimension: join_id {
    type: string
    sql: ${TABLE}."JOIN_ID" ;;
  }

  dimension: keyword {
    type: string
    sql: ${TABLE}."KEYWORD" ;;
  }

  dimension: ticket_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."TICKET_ID" ;;
  }

  # Measures

  measure: count {
    label: "Count values"
    type: count
    drill_fields: [ticket_detail_text*]
  }

  measure: count_keywords {
    label: "Count keywords"
    type: count
    filters: [zd_tickets_analysis.has_problem_statement: "yes"]
    drill_fields: [ticket_detail_text*]
  }

  set: ticket_detail_text {
    fields: [zd_tickets_analysis.ticket_detail_text*]
  }
}
