view: fact_profile_events {
  sql_table_name: "DBT_POSTGRES_RDS"."FACT_PROFILE_EVENTS"
    ;;

  dimension: actor_id {
    type: number
    sql: ${TABLE}."ACTOR_ID" ;;
  }

  dimension: actor_type {
    type: string
    sql: ${TABLE}."ACTOR_TYPE" ;;
  }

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
    sql: ${TABLE}.CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: payload {
    type: string
    sql: ${TABLE}."PAYLOAD" ;;
  }

  dimension: profile_event_id {
    type: number
    sql: ${TABLE}."PROFILE_EVENT_ID" ;;
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension_group: updated {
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
    sql: ${TABLE}.CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
