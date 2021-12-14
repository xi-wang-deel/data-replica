view: fact_poa_verifications {
  sql_table_name: "DBT_POSTGRES_RDS"."FACT_POA_VERIFICATIONS"
    ;;

  dimension: billing_address {
    type: string
    sql: ${TABLE}."BILLING_ADDRESS" ;;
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

  dimension: personal_info {
    type: string
    sql: ${TABLE}."PERSONAL_INFO" ;;
  }

  dimension: poa_verification_id {
    type: number
    sql: ${TABLE}."POA_VERIFICATION_ID" ;;
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: rejection_reason {
    type: string
    sql: ${TABLE}."REJECTION_REASON" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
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

  dimension: created_date_category {
    type: string
    sql: ${TABLE}."CREATED_DATE_CATEGORY" ;;
  }

  measure: count {
    type: count
    drill_fields: [poa_verification_id, profile_id, status]
  }

  measure: median_time_to_decision_hours {
    type: median
    label: "In hours"
    group_label: "Median time to decision"
    sql: datediff(hour, ${created_raw}, ${updated_raw}) ;;
    drill_fields: [poa_verification_id, profile_id, status]
  }

  measure: average_time_to_decision_hours {
    type: average
    label: "In hours"
    value_format: "0.00"
    group_label: "Average time to decision"
    sql: datediff(hour, ${created_raw}, ${updated_raw}) ;;
    drill_fields: [poa_verification_id, profile_id, status]
  }

  measure: count_distinct {
    type: count_distinct
    drill_fields: [poa_verification_id, profile_id, status]
  }

  measure: max_updated_date {
    type: date
    sql: MAX(${updated_raw}) ;;
    drill_fields: [poa_verification_id, profile_id, status]
    convert_tz: no
  }
}
