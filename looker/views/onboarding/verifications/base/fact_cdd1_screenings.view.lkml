view: fact_cdd1_screenings {
  sql_table_name:
    -- if dev -- dev_analytics.onboarding.fact_cdd1_screenings
    -- if prod -- analytics.onboarding.fact_cdd1_screenings
    ;;

  dimension: comment {
    type: string
    sql: ${TABLE}."COMMENT" ;;
  }

  dimension: company_linkedin_url {
    type: string
    sql: ${TABLE}."COMPANY_LINKEDIN_URL" ;;
  }

  dimension: company_website_url {
    type: string
    sql: ${TABLE}."COMPANY_WEBSITE_URL" ;;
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

  dimension: creator_id {
    type: number
    sql: ${TABLE}."CREATOR_ID" ;;
  }

  dimension: rejected_by_id {
    type: number
    sql: ${TABLE}."REJECTED_BY_ID" ;;
  }

  dimension: personal_linkedin_url {
    type: string
    sql: ${TABLE}."PERSONAL_LINKEDIN_URL" ;;
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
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

  dimension: reviewer_team_name {
    type: string
    sql: ${TABLE}."REVIEWER_TEAM_NAME" ;;
  }

  dimension: reviewer_email {
    type: string
    sql: ${TABLE}."REVIEWER_EMAIL" ;;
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


  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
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

  dimension: admin_dash_link {
    type: string
    sql: 'https://admin.deel.network/users/'||${profile_id} ;;
    link: {
      label: "Admin Dash Link"
      url: "{{ value }}"
    }
  }

  dimension: screening_number_per_organization {
    type: number
    sql: ${TABLE}."SCREENING_NUMBER_PER_ORGANIZATION" ;;
  }

  dimension_group: date_of_screening {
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
    sql: CAST(${TABLE}."DATE_OF_SCREENING" AS TIMESTAMP_NTZ) ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }



##### MEASURES #####



  measure: count {
    type: count
    drill_fields: [details*]
  }

  measure: count_approved {
    type: count
    filters: [status: "approved"]
    drill_fields: [details*]
  }

  measure: count_awaiting_review {
    type: count
    filters: [status: "awaiting_review, pending_review"]
    drill_fields: [details*]
  }

  measure: count_failed {
    type: count
    filters: [status: "failed, rejected"]
    drill_fields: [details*]
  }

  measure: count_approved_organizations {
    type: count_distinct
    filters: [status: "approved"]
    sql: ${organization_id} ;;
    drill_fields: [details*]
  }

  measure: count_rejected_organizations {
    type: count_distinct
    filters: [status: "failed, rejected"]
    sql: ${organization_id} ;;
    drill_fields: [details*]
  }

  measure: pct_approved {
    type: number
    label: "% Approved"
    value_format: "0.0%"
    sql: ${count_approved}/${count} ;;
    drill_fields: [details*]
  }

  measure: pct_awaiting_review {
    type: number
    label: "% Awaiting Review"
    value_format: "0.0%"
    sql: ${count_awaiting_review}/${count} ;;
    drill_fields: [details*]
  }

  measure: pct_failed {
    type: number
    label: "% Failed"
    value_format: "0.0%"
    sql: ${count_failed}/${count} ;;
    drill_fields: [details*]
  }

  measure: avg_resolution_time {
    type: average
    label: "AVG resolution time"
    sql: case when ${status} in ('approved','failed','rejected') then datediff(minute, ${created_time},${updated_time})/60 end ;;
    drill_fields: [details*]
  }

  measure: pct_finished {
    type: number
    label: "% Finished (approved + failed)"
    value_format: "0.0%"
    sql: ${pct_approved} + ${pct_failed} ;;
    drill_fields: [details*]
  }

  set: details {
    fields: [screening_id, created_date, profile_id, admin_dash_link, status]
  }

  measure: count_distinct_organizations {
    type: count_distinct
    label: "Count Distinct Organizations"
    sql: ${organization_id} ;;
    drill_fields: [details*]
  }
}
