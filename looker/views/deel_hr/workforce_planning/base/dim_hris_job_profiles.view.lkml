view: dim_hris_job_profiles {
  sql_table_name:
  -- if dev -- dev_analytics.deel_hr.dim_hris_job_profiles
  -- if prod -- analytics.deel_hr.dim_hris_job_profiles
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

  dimension: cost_range_currency {
    type: string
    description: "Currency of the salary band"
    sql: ${TABLE}."COST_RANGE_CURRENCY" ;;
  }
  dimension: cost_range_lower_bound {
    type: string
    description: "Lower bound of the salary band"
    sql: ${TABLE}."COST_RANGE_LOWER_BOUND" ;;
  }
  dimension: cost_range_upper_bound {
    type: string
    description: "Upper bound of the salary band"
    sql: ${TABLE}."COST_RANGE_UPPER_BOUND" ;;
  }
  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: hris_job_family_id {
    type: string
    description: "FK to HRIS job families"
    sql: ${TABLE}."HRIS_JOB_FAMILY_ID" ;;
  }
  dimension: job_description {
    type: string
    description: "Job description"
    sql: ${TABLE}."JOB_DESCRIPTION" ;;
  }
  dimension: job_profile_id {
    type: string
    description: "PK of the table"
    primary_key: yes
    sql: ${TABLE}."JOB_PROFILE_ID" ;;
  }
  dimension: job_title {
    type: string
    description: "Job title"
    sql: ${TABLE}."JOB_TITLE" ;;
  }
  dimension: organization_id {
    type: number
    description: "Organization id"
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  dimension: role_code {
    type: string
    description: "Code of the role"
    sql: ${TABLE}."ROLE_CODE" ;;
  }
  dimension: seniority {
    type: number
    description: "Job seniority"
    sql: ${TABLE}."SENIORITY" ;;
  }
  dimension_group: updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  measure: count {
    type: count
  }
}
