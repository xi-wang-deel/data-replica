view: eor_adjustment_requests {
  sql_table_name: "DBT_DEEL_EOR_EXPERIENCE"."EOR_ADJUSTMENT_REQUESTS"
    ;;

  dimension: adjuster_profile_id {
    type: number
    sql: ${TABLE}."ADJUSTER_PROFILE_ID" ;;
  }

  dimension: adjuster_type {
    type: string
    sql: ${TABLE}."ADJUSTER_TYPE" ;;
  }

  dimension: adjustment_category_id {
    type: string
    sql: ${TABLE}."ADJUSTMENT_CATEGORY_ID" ;;
  }

  dimension: adjustment_request_id {
    type: string
    primary_key: yes
    sql: ${TABLE}."ADJUSTMENT_REQUEST_ID" ;;
  }

  dimension: one_off_payment_id {
    type: string
    sql: ${TABLE}."ONE_OFF_PAYMENT_ID" ;;
  }

  dimension: amount {
    type: number
    sql: ${TABLE}."AMOUNT" ;;
  }

  dimension: amount_usd {
    type: number
    sql: ${TABLE}."AMOUNT_USD" ;;
    value_format: "$#.00;($#.00)"
  }

  dimension: amount_usd_buckets {
    type: tier
    tiers: [0,21,50,1000, 5000, 10000, 20000, 50000]
    sql: ${amount_usd} ;;
    style: integer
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
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension: decline_reason {
    type: string
    sql: ${TABLE}."DECLINE_REASON" ;;
  }

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
  }

  dimension: escalation_description {
    type: string
    sql: ${TABLE}."ESCALATION_DESCRIPTION" ;;
  }

  dimension: escalation_reason {
    type: string
    sql: ${TABLE}."ESCALATION_REASON" ;;
  }

  dimension: expensify_id {
    type: string
    sql: ${TABLE}."EXPENSIFY_ID" ;;
  }

  dimension: fixed_adjustment_id {
    type: string
    sql: ${TABLE}."FIXED_ADJUSTMENT_ID" ;;
  }

  dimension: hourly_report_id {
    type: number
    sql: ${TABLE}."HOURLY_REPORT_ID" ;;
  }

  dimension: is_recurring {
    type: yesno
    sql: ${TABLE}."IS_RECURRING" ;;
  }

  dimension: is_payout_package_completed {
    type: yesno
    sql: ${TABLE}."IS_PAYOUT_PACKAGE_COMPLETED" ;;
  }

  dimension: original_currency {
    type: string
    sql: ${TABLE}."ORIGINAL_CURRENCY" ;;
  }

  dimension: original_value {
    type: number
    sql: ${TABLE}."ORIGINAL_VALUE" ;;
  }

  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}."PAYROLL_EVENT_ID" ;;
  }

  dimension: payroll_event_reference {
    type: string
    sql: ${TABLE}."PAYROLL_EVENT_REFERENCE" ;;
  }

  dimension: payroll_report_column_id {
    type: string
    sql: ${TABLE}."PAYROLL_REPORT_COLUMN_ID" ;;
  }

  dimension: payroll_verification_detail_id {
    type: string
    sql: ${TABLE}."PAYROLL_VERIFICATION_DETAIL_ID" ;;
  }

  dimension: payroll_verification_status {
    type: string
    sql: ${TABLE}."PAYROLL_VERIFICATION_STATUS" ;;
  }

  dimension: is_expense_reclasified {
    type: yesno
    sql: IFF(${payroll_verification_status} = 'RECLASSIFIED_AS_ALLOWANCE',TRUE,ELSE) ;;
  }

  dimension: recurring_adjustment_request_id {
    type: string
    sql: ${TABLE}."RECURRING_ADJUSTMENT_REQUEST_ID" ;;
  }

  dimension_group: reviewed {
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
    sql: ${TABLE}."REVIEWED_AT" ;;
  }

  dimension: reviewer_profile_id {
    type: number
    sql: ${TABLE}."REVIEWER_PROFILE_ID" ;;
  }

  dimension: s3_file_id {
    type: string
    sql: ${TABLE}."S3_FILE_ID" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: title {
    type: string
    sql: ${TABLE}."TITLE" ;;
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
    sql: ${TABLE}."UPDATED_AT" ;;
  }

  dimension: adjustment_category_name {
    type: string
    sql: ${TABLE}."ADJUSTMENT_CATEGORY_NAME" ;;
  }

  dimension: adjustment_category_group_name {
    type: string
    sql: ${TABLE}."ADJUSTMENT_CATEGORY_GROUP_NAME" ;;
  }

  dimension: payroll_report_column_system_name {
    type: string
    sql: ${TABLE}."PAYROLL_REPORT_COLUMN_SYSTEM_NAME" ;;
  }

  dimension_group: verified {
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
    sql: ${TABLE}."VERIFIED_AT" ;;
  }

  dimension: verified_by {
    type: string
    sql: ${TABLE}."VERIFIED_BY" ;;
  }

  dimension: expense_admin_link {
    type: string
    sql: concat('https://admin.deel.network/payroll/eor/expenses/', ${adjustment_request_id}) ;;
  }

  dimension: is_verified_by_bop {
    type: yesno
    label: "Is verified by BOP"
    description: "Flag (Y/N) indicating whether adjustment was verified by BOP team."
    sql: ${verified_date} is not null ;;
  }

  dimension_group: from_client_approved_to_verified {
    group_label: "Processing times"
    type: duration
    intervals: [minute, hour]
    sql_start: iff(${reviewed_time} < ${verified_time} or ${verified_time} is null, ${reviewed_time}, ${verified_time}) ;;
    sql_end: coalesce(${verified_time}, current_timestamp()) ;;
    description: "Duration from client approved an adjustment to adjustment verified by backoffice team or to now if it."
    drill_fields: [request_details*, expense_request_details*]
  }

  dimension: is_backoffice_processing_time_sla_breached {
    type: yesno
    label: "Is backoffice processing SLA breached (72h)"
    sql: case
            when ${hours_from_client_approved_to_verified} >= 72 then true
            when ${hours_from_client_approved_to_verified} < 72 then false
          end ;;
  }

  measure: avg_minutes_from_client_approved_to_verified {
    group_label: "Processing times"
    type: average
    sql: ${minutes_from_client_approved_to_verified} ;;
    value_format: "0.0 \" min\""
    description: "AVG Duration in minutes from client approved an adjustment to adjustment verified by backoffice team."
  }

  measure: avg_hours_from_client_approved_to_verified {
    group_label: "Processing times"
    type: average
    sql: ${hours_from_client_approved_to_verified} ;;
    value_format: "0.0 \" h\""
    description: "AVG Duration in hours from client approved an adjustment to adjustment verified by backoffice team."
  }

  measure: count_processing_sla_breached {
    label: "Count backoffice processing SLA breached (>72h)"
    type: count
    filters: [is_backoffice_processing_time_sla_breached: "yes"]
    drill_fields: [request_details*, expense_request_details*]
  }

  measure: count_processing_sla_not_breached {
    label: "Count backoffice processing SLA not breached (<72h)"
    type: count
    filters: [is_backoffice_processing_time_sla_breached: "no"]
    drill_fields: [request_details*, expense_request_details*]
  }

  measure: count_requesters {
    label: "Adjustment Requesters"
    type: count_distinct
    drill_fields: [request_details*, expense_request_details*]
    sql: ${adjuster_profile_id} ;;
  }

  measure: count_contracts {
    label: "Contracts with Adjustment Requests"
    type: count_distinct
    drill_fields: [request_details*, expense_request_details*]
    sql: ${eor_contract_id} ;;
  }

  measure: count {
    label: "Adjustment Count"
    type: count
    drill_fields: [request_details*, expense_request_details*]
  }

  measure: total_amount_usd {
    label: "Total Amount USD"
    type: sum
    sql: ${amount_usd} ;;
    drill_fields: [request_details*, expense_request_details*]
    value_format: "$#.00;($#.00)"
  }

  set: request_details {
    fields: [adjustment_request_id, contract.contract_oid, contract.country, payroll_report_column_system_name, created_date, verified_date, verified_by]
  }

  set: expense_request_details {
    fields: [expense_admin_link, adjustment_category_group_name, escalation_description, escalation_reason ]
  }
}
