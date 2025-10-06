view: time_off_requests {
  sql_table_name:
    -- if dev -- dev_analytics.deel_hr.time_off_requests
    -- if prod -- analytics.deel_hr.time_off_requests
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

  dimension: dynamic_timeframe_approved_at {
    type: string
    sql:
          CASE
          WHEN {% parameter timeframe_picker %} = 'Date' THEN ${approved_at_date}
          WHEN {% parameter timeframe_picker %} = 'Week' THEN ${approved_at_week}
          WHEN {% parameter timeframe_picker %} = 'Month' THEN ${approved_at_month}
          WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${approved_at_quarter}
          END ;;
  }


  dimension_group: approved_at {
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
    sql: ${TABLE}."APPROVED_AT";;
  }

  dimension: approval_rule_id {
    type: number
    sql: ${TABLE}."APPROVAL_RULE_ID" ;;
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
    sql: ${TABLE}."CREATED_AT";;
  }

  dimension_group: registered_by_icp_at {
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
    sql: ${TABLE}."REGISTERED_BY_ICP_AT";;
    description: "Timestamp when time off request has been marked in PRM portal"
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}."CONTRACT_TYPE" ;;
  }

  dimension: contract_oid {
    type: number
    hidden: yes
    description: "The contract of the time off request recipient"
    sql: ${TABLE}."CONTRACT_OID" ;;
  }

  dimension: description {
    type: string
    description: "The description of the last event relative to the request (approval, use)"
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TIME_OFF_TYPE" ;;
  }

  dimension_group: event {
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
    sql: ${TABLE}."EVENT_DATE";;
  }

  dimension: is_client_profile {
    type: yesno
    description: "Whether the time off profile is a client profile"
    sql: ${TABLE}."IS_CLIENT_PROFILE" ;;
  }

  dimension: is_hris_profile {
    type: yesno
    description: "Whether the time off profile is a HRIS profile"
    sql: ${TABLE}."IS_HRIS_PROFILE" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: policy_country {
    type: string
    sql: ${TABLE}."POLICY_COUNTRY" ;;
  }

  dimension: policy_id {
    type: number
    sql: ${TABLE}."POLICY_ID" ;;
  }

  dimension: recipient_profile_id {
    type: number
    description: "The worker which uses the requested time off"
    sql: ${TABLE}."RECIPIENT_PROFILE_ID" ;;
  }

  dimension: requestor_profile_id {
    type: number
    description: "The person opening the time off request"
    sql: ${TABLE}."REQUESTOR_PROFILE_ID" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: time_off_description {
    type: string
    description: "The description of the time off request"
    sql: ${TABLE}."TIME_OFF_DESCRIPTION" ;;
  }

  dimension_group: start_date {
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
    sql: ${TABLE}."START_DATE";;
  }

  dimension_group: end_date {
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
    sql: ${TABLE}."END_DATE";;
  }

  dimension: time_off_event_id {
    type: number
    description: "The ID of the last event relative to the time off request (approval, use)"
    sql: ${TABLE}."TIME_OFF_EVENT_ID" ;;
  }

  dimension: time_off_granted_amount {
    type: number
    description: "The amount of time off approved"
    sql: ${TABLE}."TIME_OFF_GRANTED_AMOUNT" ;;
  }

  dimension: time_off_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."TIME_OFF_ID" ;;
  }

  dimension: time_off_request_amount {
    type: number
    description: "The amount of time off requested"
    sql: ${TABLE}."TIME_OFF_REQUEST_AMOUNT" ;;
  }

  dimension_group: start_date_timezone {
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
    sql: ${TABLE}.time_off_start_timezone ;;
    description: "Start of time off converted into the timezone on the contract"
  }

  dimension_group: end_date_timezone {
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
    sql: ${TABLE}.time_off_end_timezone ;;
    description: "End of time off converted into the timezone on the contract"
  }

  dimension_group: start_end_date_timezone {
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
    sql: ${TABLE}.time_off_start_end_timezone ;;
    description: "First non-null value of start_date_timezone, end_date_timezone"
  }

  dimension_group: tracking_period {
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
    description: "Reference period of the time off request. It's null before approval/use."
    sql: ${TABLE}."TRACKING_PERIOD";;
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}."UPDATED_AT";;
  }

  dimension: worker_country {
    type: string
    description: "Country of the recipient"
    sql: ${TABLE}."WORKER_COUNTRY" ;;
  }

  dimension: worker_type {
    type: string
    description: "Profile type of the recipient"
    sql: ${TABLE}."PROFILE_TYPE" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }

}
