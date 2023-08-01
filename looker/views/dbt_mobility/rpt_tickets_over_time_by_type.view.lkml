view: mobility_tickets_over_time_by_type {
  sql_table_name: "DBT_MOBILITY"."RPT_TICKETS_OVER_TIME_BY_TYPE"
    ;;

  dimension: id {
    type: string
    sql: ${TABLE}."ID" ;;
  }

  dimension_group: created {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    datatype: date
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension_group: closed {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."CLOSE_DATE" ;;
  }

  dimension: unique_key {
    type: string
    primary_key: yes
    hidden: yes
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension: process {
    type: string
    sql: ${TABLE}."PROCESS" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  measure: count {
    type: count
    drill_fields: [id]
  }
}
