view: dim_hris_job_positions {
  sql_table_name:
  -- if dev -- dev_analytics.deel_hr.dim_hris_job_positions
  -- if prod -- analytics.deel_hr.dim_hris_job_positions
  ;;

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  dimension: dynamic_timeframe_created_at {
    type: string
    sql:
          CASE
          WHEN {% parameter timeframe_picker %} = 'Date' THEN ${created_date}
          WHEN {% parameter timeframe_picker %} = 'Week' THEN ${created_week}
          WHEN {% parameter timeframe_picker %} = 'Month' THEN ${created_month}
          WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${created_quarter}
          END ;;
  }

  dimension: dynamic_timeframe_updated_at {
    type: string
    sql:
          CASE
          WHEN {% parameter timeframe_picker %} = 'Date' THEN ${updated_date}
          WHEN {% parameter timeframe_picker %} = 'Week' THEN ${updated_week}
          WHEN {% parameter timeframe_picker %} = 'Month' THEN ${updated_month}
          WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${updated_quarter}
          END ;;
  }

  dimension: job_position_id {
    type: string
    description: "Primary key of the job positions table."
    primary_key: yes
    sql: ${TABLE}."JOB_POSITION_ID" ;;
  }

  dimension: hris_job_request_id {
    type: string
    description: "Foreign key referencing HRIS job requests."
    sql: ${TABLE}."HRIS_JOB_REQUEST_ID" ;;
  }

  dimension: hris_job_profile_id {
    type: string
    description: "Foreign key referencing HRIS job profiles."
    sql: ${TABLE}."HRIS_JOB_PROFILE_ID" ;;
  }

  dimension: organization_id {
    type: number
    description: "Unique identifier for the organization."
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: seniority_id {
    type: string
    description: "Identifier for the seniority level."
    sql: ${TABLE}."SENIORITY_ID" ;;
  }

  dimension: job_title_id {
    type: string
    description: "Foreign key referencing job titles."
    sql: ${TABLE}."JOB_TITLE_ID" ;;
  }

  dimension: approval_request_id {
    type: number
    description: "Foreign key referencing approval requests."
    sql: ${TABLE}."APPROVAL_REQUEST_ID" ;;
  }

  dimension: cost_range_upper_bound {
    type: string
    description: "Upper bound of the salary band."
    sql: ${TABLE}."COST_RANGE_UPPER_BOUND" ;;
  }

  dimension: cost_range_currency {
    type: string
    description: "Currency of the salary band."
    sql: ${TABLE}."COST_RANGE_CURRENCY" ;;
  }

  dimension: status {
    type: string
    description: "Current status of the job position."
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: cost_range_lower_bound {
    type: string
    description: "Lower bound of the salary band."
    sql: ${TABLE}."COST_RANGE_LOWER_BOUND" ;;
  }

  dimension: priority {
    type: string
    description: "Priority level of the job position."
    sql: ${TABLE}."PRIORITY" ;;
  }

  dimension: reason {
    type: string
    description: "Reason for the job position."
    sql: ${TABLE}."REASON" ;;
  }

  dimension: role_code {
    type: string
    description: "Code representing the role."
    sql: ${TABLE}."ROLE_CODE" ;;
  }

  dimension: is_sensitive {
    type: yesno
    description: "Indicates if the position is sensitive."
    sql: ${TABLE}."IS_SENSITIVE" ;;
  }

  dimension: is_first_organization_job_position {
    type: yesno
    description: "Indicates if this is the first job position in the organization."
    sql: ${TABLE}."IS_FIRST_ORGANIZATION_JOB_POSITION" ;;
  }

  dimension_group: updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    description: "Timestamp when the job position was last updated."
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    description: "Timestamp when the job position was created."
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: start {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    description: "Start date of the job position."
    sql: CAST(${TABLE}."START_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: employment_type {
    type: string
    description: "Employment type of the job position."
    sql: ${TABLE}."EMPLOYMENT_TYPE" ;;
  }

  dimension: has_active_ats_integration {
    type: yesno
    description: "True if the Job Position has at least 1 active integration with any ATS."
    sql: ${TABLE}."HAS_ACTIVE_ATS_INTEGRATION" ;;
  }

  measure: count {
    type: count
    description: "Total count of job positions."
  }
}
