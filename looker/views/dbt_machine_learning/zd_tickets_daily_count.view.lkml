view: zd_tickets_daily_count {
  sql_table_name: "DBT_MACHINE_LEARNING"."ZD_TICKETS_DAILY_COUNT"
    ;;

  dimension_group: created {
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
    sql: ${TABLE}."CREATED_DATE" ;;
  }

  dimension: daily_count {
    type: number
    sql: ${TABLE}."DAILY_COUNT" ;;
  }

  dimension: join_id {
    primary_key: yes
    type: string
    sql: ${TABLE}."JOIN_ID" ;;
  }

  dimension: keyword {
    type: string
    sql: ${TABLE}."KEYWORD" ;;
  }

  # Measures

  measure: count {
    label: "Count"
    type: count
    drill_fields: [zd_tickets_keywords_count.ticket_detail_text*]
  }

  measure: sum {
    label: "Sum counts"
    type: sum
    sql: ${daily_count} ;;
    drill_fields: [zd_tickets_keywords_count.ticket_detail_text*]
  }
}
