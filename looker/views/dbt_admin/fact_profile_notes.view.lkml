view: fact_profile_notes {
  sql_table_name: "DBT_ADMIN"."FACT_PROFILE_NOTES"
    ;;
  drill_fields: [id]

  dimension: id {
    primary_key: yes
    type: number
    sql: ${TABLE}."ID" ;;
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: ex_reason {
    type: string
    sql: ${TABLE}."EX_REASON" ;;
  }

  dimension_group: ex_required_action {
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
    sql: ${TABLE}."EX_REQUIRED_ACTION_DATE" ;;
  }

  dimension: ex_tag {
    type: string
    sql: ${TABLE}."EX_TAG" ;;
  }

  dimension_group: modified {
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
    sql: ${TABLE}."MODIFIED_AT" ;;
  }

  dimension: note_text {
    type: string
    sql: ${TABLE}."NOTE_TEXT" ;;
  }

  dimension: profile_id {
    type: number
    value_format_name: id
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: reporter_id {
    type: string
    sql: ${TABLE}."REPORTER_ID" ;;
  }

  dimension: ex_rank {
    type: number
    sql: ${TABLE}."EX_RANK" ;;
  }

  measure: count {
    type: count
    drill_fields: [id, profile_id, reporter_id, created_time, modified_time, note_text]
  }

  measure: count_ex_onhold {
    type: count_distinct
    sql: ${profile_id} ;;
    filters: [ex_tag: "ex_onhold"]
    drill_fields: [id, profile_id, reporter_id, created_time, modified_time, note_text]
  }
}
