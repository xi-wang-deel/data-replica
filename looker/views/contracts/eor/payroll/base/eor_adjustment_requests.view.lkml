view: eor_adjustment_requests {
  sql_table_name:
    -- if dev -- dev_analytics.eor.eor_adjustment_requests
    -- if prod -- analytics.eor.eor_adjustment_requests
    ;;

##################
#---VIEW ADMIN---#
##################
#{

## Owner:'MACIEJ_SZTURO' ;;
## Created date: N/A;;
## Updated date:09/20/23;;
## Description: DESCRIPTION;;

#}


##################
#---DIMENSIONS---#
##################

#{

  dimension: adjuster_profile_id {
    type: number
    sql: ${TABLE}."ADJUSTER_PROFILE_ID" ;;
  }

  dimension: adjuster_type {
    type: string
    sql: ${TABLE}."ADJUSTER_TYPE" ;;
  }

  dimension: adjustment_type {
    type: string
    sql: ${TABLE}.adjustment_type ;;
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

  dimension: contract_currency_amount {
    type: number
    sql: ${TABLE}.contract_currency_amount ;;
    value_format: "#.00;($#.00)"
  }

  dimension: original_currency_amount {
    type: number
    sql: ${TABLE}.original_currency_amount ;;
    value_format: "#.00;($#.00)"
  }



  dimension: amount_usd {
    type: number
    sql: ${TABLE}."AMOUNT_USD" ;;
    value_format: "$#.00;($#.00)"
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

  dimension: last_verification_escalation_description {
    type: string
    sql: ${TABLE}."LAST_VERIFICATION_ESCALATION_DESCRIPTION" ;;
  }

  dimension: last_verification_escalation_reason {
    type: string
    sql: ${TABLE}."LAST_VERIFICATION_ESCALATION_REASON" ;;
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

  dimension: contract_currency {
    type: string
    sql: ${TABLE}."CONTRACT_CURRENCY" ;;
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

  dimension: payroll_verification_status {
    type: string
    sql: ${TABLE}."PAYROLL_VERIFICATION_STATUS" ;;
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

  dimension_group: last_verified {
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
    sql: ${TABLE}."LAST_VERIFIED_AT" ;;
  }

  dimension: last_verifier_email {
    type: string
    sql: ${TABLE}."LAST_VERIFIER_EMAIL" ;;
  }

  dimension_group: bop_first_verified {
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
    sql: ${TABLE}."BOP_FIRST_VERIFIED_AT" ;;
  }

  dimension: is_total_processing_time_sla_breached {
    type: string
    sql: ${TABLE}."IS_TOTAL_PROCESSING_TIME_SLA_BREACHED" ;;
  }

  dimension: is_bop_sla_breached {
    type: string
    sql: ${TABLE}."IS_BOP_SLA_BREACHED" ;;
  }

  dimension: is_awaiting_1st_review {
    type: yesno
    sql: ${TABLE}."IS_AWAITING_1ST_REVIEW" ;;
  }

  dimension: is_awaiting_2nd_review {
    type: yesno
    sql: ${TABLE}."IS_AWAITING_2ND_REVIEW" ;;
  }

  dimension: is_last_verification_done_by_ai {
    type: yesno
    sql: ${TABLE}."IS_LAST_VERIFICATION_DONE_BY_AI" ;;
  }

  dimension: hours_from_client_review_to_bop_verification_or_now {
    type: number
    sql: ${TABLE}."HOURS_FROM_CLIENT_REVIEW_TO_BOP_VERIFICATION_OR_NOW" ;;
    value_format_name: duration_hours
  }

  dimension: hours_from_client_review_to_approval_or_now {
    type: number
    sql: ${TABLE}."HOURS_FROM_CLIENT_REVIEW_TO_APPROVAL_OR_NOW" ;;
    value_format_name: duration_hours
  }

  dimension: hours_from_client_review_to_first_bop_verification {
    type: number
    sql: ${TABLE}.hours_from_client_review_to_first_bop_verification ;;
    value_format_name: duration_hours
  }

  dimension: hours_from_client_review_to_last_bop_verification {
    type: number
    sql: ${TABLE}.hours_from_client_review_to_last_bop_verification ;;
    value_format_name: duration_hours
  }

  dimension: last_verification_status {
    type: string
    sql: ${TABLE}."LAST_VERIFICATION_STATUS" ;;
  }

  dimension: last_verification_reason {
    type: string
    sql: ${TABLE}."LAST_VERIFICATION_REASON" ;;
  }

  dimension: last_verification_description {
    type: string
    sql: ${TABLE}."LAST_VERIFICATION_DESCRIPTION" ;;
  }

  dimension: first_bop_status {
    type: string
    sql: ${TABLE}."FIRST_BOP_STATUS" ;;
  }

  dimension: bop_first_verifier_email {
    type: string
    sql: ${TABLE}."BOP_FIRST_VERIFIER_EMAIL" ;;
  }

  dimension: bop_first_verification_reason {
    type: string
    sql: ${TABLE}."BOP_FIRST_VERIFICATION_REASON" ;;
  }

  dimension: bop_first_verification_description {
    type: string
    sql: ${TABLE}."BOP_FIRST_VERIFICATION_DESCRIPTION" ;;
  }

  dimension: last_verified_by_user_id {
    type: string
    sql: ${TABLE}."LAST_VERIFIED_BY_USER_ID" ;;
  }

  dimension: bop_first_verified_by_user_id {
    type: string
    sql: ${TABLE}."BOP_FIRST_VERIFIED_BY_USER_ID" ;;
  }

  dimension: has_fixed_adjustment_from_quote_flow {
    type: yesno
    sql: ${TABLE}."HAS_FIXED_ADJUSTMENT_FROM_QUOTE_FLOW" ;;
  }

  dimension: is_followup_review_sla_breached {
    type: yesno
    sql: ${TABLE}."IS_FOLLOWUP_REVIEW_SLA_BREACHED" ;;
  }

  dimension: count_requires_clarification_new_supporting_docs {
    type: number
    sql: ${TABLE}."COUNT_REQUIRES_CLARIFICATION_NEW_SUPPORTING_DOCS" ;;
  }

  dimension: count_requires_clarification {
    type: number
    sql: ${TABLE}."COUNT_REQUIRES_CLARIFICATION" ;;
  }

  dimension: count_new_supporting_docs_uploaded {
    type: number
    sql: ${TABLE}."COUNT_NEW_SUPPORTING_DOCS_UPLOADED" ;;
  }

  dimension: hours_from_ready_to_followup_review_to_approval_or_now {
    type: number
    sql: ${TABLE}."HOURS_FROM_READY_TO_FOLLOWUP_REVIEW_TO_APPROVAL_OR_NOW" ;;
    value_format_name: duration_hours
  }

  dimension_group: last_awaiting_review_verified {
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
    sql: ${TABLE}."LAST_AWAITING_REVIEW_VERIFIED_AT" ;;
  }

  dimension: legacy_eor_adjustment_id {
    type: string
    sql: ${TABLE}."LEGACY_EOR_ADJUSTMENT_ID" ;;
    description: "Reference to migrated EOR adjustment id."
  }

  dimension: adjustment_request_oid {
    type: string
    sql: ${TABLE}."ADJUSTMENT_REQUEST_OID" ;;
    description: "Unique public uuid identifier."
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################


  dimension: expense_admin_link {
    label: "PRM/Admin Expense Link"
    type: string
    sql: case when legacy_eor_adjustment_id is not null then concat('https://admin.deel.network/payroll/eor/expenses/', ${legacy_eor_adjustment_id})
      else concat('https://prm.deel.com/verify-expenses/', ${adjustment_request_oid}) end ;;
  }

  dimension: is_verified_by_bop {
    type: yesno
    label: "Is verified by BOP"
    description: "Flag (Y/N) indicating whether adjustment was verified by BOP team."
    sql: ${bop_first_verified_date} is not null ;;
  }

  dimension: is_expense_reclasified {
    type: yesno
    sql: IFF(${payroll_verification_status} = 'RECLASSIFIED_AS_ALLOWANCE', true, false) ;;
  }

  dimension: adjustment_source {
    type: string
    sql: iff(${legacy_eor_adjustment_id} is not null, 'Admin', 'PRM') ;;
    description: "If legacy_eor_adjustment_id is not null then Admin, else PRM"
  }

  dimension: amount_usd_buckets {
    type: tier
    tiers: [0,21,50,1000, 5000, 10000, 20000, 50000]
    sql: ${amount_usd} ;;
    style: integer
  }



##################
#----MEASURES----#
##################

#{

  measure: avg_hours_from_client_review_to_approval_or_now {
    group_label: "Processing times"
    type: average
    sql: ${hours_from_client_review_to_approval_or_now} ;;
    value_format_name: duration_hours
    description: "AVG Duration in hours from client approved an adjustment to adjustment verified by backoffice team."
  }

  measure: avg_hours_from_client_review_to_bop_verification_or_now {
    group_label: "Processing times"
    type: average
    sql: ${hours_from_client_review_to_bop_verification_or_now} ;;
    value_format_name: duration_hours
    description: "AVG Duration in hours from client approved an adjustment to adjustment verified by backoffice team."
  }

  measure: avg_hours_from_ready_to_followup_review_to_approval_or_now {
    group_label: "Processing times"
    type: average
    sql: ${hours_from_ready_to_followup_review_to_approval_or_now} ;;
    value_format_name: duration_hours
    description: "AVG Duration in hours from awaiting followup review to approved by BOP team or now if still in progress."
  }

  measure: count_processing_sla_breached {
    label: "Count BOP processing SLA breached (>72h)"
    type: count
    filters: [is_bop_sla_breached: "yes"]
    drill_fields: [request_details*, expense_request_details*]
  }

  measure: count_processing_sla_not_breached {
    label: "Count BOP processing SLA not breached (<72h)"
    type: count
    filters: [is_bop_sla_breached: "no"]
    drill_fields: [request_details*, expense_request_details*]
  }

  measure: count_total_processing_time_sla_breached {
    label: "Count total processing SLA breached (>72h)"
    type: count
    filters: [is_total_processing_time_sla_breached: "yes"]
    drill_fields: [request_details*, expense_request_details*]
  }

  measure: count_total_processing_time_sla_not_breached {
    label: "Count total processing SLA not breached (<72h)"
    type: count
    filters: [is_total_processing_time_sla_breached: "no"]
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

  measure: count_adjustment_request_id {
    label: "Count Adjustments"
    description: "This measure counts all the adjustments."
    type: count_distinct
    drill_fields: [request_details*, expense_request_details*]
    sql: ${adjustment_request_id} ;;
  }

  measure: requires_clarification_new_supporting_docs {
    label: "Count Adjustments with Clarification Requested"
    description: "This measure counts the expenses that have required clarification during the approval proccess.
    It only applies after 2023-09-12, when new supporting docs flow is live."
    type: count
    filters: [count_requires_clarification_new_supporting_docs : ">0"]
    drill_fields: [request_details*, expense_request_details*]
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

  measure: ratio_supporting_documents_uploaded_vs_requests_sent {
    label: "Ratio of new supporting document uploaded employees vs number of requests sent"
    type: number
    sql: sum(${count_new_supporting_docs_uploaded}) / nullif(sum(${count_requires_clarification_new_supporting_docs}), 0) ;;
    drill_fields: [request_details*, expense_request_details*]
    value_format_name: percent_1
  }

#}


##################
#------SETS------#
##################

#{

  set: request_details {
    fields: [adjustment_request_id, contract.contract_oid, contract.country, payroll_report_column_system_name, created_date, last_verified_date, last_verifier_email, avg_hours_from_client_review_to_approval_or_now, avg_hours_from_client_review_to_bop_verification_or_now]
  }

  set: expense_request_details {
    fields: [expense_admin_link, adjustment_category_group_name, last_verification_escalation_description, last_verification_escalation_reason, avg_hours_from_client_review_to_approval_or_now, avg_hours_from_client_review_to_bop_verification_or_now]
  }

#}
}
