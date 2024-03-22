view: payroll_support_messages {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_payroll.payroll_support_messages
    -- if prod -- analytics.dbt_payroll.payroll_support_messages
    ;;

  dimension: affected_employee_contract_id {
    type: number
    sql: ${TABLE}."AFFECTED_EMPLOYEE_CONTRACT_ID" ;;
  }
  dimension: does_affect_all_employees {
    type: yesno
    sql: ${TABLE}."DOES_AFFECT_ALL_EMPLOYEES" ;;
  }
  dimension: file_id {
    type: number
    sql: ${TABLE}."FILE_ID" ;;
  }
  dimension: hours_to_close_request {
    type: number
    sql: ${TABLE}."HOURS_TO_CLOSE_REQUEST" ;;
  }
  dimension: legal_entity_id {
    type: number
    sql: ${TABLE}."LEGAL_ENTITY_ID" ;;
  }
  dimension: message_content {
    type: string
    sql: ${TABLE}."MESSAGE_CONTENT" ;;
  }
  dimension_group: message_created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."MESSAGE_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: message_creator_name {
    type: string
    sql: ${TABLE}."MESSAGE_CREATOR_NAME" ;;
  }
  dimension: message_creator_profile_id {
    type: number
    sql: ${TABLE}."MESSAGE_CREATOR_PROFILE_ID" ;;
  }
  dimension: message_creator_type {
    type: string
    sql: ${TABLE}."MESSAGE_CREATOR_TYPE" ;;
  }
  dimension_group: message_seen_by_client {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."MESSAGE_SEEN_BY_CLIENT_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension_group: message_sent {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."MESSAGE_SENT_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension_group: message_updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."MESSAGE_UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}."PAYROLL_EVENT_ID" ;;
  }
  dimension: payroll_event_version {
    type: number
    sql: ${TABLE}."PAYROLL_EVENT_VERSION" ;;
  }
  dimension: payroll_step {
    type: string
    sql: ${TABLE}."PAYROLL_STEP" ;;
  }
  dimension: payroll_support_request_id {
    type: number
    sql: ${TABLE}."PAYROLL_SUPPORT_REQUEST_ID" ;;
  }
  dimension: payroll_support_request_message_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."PAYROLL_SUPPORT_REQUEST_MESSAGE_ID" ;;
  }
  dimension_group: request_closed {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."REQUEST_CLOSED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension_group: request_created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."REQUEST_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: request_creator_profile_id {
    type: number
    sql: ${TABLE}."REQUEST_CREATOR_PROFILE_ID" ;;
  }
  dimension: request_status {
    type: string
    sql: ${TABLE}."REQUEST_STATUS" ;;
  }
  dimension: request_subject {
    type: string
    sql: ${TABLE}."REQUEST_SUBJECT" ;;
  }
  dimension: was_created_by_deel {
    type: yesno
    sql: ${TABLE}."WAS_CREATED_BY_DEEL" ;;
  }
  dimension: zendesk_comment_id {
    type: number
    sql: ${TABLE}."ZENDESK_COMMENT_ID" ;;
  }
  dimension: zendesk_ticket_id {
    type: number
    sql: ${TABLE}."ZENDESK_TICKET_ID" ;;
  }
  measure: count {
    type: count
    drill_fields: [message_creator_name]
  }
}
