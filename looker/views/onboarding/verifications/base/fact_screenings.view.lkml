view: fact_screenings {
  sql_table_name:
    -- if dev -- dev_analytics.onboarding.fact_screenings
    -- if prod -- analytics.onboarding.fact_screenings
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

  dimension: blocked_reason {
    type: string
    sql: ${TABLE}."BLOCKED_REASON" ;;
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

  dimension: response {
    type: string
    sql: ${TABLE}."RESPONSE" ;;
  }

  dimension: first_name {
    type: string
    sql: ${TABLE}."FIRST_NAME" ;;
  }

  dimension: last_name {
    type: string
    sql: ${TABLE}."LAST_NAME" ;;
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
    primary_key: yes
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

  dimension: admin_dash_link {
    type: string
    sql: 'https://admin.deel.network/users/'||${entity_id} ;;
    link: {
      label: "Admin Dash Link"
      url: "{{ value }}"
    }
  }

  dimension: confidence_score_dimension {
    type: number
    value_format: "0"
    sql: ${TABLE}."CONFIDENCE_SCORE_DIMENSION" ;;
  }

  dimension: days_to_create {
    type: number
    value_format: "0"
    sql: datediff('days', ${dim_profile.created_date}, ${created_date}) ;;
  }

  dimension: days_to_screen {
    type: number
    value_format: "0"
    sql: datediff('days', ${created_date}, ${screening_date}) ;;
  }

  measure: confidence_score_count {
    type: count
    # commented out because getting error with type count
    # sql: ${TABLE}."CONFIDENCE_SCORE_DIMENSION" ;;
  }

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  dimension: dynamic_timeframe_screening {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${screening_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${screening_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${screening_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${screening_quarter}
    END ;;
    description: "Dynamic timeframe allowing date agregation in filters - screening date."
  }

  dimension: dynamic_timeframe_created {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${created_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${created_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${created_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${created_quarter}
    END ;;
    description: "Dynamic timeframe allowing date agregation in filters - created date."
  }

  measure: count {
    type: count
    drill_fields: [details*]
  }

  measure: count_failed {
    type: count
    filters: [status: "failed"]
    drill_fields: [details*]
  }

  measure: count_verified {
    type: count
    filters: [status: "verified"]
    drill_fields: [details*]
  }

  measure: count_trusted {
    type: count
    filters: [status: "trusted"]
    drill_fields: [details*]
  }

  measure: count_suspected {
    type: count
    filters: [status: "suspected"]
    drill_fields: [details*]
  }

  measure: count_approved {
    type: count
    filters: [status: "approved"]
    drill_fields: [details*]
  }

  measure: count_passed {
    type: count
    filters: [status: "passed"]
    drill_fields: [details*]
  }

  measure: count_adverse_media {
    label: "Adverse Media #"
    group_label: "Screening Type"
    type: count
    filters: [type: "ADVERSE_MEDIA"]
    drill_fields: [details*]
  }

  measure: count_pep {
    label: "PEP #"
    group_label: "Screening Type"
    type: count
    filters: [type: "POLITICAL_EXPOSED_PERSON"]
    drill_fields: [details*]
  }

  measure: count_sanctions {
    label: "Sanctions #"
    group_label: "Screening Type"
    type: count
    filters: {
      field: type
      value: "veriff,customVerification"
    }
    drill_fields: [details*]
  }

  measure: pct_verified {
    type: number
    label: "% Verified"
    value_format: "0.0%"
    sql: div0(${count_verified},${count}) ;;
    drill_fields: [details*]
  }

  measure: pct_trusted {
    type: number
    label: "% Trusted"
    value_format: "0.0%"
    sql: div0(${count_trusted},${count}) ;;
    drill_fields: [details*]
  }

  measure: pct_suspected {
    type: number
    label: "% Suspected"
    value_format: "0.0%"
    sql: div0(${count_suspected},${count}) ;;
    drill_fields: [details*]
  }

  measure: pct_failed {
    type: number
    label: "% Failed"
    value_format: "0.0%"
    sql: div0(${count_failed},${count}) ;;
    drill_fields: [details*]
  }

  measure: pct_approved {
    type: number
    label: "% Approved"
    value_format: "0.0%"
    sql: div0(${count_approved},${count}) ;;
    drill_fields: [details*]
  }

  measure: pct_approved_verified {
    type: number
    label: "% Passed or Verified"
    value_format: "0.0%"
    sql: div0(${count_passed} + ${count_verified}, ${count}) ;;
    drill_fields: [details*]
  }

  measure: avg_days_to_screen {
    type: average
    sql: ${days_to_screen} ;;
    value_format: "0"
    drill_fields: [details*]
  }

  measure: median_days_to_screen {
    type: median
    sql: ${days_to_screen} ;;
    value_format: "0"
    drill_fields: [details*]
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

  set: details {
    fields: [screening_id, screening_date, entity_id, admin_dash_link, status]
  }
}
