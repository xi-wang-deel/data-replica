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
    sql: ${TABLE}."ADJUSTMENT_REQUEST_ID" ;;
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
    tiers: [0,5,50,1000, 5000, 10000, 20000, 50000]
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
    sql: concat('https://admin.deel.network/dashboards/payroll_documents/expenses/', ${adjustment_request_id}) ;;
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

  set: request_details {
    fields: [adjustment_request_id, contract.contract_oid, contract.country, payroll_report_column_system_name, created_date, verified_date, verified_by]
  }

  set: expense_request_details {
    fields: [expense_admin_link, adjustment_category_group_name, escalation_description, escalation_reason ]
  }
}
