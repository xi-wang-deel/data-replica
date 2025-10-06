view: eor_redline_requests {
  sql_table_name:
    -- if dev -- dev_analytics.eor.eor_redline_requests
    -- if prod -- analytics.eor.eor_redline_requests
    ;;

  dimension_group: cancellation {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."CANCELLATION_AT" ;;
  }
  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."CREATED_AT" ;;
  }
  dimension: creator_profile_id {
    type: number
    sql: ${TABLE}."CREATOR_PROFILE_ID" ;;
  }
  dimension: current_step {
    type: string
    sql: ${TABLE}."CURRENT_STEP" ;;
  }
  dimension: custom_redline_request_reason_type {
    type: string
    sql: ${TABLE}."CUSTOM_REDLINE_REQUEST_REASON_TYPE" ;;
  }
  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
  }
  dimension: is_advanced {
    type: yesno
    sql: ${TABLE}."IS_ADVANCED" ;;
  }
  dimension: is_applied_to_all_eor_employees {
    type: yesno
    sql: ${TABLE}."IS_APPLIED_TO_ALL_EOR_EMPLOYEES" ;;
  }
  dimension: is_confirmed_completed {
    type: yesno
    sql: ${TABLE}."IS_CONFIRMED_COMPLETED" ;;
  }
  dimension: is_enabled {
    type: yesno
    sql: ${TABLE}."IS_ENABLED" ;;
  }
  dimension: jira_issue_id {
    type: string
    sql: ${TABLE}."JIRA_ISSUE_ID" ;;
  }
  dimension: redline_request_id {
    type: string
    sql: ${TABLE}."REDLINE_REQUEST_ID" ;;
  }
  dimension: redline_request_item_id {
    type: string
    primary_key: yes
    sql: ${TABLE}."REDLINE_REQUEST_ITEM_ID" ;;
  }
  dimension: redline_request_item_settings_id {
    type: string
    sql: ${TABLE}."REDLINE_REQUEST_ITEM_SETTINGS_ID" ;;
  }
  dimension: redline_request_item_status {
    type: string
    sql: ${TABLE}."REDLINE_REQUEST_ITEM_STATUS" ;;
  }
  dimension: redline_request_reason_type {
    type: string
    sql: ${TABLE}."REDLINE_REQUEST_REASON_TYPE" ;;
  }
  dimension: redline_request_status {
    type: string
    sql: ${TABLE}."REDLINE_REQUEST_STATUS" ;;
  }
  dimension: redline_request_type {
    type: string
    sql: ${TABLE}."REDLINE_REQUEST_TYPE" ;;
  }
  dimension: redline_request_consolidated_type {
    type: string
    sql: ${TABLE}."REDLINE_REQUEST_CONSOLIDATED_TYPE" ;;
  }
  dimension: redline_request_status_on_admin_platform {
    type: string
    sql: ${TABLE}.redline_request_status_on_admin_platform ;;
  }
  dimension_group: resolution {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."RESOLUTION_AT" ;;
  }
  dimension_group: updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."UPDATED_AT" ;;
  }
  measure: count {
    type: count
  }
}
