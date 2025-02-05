view: dim_hris_job_requests {
  sql_table_name:
  -- if dev -- dev_analytics.deel_hr.dim_hris_job_requests
  -- if prod -- analytics.deel_hr.dim_hris_job_requests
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

  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: is_first_organization_job_request {
    type: yesno
    sql: ${TABLE}."IS_FIRST_ORGANIZATION_JOB_REQUEST" ;;
    description: "Indicates whether this is the first job request for the organization."
  }

  dimension: job_request_id {
    type: string
    sql: ${TABLE}."JOB_REQUEST_ID" ;;
    primary_key: yes
    description: "PK of the table. Unique identifier of the job request."
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
    description: "The name of the job request."
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
    description: "Organization ID."
  }

  dimension: requester_hris_profile_id {
    type: number
    sql: ${TABLE}."REQUESTER_HRIS_PROFILE_ID" ;;
    description: "HRIS profile of the person who creates the request."
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
    description: "The current status of the job request."
  }

  dimension_group: submission {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."SUBMISSION_DATE" AS TIMESTAMP_NTZ) ;;
    description: "Date on which the request is submitted."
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
