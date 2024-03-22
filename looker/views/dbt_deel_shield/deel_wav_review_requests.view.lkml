view: deel_wav_review_requests {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_shield.deel_wav_review_requests
    -- if prod -- analytics.dbt_deel_shield.deel_wav_review_requests
    ;;

  set: details {
    fields: [
      wav_review_request_id,
      content_type,
      original_filename,
      uploader_type,
      reviewed_at_raw
    ]
  }

  dimension: comment {
    type: string
    sql: ${TABLE}."COMMENT" ;;
  }

  dimension: content_type {
    type: string
    sql: ${TABLE}."CONTENT_TYPE" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension_group: created_at {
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

  dimension: key {
    type: string
    sql: ${TABLE}."KEY" ;;
  }

  dimension: original_filename {
    type: string
    sql: ${TABLE}."ORIGINAL_FILENAME" ;;
  }

  dimension: review_result {
    type: string
    sql: ${TABLE}."REVIEW_RESULT" ;;
  }

  dimension_group: reviewed_at {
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
    sql: CAST(${TABLE}."REVIEWED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: reviewer_id {
    type: number
    sql: ${TABLE}."REVIEWER_ID" ;;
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

  dimension: uploader_id {
    type: number
    sql: ${TABLE}."UPLOADER_ID" ;;
  }

  dimension: uploader_type {
    type: string
    sql: ${TABLE}."UPLOADER_TYPE" ;;
  }

  dimension: wav_review_request_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."WAV_REVIEW_REQUEST_ID" ;;
  }

  measure: count_distinct_wav_requests {
    type: count
    drill_fields: [details*]
  }
}
