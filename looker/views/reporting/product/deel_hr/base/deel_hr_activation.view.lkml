view: deel_hr_activation {
  sql_table_name:
    -- if dev -- dev_analytics.deel_hr.deel_hr_activation
    -- if prod -- analytics.deel_hr.deel_hr_activation
    ;;

  dimension: company_size_segment {
    type: string
    group_label: "3) Org Data"
    sql: ${TABLE}."COMPANY_SIZE_SEGMENT" ;;
  }

  dimension: current_active_workers {
    type: number
    group_label: "3) Org Data"
    description: "Number of current active workers in Deel HR for an org."
    sql: ${TABLE}."CURRENT_ACTIVE_WORKERS" ;;
  }

  dimension: days_between_creation_and_setup {
    type: number
    group_label: "3) Org Data"
    description: "Days between org creation and setup moment"
    sql: ${TABLE}."DAYS_BETWEEN_CREATION_AND_SETUP" ;;
  }

  dimension_group: dhr_enabled {
    type: time
    description: "Date of the last time Deel HR was enabled for the organization"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."DHR_LAST_ENABLED_DATE" ;;
  }

  dimension_group: org_creation {
    type: time
    description: "Date of organization creation"
    timeframes: [date, week, month, quarter, year]
    sql: ${TABLE}."ORG_CREATION_DATE" ;;
  }

  dimension: first_custom_field_date {
    group_label: "5) First time using feature dates"
    type: date
    sql: ${TABLE}."FIRST_CUSTOM_FIELD_DATE" ;;
  }

  dimension_group: aha_date {
    type: time
    group_label: "4) Moments"
    timeframes: [date, week, month]
    sql: ${TABLE}."AHA_DATE" ;;
  }

  dimension: first_time_off_policy_date {
    group_label: "5) First time using feature dates"
    type: date
    sql: ${TABLE}."FIRST_TIME_OFF_POLICY_DATE" ;;
  }

  dimension: first_time_off_policy_assigned_date {
    group_label: "5) First time using feature dates"
    type: date
    sql: ${TABLE}."FIRST_TIME_OFF_POLICY_ASSIGNED_DATE" ;;
  }

  dimension: first_time_off_request_date {
    group_label: "5) First time using feature dates"
    type: date
    sql: ${TABLE}."FIRST_TIME_OFF_REQUEST_DATE" ;;
  }

  dimension: first_workflow_date {
    group_label: "5) First time using feature dates"
    type: date
    sql: ${TABLE}."FIRST_WORKFLOW_DATE" ;;
  }

  dimension: first_mass_upload_date {
    group_label: "5) First time using feature dates"
    type: date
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

  dimension: largest_termination_date {
    type: date
    convert_tz: no
    sql: ${TABLE}."LARGEST_TERMINATION_DATE" ;;
  }

  dimension: lower_bound_workers {
    type: number
    group_label: "3) Org Data"
    description: "Lower bound of worker count range (ex. 1-50 would be 1)"
    hidden: yes
    sql: ${TABLE}."LOWER_BOUND_WORKERS" ;;
  }

  dimension: org_chart_threshold_reached_date {
    type: date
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

  dimension: sum_habit_features_adopted_30d {
    type: number
    group_label: "1) Feature usage"
    description: "Number of defined Habit features that are considered adopted by the org in the last 30 days"
    sql: ${TABLE}."SUM_HABIT_FEATURES_ADOPTED_30D" ;;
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

  dimension: has_hris_obm {
    type: yesno
    group_label: "3) Org Data"
    description: "Whether the org has a CSM assigned"
    sql: ${TABLE}."HAS_HRIS_OBM" ;;
  }
  dimension: has_csm {
    type: yesno
    group_label: "3) Org Data"
    description: "Whether the org had an OBM assigned for HRIS onboarding"
    sql: ${TABLE}."HAS_CSM" ;;
  }
  dimension: has_reached_setup_moment {
    type: yesno
    group_label: "4) Moments"
    description: "Whether the org ever reached Setup Moment"
    sql: ${TABLE}."HAS_REACHED_SETUP_MOMENT" ;;
  }
  dimension: has_reached_aha_moment {
    type: yesno
    group_label: "4) Moments"
    description: "Whether the org ever reached Aha Moment"
    sql: ${TABLE}."HAS_REACHED_AHA_MOMENT" ;;
  }
  dimension: has_reached_habit_moment {
    type: yesno
    group_label: "4) Moments"
    description: "Whether the org ever reached Habit Moment"
    sql: ${TABLE}."HAS_REACHED_HABIT_MOMENT" ;;
  }

  dimension: current_total_workforce {
    type: number
    group_label: "3) Org Data"
    sql: ${TABLE}."CURRENT_TOTAL_WORKFORCE" ;;
  }

  dimension: percentage_workers_on_deel {
    type: number
    group_label: "3) Org Data"
    description: "Current active workers on deel / current total_workforce"
    sql: ${TABLE}."PERCENTAGE_WORKERS_ON_DEEL" ;;
  }

  dimension: current_workforce_source {
    type: string
    group_label: "3) Org Data"
    description: "The source of the total workforce information (e.g. cognism, user inputed data)"
    sql: ${TABLE}."CURRENT_WORKFORCE_SOURCE" ;;
  }

  dimension: setup_reached_reason {
    type: string
    group_label: "4) Moments"
    description: "The cause of the Setup moment achievement"
    sql: ${TABLE}."SETUP_REACHED_REASON" ;;
  }

  dimension: workforce_source_on_setup_date {
    type: string
    group_label: "4) Moments"
    description: "Workforce source on the date the company reached Setup moment"
    sql: ${TABLE}."WORKFORCE_SOURCE_ON_SETUP_DATE" ;;
  }

  dimension: is_percentage_workers_on_deel_above_threshold {
    type: yesno
    group_label: "4) Moments"
    description: "Whether the active workers are >=80% of the workforce (for SMBs) or >=100% of the workforce (other segments)"
    sql: ${TABLE}."IS_PERCENTAGE_WORKERS_ON_DEEL_ABOVE_THRESHOLD" ;;
  }

  dimension: is_num_habit_features_used_above_threshold {
    type: yesno
    group_label: "4) Moments"
    description: "Whether the organization has used/adopted enough Habit features in last 30 days to qualify for Habit moment."
    sql: ${TABLE}."IS_NUM_HABIT_FEATURES_USED_ABOVE_THRESHOLD" ;;
  }

  dimension: has_used_hris_integration_l90d {
    type: yesno
    group_label: "3) Org Data"
    description: "Whether the organization has used any HRIS integration in the previous 90 days."
    sql: ${TABLE}."HAS_USED_HRIS_INTEGRATION_L90D" ;;
  }

  dimension: has_gp_or_hris_active_workers {
    type: yesno
    group_label: "3) Org Data"
    description: "Whether the organization currently has any active GP or HRIS workers."
    sql: ${TABLE}."HAS_GP_OR_HRIS_ACTIVE_WORKERS" ;;
  }

  measure: count {
    group_label: "Counts"
    type: count
  }

}
