view: legalpad_sales_calls {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_sales_legalpad.legalpad_sales_calls
    -- if prod -- analytics.dbt_sales_legalpad.legalpad_sales_calls
    ;;

  dimension: account_id {
    type: string
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }

  dimension: account_name {
    type: string
    sql: ${TABLE}."ACCOUNT_NAME" ;;
  }

  dimension_group: activity {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."ACTIVITY_DATE" ;;
  }

  dimension: attendee_name {
    type: string
    sql: ${TABLE}."ATTENDEE_NAME" ;;
  }

  dimension: booked_by {
    type: string
    sql: ${TABLE}."BOOKED_BY" ;;
  }

  dimension: call_outcome {
    type: string
    sql: ${TABLE}."CALL_OUTCOME" ;;
  }

  dimension: contact_id {
    type: string
    sql: ${TABLE}."CONTACT_ID" ;;
  }

  dimension: cp_booked_by_prospect {
    type: yesno
    sql: ${TABLE}."CP_BOOKED_BY_PROSPECT" ;;
  }

  dimension: cp_canceled {
    type: yesno
    sql: ${TABLE}."CP_CANCELED" ;;
  }

  dimension: cp_confirmed {
    type: yesno
    sql: ${TABLE}."CP_CONFIRMED" ;;
  }

  dimension: cp_meeting_type {
    type: string
    sql: ${TABLE}."CP_MEETING_TYPE" ;;
  }

  dimension: cp_no_show {
    type: yesno
    sql: ${TABLE}."CP_NO_SHOW" ;;
  }

  dimension: cp_queue_name {
    type: string
    sql: ${TABLE}."CP_QUEUE_NAME" ;;
  }

  dimension: cp_rescheduled {
    type: number
    sql: ${TABLE}."CP_RESCHEDULED" ;;
  }

  dimension: cp_response_status {
    type: string
    sql: ${TABLE}."CP_RESPONSE_STATUS" ;;
  }

  dimension: cp_router_name {
    type: string
    sql: ${TABLE}."CP_ROUTER_NAME" ;;
  }

  dimension_group: created {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."CREATED_DATE" ;;
  }

  dimension_group: end_date {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."END_DATE_TIME" ;;
  }

  dimension: event_id {
    type: string
    sql: ${TABLE}."EVENT_ID" ;;
  }

  dimension: event_owner_name {
    type: string
    sql: ${TABLE}."EVENT_OWNER_NAME" ;;
  }

  dimension_group: lead_converted {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."LEAD_CONVERTED_DATE" ;;
  }

  dimension: lead_id {
    type: string
    sql: ${TABLE}."LEAD_ID" ;;
  }

  dimension: lead_is_converted {
    type: yesno
    sql: ${TABLE}."LEAD_IS_CONVERTED" ;;
  }

  dimension: lead_score_composite {
    type: number
    sql: ${TABLE}."LEAD_SCORE_COMPOSITE" ;;
  }

  dimension: lead_state {
    type: string
    sql: ${TABLE}."LEAD_STATE" ;;
  }

  dimension: lead_status {
    type: string
    sql: ${TABLE}."LEAD_STATUS" ;;
  }

  dimension: owner_id {
    type: string
    sql: ${TABLE}."OWNER_ID" ;;
  }

  dimension_group: start_date {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."START_DATE_TIME" ;;
  }

  dimension: subject {
    type: string
    sql: ${TABLE}."SUBJECT" ;;
  }

  dimension: what_id {
    type: string
    sql: ${TABLE}."WHAT_ID" ;;
  }

  dimension: who_id {
    type: string
    sql: ${TABLE}."WHO_ID" ;;
  }

  measure: count {
    type: count
    drill_fields: [attendee_name, cp_queue_name, cp_router_name, event_owner_name, account_name]
  }
}
