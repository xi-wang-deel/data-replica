view: fact_edd2_screenings {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_postgres_rds.fact_edd2_screenings
    -- if prod -- analytics.dbt_postgres_rds.fact_edd2_screenings
    ;;

  dimension: additional_file_id {
    type: number
    sql: ${TABLE}."ADDITIONAL_FILE_ID" ;;
  }

  dimension: bank_account_file_id {
    type: number
    sql: ${TABLE}."BANK_ACCOUNT_FILE_ID" ;;
  }

  dimension: certificate_of_good_standing_file_id {
    type: number
    sql: ${TABLE}."CERTIFICATE_OF_GOOD_STANDING_FILE_ID" ;;
  }

  dimension: client_contractor_relationship {
    type: string
    sql: ${TABLE}."CLIENT_CONTRACTOR_RELATIONSHIP" ;;
  }

  dimension: comment {
    type: string
    sql: ${TABLE}."COMMENT" ;;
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

  dimension: full_name {
    type: string
    sql: ${TABLE}."FULL_NAME" ;;
  }

  dimension: governmentid_file_id {
    type: number
    sql: ${TABLE}."GOVERNMENTID_FILE_ID" ;;
  }

  dimension: incorporation_document_file_id {
    type: number
    sql: ${TABLE}."INCORPORATION_DOCUMENT_FILE_ID" ;;
  }

  dimension: is_active {
    type: yesno
    sql: ${TABLE}."IS_ACTIVE" ;;
  }

  dimension: linkedin_url {
    type: string
    sql: ${TABLE}."LINKEDIN_URL" ;;
  }

  dimension: operation_type {
    type: string
    sql: ${TABLE}."OPERATION_TYPE" ;;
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

  dimension: tinorein_file_id {
    type: number
    sql: ${TABLE}."TINOREIN_FILE_ID" ;;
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

  dimension: website_url {
    type: string
    sql: ${TABLE}."WEBSITE_URL" ;;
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

  measure: pct_approved {
    type: number
    label: "% Approved"
    sql: ${count_approved}/${count} ;;
    drill_fields: [details*]
  }

  measure: pct_awaiting_review {
    type: number
    label: "% Awaiting Review"
    sql: ${count_awaiting_review}/${count} ;;
    drill_fields: [details*]
  }

  measure: pct_failed {
    type: number
    label: "% Failed"
    sql: ${count_failed}/${count} ;;
    drill_fields: [details*]
  }

  measure: avg_resolution_time {
    type: average
    label: "AVG resolution time"
    sql: case when ${status} in ('approved','failed', 'rejected') then datediff(minute, ${created_time},${updated_time})/60 end ;;
    drill_fields: [details*]
  }

  measure: pct_finished {
    type: number
    label: "% Finished (approved + failed)"
    sql: ${pct_approved} + ${pct_failed} ;;
    drill_fields: [details*]
  }

  set: details {
    fields: [screening_id, created_date, profile_id, admin_dash_link, status]
  }
}
