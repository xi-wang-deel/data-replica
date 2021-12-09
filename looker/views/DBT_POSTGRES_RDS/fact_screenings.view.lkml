view: fact_screenings {
  sql_table_name: "DBT_POSTGRES_RDS"."FACT_SCREENINGS"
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: entity_id {
    type: number
    sql: ${TABLE}."ENTITY_ID" ;;
  }

  dimension: entity_type {
    type: string
    sql: ${TABLE}."ENTITY_TYPE" ;;
  }

  dimension_group: expired {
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
    sql: CAST(${TABLE}."EXPIRED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: is_manual_update {
    type: yesno
    sql: ${TABLE}."IS_MANUAL_UPDATE" ;;
  }

  dimension: parameters {
    type: string
    sql: ${TABLE}."PARAMETERS" ;;
  }

  dimension: response {
    type: string
    sql: ${TABLE}."RESPONSE" ;;
  }

  dimension_group: screening {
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
    sql: CAST(${TABLE}."SCREENING_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: screening_id {
    type: number
    sql: ${TABLE}."SCREENING_ID" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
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
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: updated_by_user_id {
    type: number
    sql: ${TABLE}."UPDATED_BY_USER_ID" ;;
  }

  dimension: screening_date_category {
    type: string
    sql: ${TABLE}."SCREENING_DATE_CATEGORY" ;;
  }

  measure: count {
    type: count
    drill_fields: [screening_id, status, type]
  }

  measure: median_time_to_screening_hours {
    type: median
    label: "In hours"
    group_label: "Median time to screening"
    sql: datediff(hour, ${created_raw}, ${updated_raw}) ;;
    drill_fields: [screening_id, status, type]
  }

  measure: avg_time_to_screening_hours {
    type: average
    label: "In hours"
    value_format: "0.00"
    group_label: "Average time to screening"
    sql: datediff(hour, ${created_raw}, ${updated_raw}) ;;
    drill_fields: [screening_id, status, type]
  }
}
