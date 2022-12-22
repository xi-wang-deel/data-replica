view: legalpad_visa_submissions {
  sql_table_name: "DBT_MOBILITY"."LEGALPAD_VISA_SUBMISSIONS"
    ;;

  dimension_group: case_approval {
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
    sql: ${TABLE}."CASE_APPROVAL_DATE" ;;
  }

  dimension_group: case_closed {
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
    sql: ${TABLE}.CAST(${TABLE}."CASE_CLOSED_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: case_create {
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
    sql: ${TABLE}.CAST(${TABLE}."CASE_CREATE_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: case_production_end {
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
    sql: ${TABLE}."CASE_PRODUCTION_END_DATE" ;;
  }

  dimension_group: case_production_start {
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
    sql: ${TABLE}."CASE_PRODUCTION_START_DATE" ;;
  }

  dimension: case_status {
    type: string
    sql: ${TABLE}."CASE_STATUS" ;;
  }

  dimension: case_subject {
    type: string
    sql: ${TABLE}."CASE_SUBJECT" ;;
  }

  dimension: case_type {
    type: string
    sql: ${TABLE}."CASE_TYPE" ;;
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
    sql: ${TABLE}.CAST(${TABLE}."CREATED_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: is_approved {
    type: yesno
    sql: ${TABLE}."IS_APPROVED" ;;
  }

  dimension: opportunity_id {
    type: string
    sql: ${TABLE}."OPPORTUNITY_ID" ;;
  }

  dimension: sf_case_id {
    type: string
    sql: ${TABLE}."SF_CASE_ID" ;;
  }

  dimension_group: sub {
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
    sql: ${TABLE}."SUB_DATE" ;;
  }

  dimension: sub_name {
    type: string
    sql: ${TABLE}."SUB_NAME" ;;
  }

  dimension: sub_result {
    type: string
    sql: ${TABLE}."SUB_RESULT" ;;
  }

  dimension_group: sub_result {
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
    sql: ${TABLE}."SUB_RESULT_DATE" ;;
  }

  dimension: sub_type {
    type: string
    sql: ${TABLE}."SUB_TYPE" ;;
  }

  dimension: submission_id {
    type: string
    primary_key: yes
    sql: ${TABLE}."SUBMISSION_ID" ;;
  }

  measure: count {
    type: count
    drill_fields: [sub_name]
  }

  measure: is_approval {
    type: sum
    sql: case when ${TABLE}."SUB_RESULT" = 'Approval' then 1 else 0 end;;
    drill_fields: [sub_name]
  }

  measure: is_denial {
    type: sum
    sql: case when ${TABLE}."SUB_RESULT" = 'Denial' then 1 else 0 end;;
    drill_fields: [sub_name]
  }


  measure: final_result_rate {
    type: number
    value_format_name: percent_2
    sql: ${is_approval} / ${count};;
    drill_fields: [sub_name, case_type, case_status, sub_result]
  }
}
