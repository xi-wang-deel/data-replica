view: deel_hr_activation {
  sql_table_name:
    -- if dev -- dev_analytics.rpt_deel_hr.deel_hr_activation
    -- if prod -- analytics.rpt_deel_hr.deel_hr_activation
    ;;

  dimension: company_size_segment {
    type: string
    group_label: "3) Org Data"
    sql: ${TABLE}."COMPANY_SIZE_SEGMENT" ;;
  }

  dimension: new_existing_client_flag {
    type: string
    group_label: "3) Org Data"
    description: "Existing if a client enabled Deel HR while already being a Deel client."
    sql: ${TABLE}."NEW_EXISTING_CLIENT_FLAG" ;;
  }

  dimension: current_active_workers {
    type: number
    group_label: "3) Org Data"
    description: "Number of current active workers in Deel HR for an org."
    sql: ${TABLE}."CURRENT_ACTIVE_WORKERS" ;;
  }

  dimension: days_between_enable_and_setup {
    type: number
    group_label: "3) Org Data"
    description: "Days between deel hr enablement and setup moment"
    sql: ${TABLE}."DAYS_BETWEEN_ENABLE_AND_SETUP" ;;
  }

  dimension_group: dhr_enabled {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."DHR_ENABLED_DATE" ;;
  }

  dimension_group: first_custom_field {
    group_label: "5) First time using feature dates"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."FIRST_CUSTOM_FIELD_DATE" ;;
  }

  dimension_group: aha_date {
    type: time
    group_label: "4) Moments"
    timeframes: [date, week, month]
    sql: ${TABLE}."AHA_DATE" ;;
  }

  dimension_group: first_time_off_policy {
    group_label: "5) First time using feature dates"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."FIRST_TIME_OFF_POLICY_DATE" ;;
  }

  dimension_group: first_time_off_policy_assigned {
    group_label: "5) First time using feature dates"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."FIRST_TIME_OFF_POLICY_ASSIGNED_DATE" ;;
  }

  dimension_group: first_time_off_request {
    group_label: "5) First time using feature dates"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."FIRST_TIME_OFF_REQUEST_DATE" ;;
  }

  dimension_group: first_workflow {
    group_label: "5) First time using feature dates"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."FIRST_WORKFLOW_DATE" ;;
  }

  dimension_group: first_mass_upload {
    group_label: "5) First time using feature dates"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."FIRST_MASS_UPLOAD_DATE" ;;
  }

  dimension: has_approved_timeoff_request {
    type: number
    group_label: "1) Feature usage"
    sql: ${TABLE}."HAS_APPROVED_TIMEOFF_REQUEST" ;;
  }

  dimension: has_created_timeoff_request {
    type: number
    group_label: "1) Feature usage"
    sql: ${TABLE}."HAS_CREATED_TIMEOFF_REQUEST" ;;
  }

  dimension: has_reached_org_chart_threshold {
    type: number
    group_label: "1) Feature usage"
    sql: ${TABLE}."HAS_REACHED_ORG_CHART_THRESHOLD" ;;
  }

  dimension: has_timeoff_policy {
    type: number
    group_label: "1) Feature usage"
    sql: ${TABLE}."HAS_TIMEOFF_POLICY" ;;
  }

  dimension: has_used_custom_fields {
    type: number
    group_label: "1) Feature usage"
    sql: ${TABLE}."HAS_USED_CUSTOM_FIELDS" ;;
  }

  dimension: has_used_workflow {
    type: number
    group_label: "1) Feature usage"
    sql: ${TABLE}."HAS_USED_WORKFLOW" ;;
  }

  dimension: has_used_mass_upload {
    type: number
    group_label: "1) Feature usage"
    sql: ${TABLE}."HAS_USED_MASS_UPLOAD" ;;
  }

  dimension: count_features_used {
    type: number
    group_label: "1) Feature usage"
    sql: ${TABLE}."COUNT_FEATURES_USED" ;;
  }

  dimension: is_all_workforce_in_deel {
    type: string
    group_label: "3) Org Data"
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
    group_label: "3) Org Data"
    description: "Lower bound of worker count range (ex. 1-50 would be 1)"
    hidden: yes
    sql: ${TABLE}."LOWER_BOUND_WORKERS" ;;
  }

  dimension_group: org_chart_threshold_reached {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."ORG_CHART_THRESHOLD_REACHED_DATE" ;;
  }

  dimension: organization_id {
    type: number
    primary_key: yes
    group_label: "3) Org Data"
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: relationships_to_active_ratio_on_threshold_reached_date {
    type: number
    group_label: "3) Org Data"
    description: "Date on which the org chart relationships to active workers ratio of 0.85 was reached"
    sql: ${TABLE}."RELATIONSHIPS_TO_ACTIVE_RATIO_ON_THRESHOLD_REACHED_DATE" ;;
  }

  dimension: count_feature_actions_performed_last_28d {
    type: number
    group_label: "1) Feature usage"
    description: "Number of feature actions the org performed in the last 4 weeks."
    sql: ${TABLE}."COUNT_FEATURE_ACTIONS_PERFORMED_LAST_28D" ;;
  }

  dimension_group: setup_date {
    type: time
    timeframes: [date, week, month]
    group_label: "4) Moments"
    convert_tz: no
    datatype: date
    description: "Date on which setup moment was reached"
    sql: ${TABLE}."SETUP_DATE" ;;
  }

  dimension_group: habit_date {
    type: time
    timeframes: [date, week, month]
    group_label: "4) Moments"
    convert_tz: no
    datatype: date
    description: "Date on which habit moment was reached"
    sql: ${TABLE}."HABIT_DATE" ;;
  }

  dimension: upper_bound_workers {
    type: number
    group_label: "3) Org Data"
    description: "Upper bound of worker count range (ex. 1-50 would be 50)"
    hidden: yes
    sql: ${TABLE}."UPPER_BOUND_WORKERS" ;;
  }

  dimension: worker_diff_on_setup_date {
    type: number
    group_label: "3) Org Data"
    hidden: yes
    sql: ${TABLE}."WORKER_DIFF_ON_SETUP_DATE" ;;
  }

  dimension: worker_diff_on_termination_date {
    type: number
    group_label: "3) Org Data"
    hidden: yes
    sql: ${TABLE}."WORKER_DIFF_ON_TERMINATION_DATE" ;;
  }

  measure: count {
    group_label: "Counts"
    type: count
  }

}
