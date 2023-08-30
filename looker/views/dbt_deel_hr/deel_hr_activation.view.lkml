view: deel_hr_activation {
  sql_table_name: "DBT_DEEL_HR"."DEEL_HR_ACTIVATION" ;;

  dimension: company_size_segment {
    type: string
    sql: ${TABLE}."COMPANY_SIZE_SEGMENT" ;;
  }

  dimension: new_existing_client_flag {
    type: string
    sql: ${TABLE}."NEW_EXISTING_CLIENT_FLAG" ;;
  }

  dimension: current_active_workers {
    type: number
    sql: ${TABLE}."CURRENT_ACTIVE_WORKERS" ;;
  }

  dimension: days_between_enable_and_setup {
    type: number
    sql: ${TABLE}."DAYS_BETWEEN_ENABLE_AND_SETUP" ;;
  }

  dimension_group: dhr_enabled {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."DHR_ENABLED_DATE" ;;
  }

  dimension_group: first_custom_field {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."FIRST_CUSTOM_FIELD_DATE" ;;
  }

  dimension_group: first_time_off_approval {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."FIRST_TIME_OFF_APPROVAL_DATE" ;;
  }

  dimension_group: first_time_off_policy {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."FIRST_TIME_OFF_POLICY_DATE" ;;
  }

  dimension_group: first_time_off_request {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."FIRST_TIME_OFF_REQUEST_DATE" ;;
  }

  dimension_group: first_workflow {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."FIRST_WORKFLOW_DATE" ;;
  }

  dimension_group: first_mass_upload {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."FIRST_MASS_UPLOAD_DATE" ;;
  }

  dimension: has_approved_timeoff_request {
    type: number
    sql: ${TABLE}."HAS_APPROVED_TIMEOFF_REQUEST" ;;
  }

  dimension: has_created_timeoff_request {
    type: number
    sql: ${TABLE}."HAS_CREATED_TIMEOFF_REQUEST" ;;
  }

  dimension: has_reached_org_chart_threshold {
    type: number
    sql: ${TABLE}."HAS_REACHED_ORG_CHART_THRESHOLD" ;;
  }

  dimension: has_timeoff_policy {
    type: number
    sql: ${TABLE}."HAS_TIMEOFF_POLICY" ;;
  }

  dimension: has_used_custom_fields {
    type: number
    sql: ${TABLE}."HAS_USED_CUSTOM_FIELDS" ;;
  }

  dimension: has_used_workflow {
    type: number
    sql: ${TABLE}."HAS_USED_WORKFLOW" ;;
  }

  dimension: has_used_mass_upload {
    type: number
    sql: ${TABLE}."HAS_USED_MASS_UPLOAD" ;;
  }

  dimension: count_features_used {
    type: number
    sql: ${TABLE}."COUNT_FEATURES_USED" ;;
  }

  dimension: is_all_workforce_in_deel {
    type: string
    sql: ${TABLE}."IS_ALL_WORKFORCE_IN_DEEL" ;;
  }

  dimension_group: largest_termination {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."LARGEST_TERMINATION_DATE" ;;
  }

  dimension: lower_bound_workers {
    type: number
    sql: ${TABLE}."LOWER_BOUND_WORKERS" ;;
  }

  dimension_group: org_chart_threshold_reached {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."ORG_CHART_THRESHOLD_REACHED_DATE" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: relationships_to_active_ratio_on_threshold_reached_date {
    type: number
    sql: ${TABLE}."RELATIONSHIPS_TO_ACTIVE_RATIO_ON_THRESHOLD_REACHED_DATE" ;;
  }

  dimension_group: setup_date {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."SETUP_DATE" ;;
  }

  dimension: upper_bound_workers {
    type: number
    sql: ${TABLE}."UPPER_BOUND_WORKERS" ;;
  }

  dimension: worker_diff_on_setup_date {
    type: number
    sql: ${TABLE}."WORKER_DIFF_ON_SETUP_DATE" ;;
  }

  dimension: worker_diff_on_termination_date {
    type: number
    sql: ${TABLE}."WORKER_DIFF_ON_TERMINATION_DATE" ;;
  }

  measure: count {
    type: count
  }
}

