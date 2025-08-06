view: fact_payment_requests {
  sql_table_name:
    -- if dev -- dev_analytics.payments.fact_payment_requests
    -- if prod -- analytics.payments.fact_payment_requests
    ;;



##################
#---DIMENSIONS---#
##################

#{

  dimension: amount {
    type: number
    sql: ${TABLE}."AMOUNT" ;;
  }

  dimension: amount_usd {
    type: number
    sql: ${TABLE}."AMOUNT_USD" ;;
  }

  dimension: beneficiary_id {
    type: string
    sql: ${TABLE}."BENEFICIARY_ID" ;;
  }

  dimension: method_client_ref {
    type: string
    sql: ${TABLE}.method_client_ref;;
  }

  dimension: payroll_event_id {
    type: string
    description: "Payroll event id of the payroll cycle"
    sql: ${TABLE}.payroll_event_id ;;
  }

  dimension: beneficiary_name {
    type: string
    sql: ${TABLE}."BENEFICIARY_NAME" ;;
  }

  dimension: beneficiary_profile_id {
    type: number
    sql: ${TABLE}."BENEFICIARY_PROFILE_ID" ;;
  }

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: payout_type {
    type: string
    description: "Specifies payout type: net salary or off-cycle or liabilities"
    sql: ${TABLE}."PAYOUT_TYPE" ;;
  }

  dimension: debtor_provider {
    type: string
    sql: ${TABLE}."DEBTOR_PROVIDER" ;;
  }

  dimension: employment_country {
    type: string
    sql: ${TABLE}."EMPLOYMENT_COUNTRY" ;;
  }

  dimension: external_id {
    type: string
    sql: ${TABLE}."EXTERNAL_ID" ;;
  }

  dimension: is_ocp {
    type: yesno
    sql: ${TABLE}."IS_OCP" ;;
  }

  dimension: is_payment_retried {
    type: yesno
    sql: ${TABLE}."IS_PAYMENT_RETRIED" ;;
  }

  dimension: is_payment_executed_via_api {
    type: yesno
    description: "Yes if the payment is executed via API, meaning manual_provider is informed "
    sql: ${TABLE}."IS_PAYMENT_EXECUTED_VIA_API" ;;
  }

  dimension: legal_entity_id {
    type: number
    sql: ${TABLE}."LEGAL_ENTITY_ID" ;;
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_NAME" ;;
  }

  dimension: manual_psp {
    type: string
    sql: ${TABLE}."MANUAL_PSP" ;;
  }

  dimension_group: max_arrival {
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
    sql: ${TABLE}."MAX_ARRIVAL_TIME" ;;
  }

  dimension: number_of_retries {
    type: number
    sql: ${TABLE}."NUMBER_OF_RETRIES" ;;
  }

  dimension: package_name {
    type: string
    sql: ${TABLE}."PACKAGE_NAME" ;;
  }

  dimension: package_id {
    type: string
    sql: ${TABLE}."PAYOUT_PACKAGE_ID" ;;
  }

  dimension: assignee_per_country_user_id {
    type: number
    sql: ${TABLE}."ASSIGNEE_PER_COUNTRY_USER_ID" ;;
    description: "Most recent assignee user id for a given employment_country derived from assignment_rules"
  }

  dimension: assignee_id {
    type: number
    sql: ${TABLE}."ASSIGNEE_ID" ;;
    description: "Most recent assignee id for a given entity derived from assignment table"
  }

  dimension_group: payout_package_due {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."PAYOUT_PACKAGE_DUE_DATE" ;;
    description: "Payout package payment due date"
  }

  dimension: payment_reference {
    type: string
    sql: ${TABLE}."PAYMENT_REFERENCE" ;;
  }

  dimension_group: payroll_cycle_end {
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
    sql: ${TABLE}."PAYROLL_CYCLE_END" ;;
  }

  dimension_group: payroll_cycle_start {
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
    sql: ${TABLE}."PAYROLL_CYCLE_START" ;;
  }

  dimension: method_uuid {
    type: string
    sql: ${TABLE}."METHOD_UUID" ;;
  }

  dimension: payroll_is_offcycle {
    type: yesno
    sql: ${TABLE}."PAYROLL_IS_OFFCYCLE" ;;
  }

  dimension: product {
    type: string
    sql: ${TABLE}."PRODUCT" ;;
  }

  dimension: purpose_code {
    type: string
    sql: ${TABLE}."PURPOSE_CODE" ;;
  }

  dimension_group: request_initiated {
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
    sql: ${TABLE}."REQUEST_INITIATED_AT" ;;
  }

  dimension_group: request_created {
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
    sql: ${TABLE}."REQUEST_CREATED_AT" ;;
  }

  dimension_group: request_deleted {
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
    sql: ${TABLE}."REQUEST_DELETED_AT" ;;
  }

  dimension_group: request_first_retried {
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
    sql: ${TABLE}."REQUEST_FIRST_RETRIED_AT" ;;
  }

  dimension_group: request_last_retried {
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
    sql: ${TABLE}."REQUEST_LAST_RETRIED_AT" ;;
  }

  dimension: request_id {
    type: string
    primary_key: yes
    sql: ${TABLE}."REQUEST_ID" ;;
  }

  dimension_group: request_updated {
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
    sql: ${TABLE}."REQUEST_UPDATED_AT" ;;
  }

  dimension_group: request_canceled {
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
    sql: ${TABLE}."REQUEST_CANCELED_AT" ;;
  }

  dimension_group: request_failed {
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
    sql: ${TABLE}."REQUEST_FAILED_AT" ;;
  }

  dimension_group: request_approved {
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
    sql: ${TABLE}."REQUEST_APPROVED_AT" ;;
  }

  dimension_group: request_completed {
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
    sql: ${TABLE}."REQUEST_COMPLETED_AT" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: is_automation_triggered {
    type: yesno
    sql: ${TABLE}."IS_AUTOMATION_TRIGGERED" ;;
    group_label: "Automation details"
    description: "Indicates if it was triggered by automation"
  }

  dimension: is_earned_wage_access {
    type: yesno
    sql: ${TABLE}.is_earned_wage_access ;;
    description: "True if the payment request comes from an Earned Wage Access withdrawal"
  }

  dimension: first_automation_status {
    type: string
    sql: ${TABLE}."FIRST_AUTOMATION_STATUS" ;;
  }

  dimension: last_automation_status {
    type: string
    sql: ${TABLE}."LAST_AUTOMATION_STATUS" ;;
  }

  dimension: first_automation_result_message {
    type: string
    sql: ${TABLE}.first_automation_result_message ;;
  }

  dimension: last_automation_result_message {
    type: string
    sql: ${TABLE}.last_automation_result_message ;;
  }

  dimension: first_automation_result_name {
    type: string
    sql: ${TABLE}.first_automation_result_name ;;
  }

  dimension: last_automation_result_name {
    type: string
    sql: ${TABLE}.last_automation_result_name ;;
  }

  dimension: first_automation_result_reason {
    type: string
    sql: ${TABLE}.first_automation_result_reason ;;
  }

  dimension: last_automation_result_reason {
    type: string
    sql: ${TABLE}.last_automation_result_reason ;;
  }

  dimension: first_automation_result_error_code {
    type: string
    sql: ${TABLE}.first_automation_result_error_code ;;
  }

  dimension: last_automation_result_error_code {
    type: string
    sql: ${TABLE}.last_automation_result_error_code ;;
  }

  dimension: first_automation_result {
    type: string
    sql: ${TABLE}.first_automation_result ;;
  }

  dimension: last_automation_result {
    type: string
    sql: ${TABLE}.last_automation_result ;;
  }

  dimension_group: last_execution {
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
    sql: ${TABLE}.last_execution_date ;;
    description: "Last date when the payment_request was executed to reach the beneficiary's bank account on time"
  }

  dimension_group: first_execution {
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
    sql: ${TABLE}.first_execution_date ;;
    description: "First date when the payment_request was executed to reach the beneficiary's bank account on time"
  }

  dimension: is_third_party_package {
    type: yesno
    sql: ${TABLE}.package_name ilike 'TP%' ;;
    description: "Boolean field indicates whether the payout package is a third party liabilities package"
  }

  dimension: is_debit_confirmed {
    type: yesno
    sql: ${TABLE}."IS_DEBIT_CONFIRMED" ;;
    description: "Boolean field indicates if the money has reached the beneficiary's account"
  }


  dimension: treasury_id {
    type: string
    sql: ${TABLE}."TREASURY_ID" ;;
    description: "ID of treasury transaction from debit_confirmation_data JSON"
  }

  dimension: payer {
    type: string
    sql: ${TABLE}."PAYER" ;;
    description: "The source of debtor details"
  }

  dimension_group: debit_confirmed {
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
    sql: ${TABLE}."DEBIT_CONFIRMED_AT" ;;
    description: "Timestamp when the debit was confirmed from debit_confirmation_data JSON"
  }

  dimension: last_credit_control_check {
    type: string
    sql: ${TABLE}."PAYER" ;;
    description: "Result from calling the CC API to check if a package is blocked"
  }

  dimension: cc_status {
    type: string
    sql: ${TABLE}."CC_STATUS" ;;
    description: "Credit control status of the payment request: Approved, Blocked or Skipped"
  }

  dimension: is_payment_request_blocked {
    type: yesno
    sql: ${TABLE}."IS_PAYMENT_REQUEST_BLOCKED" ;;
    description: "Flags if the payment has been blocked by CC"
  }

  dimension: last_credit_control_criteria_check {
    type: string
    sql: ${TABLE}."LAS_CREDIT_CONTROL_CRITERIA_CHECK" ;;
    description: "JSON holding all data related to the CC status"
  }

  dimension: checks_passed {
    type: string
    sql: ${TABLE}."CHECKS_PASSED" ;;
    description: "Array containing all of the CC checks that passed"
  }

  dimension: checks_failed {
    type: string
    sql: ${TABLE}."CHECKS_FAILED" ;;
    description: "Array containing all of the CC checks that did not pass"
  }


  #}
}
