view: fact_payment_requests {
  sql_table_name:
    -- if dev -- dev_analytics.payments.fact_payment_requests
    -- if prod -- analytics.payments.fact_payment_requests
    ;;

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

  dimension: debtor_details_api {
    type: string
    description: "API name from the debtor details"
    sql: ${TABLE}.debtor_details['api'][0]::string ;;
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
    sql: ${TABLE}."IS_PAYMENT_EXECUTED_VIA_API" ;;
  }

  dimension: is_package_executed_via_api {
    type: yesno
    sql: ${TABLE}."IS_PACKAGE_EXECUTED_VIA_API" ;;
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
    sql: ${TABLE}."first_automation_result_message" ;;
  }

  dimension: last_automation_result_message {
    type: string
    sql: ${TABLE}."last_automation_result_message" ;;
  }

  dimension: first_automation_result_name {
    type: string
    sql: ${TABLE}."first_automation_result_name" ;;
  }

  dimension: last_automation_result_name {
    type: string
    sql: ${TABLE}."last_automation_result_name" ;;
  }

  dimension: first_automation_result_reason {
    type: string
    sql: ${TABLE}."first_automation_result_reason" ;;
  }

  dimension: last_automation_result_reason {
    type: string
    sql: ${TABLE}."last_automation_result_reason" ;;
  }

  dimension: first_automation_result_error_code {
    type: string
    sql: ${TABLE}."first_automation_result_error_code" ;;
  }

  dimension: last_automation_result_error_code {
    type: string
    sql: ${TABLE}."last_automation_result_error_code" ;;
  }

  dimension: first_automation_result {
    type: string
    sql: ${TABLE}."first_automation_result" ;;
  }

  dimension: last_automation_result {
    type: string
    sql: ${TABLE}."last_automation_result" ;;
  }

  dimension: all_automations_succeeded {
    type: yesno
    sql: ${TABLE}."all_automations_succeeded" ;;
  }

  dimension: all_payments_via_api {
    type: yesno
    sql: ${TABLE}."all_payments_via_api" ;;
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

  dimension: is_executed_automatically {
    type: yesno
    sql: automation_status = 'SUCCEEDED' and is_package_executed_via_api;;
    description: "Boolean field indicates whether the payout package has been successfully executed automatically and via API"
  }

  dimension: is_true_automated {
    group_label: "Automation details"
    type: yesno
    sql: automation_status = 'SUCCEEDED' and is_package_executed_via_api and ${is_automation_triggered};;
    description: "Boolean field indicates whether the payout package has been successfully executed automatically and via API"
  }

  dimension: is_on_time {
    type: yesno
    sql: ${status}= 'SUCCEEDED' and ${request_updated_date} <= ${payout_package_due_date};;
    description: "Boolean field indicates whether the payout package was completed on time. It compares the due date of the payout package against the last updated date of the request when status is SUCCEEDED. If status is not SUCCEEDED, it's always No"
  }

  dimension: is_initiated_on_time {
    type: yesno
    sql: not (${manual_psp} is null
          and ${status} not in ('PENDING', 'CANCELLED')
          and ${request_created_date} >= '2023-01-01'
          and ${payout_type} in ('EOR_SALARY', 'GP_SALARY'))
          or ${request_initiated_date} <= ${last_execution_date};;
    description: "Boolean field indicates whether the payout package was initiated before the execution date. It can only be No for applies for EOR and GP SALARY and not manual request parts"
  }

  dimension: penny_test_flow {
    type: string
    sql: case when ${payout_type} in ('GP_PENNY_TEST', 'EOR_PENNY_TEST') and ${package_id} is null then 'Auto'
              when ${payout_type} in ('GP_PENNY_TEST', 'EOR_PENNY_TEST') and ${package_id} is not null then 'Manual'
              else 'Not penny test' end;;
    description: "Indicates if the penny test is manual or automatized with the new flow, which means that the package id is null"
  }

  ##### SETS #####

  set: detail {
    fields: [
      package_name,
      package_id,
      employment_country,
      payroll_cycle_start_month,
      currency,
      is_package_executed_via_api,
      product,
      legal_entity_id,
      legal_entity_name,
      manual_psp
    ]
  }


  ##### MEASURES #####

  measure: count {
    type: count
    drill_fields: []
  }

  measure: count_request_ids {
    type: count_distinct
    sql: ${request_id}  ;;
  }

  measure: count_retried_requests {
    type: count_distinct
    sql: ${request_id}  ;;
    filters: [is_payment_retried: "yes"]
  }

  measure: count_paid_via_api {
    type: count_distinct
    description: "Distinct count of request id where is_payment_executed_via_api is yes"
    sql: ${request_id}  ;;
    filters: [is_payment_executed_via_api: "yes"]
  }

  measure: count_paid_manually {
    type: count_distinct
    description: "Distinct count of request id where manual_psp is not null, marked as Paid by Ops"
    sql: ${request_id}  ;;
    filters: [external_id: "NULL"]
    drill_fields: [detail*]
  }

  measure: count_packages_executed_via_api {
    type: count_distinct
    description: "Distinct count of package id where is_package_executed_via_api is yes"
    sql: ${package_id}  ;;
    filters: [is_package_executed_via_api: "yes"]
  }

  measure: count_packages_paid_manually {
    type: count_distinct
    description: "Distinct count of package id where manual_psp is not null, marked as Paid by Ops"
    sql: ${package_id}  ;;
    filters: [external_id: "NULL"]
    drill_fields: [detail*]
  }

  measure: count_retried_packages {
    type: count_distinct
    description: "A package is considered retried if any of the payment requests in it was retried"
    sql: ${package_id}  ;;
    filters: [is_payment_retried: "yes"]
  }

  measure: count_succeeded {
    type: count_distinct
    sql: case when ${status} = 'SUCCEEDED' then ${request_id} end  ;;
  }

  measure: count_failed_or_cancelled {
    type: count_distinct
    sql: case when ${status} in ('REQUEST_FAILED', 'FAILED', 'CANCELLED') then ${request_id} end  ;;
  }

  measure: count_distinct_country {
    type: count_distinct
    sql: ${employment_country}  ;;
  }

  measure: count_packages {
    type: count_distinct
    sql: ${package_id}  ;;
    description: "Distinct count of payout_package_id"
  }

  measure: amount_paid {
    type: sum
    sql: case when ${status} = 'SUCCEEDED' then ${amount} end ;;
    description: "Total amount paid (where status was succeeded)"
  }

  measure: amount_usd_paid {
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: case when ${status} = 'SUCCEEDED' then ${amount_usd} end ;;
    description: "Total amount paid in USD (where status was succeeded)"
  }

  measure: sum_amount_usd {
    type: sum
    value_format_name: usd
    sql: ${amount_usd} ;;
    description: "Total amount in USD"
  }

  measure: sum_amount_lc {
    type: sum
    value_format_name: decimal_2
    sql: ${amount} ;;
    description: "Total amount in local currency"
  }

  measure: percentage_of_retried_requests {
    type: number
    description: "Percentage of requests that has been retried at least once"
    value_format_name: "percent_4"
    sql: DIV0(${count_retried_requests}, ${count_request_ids});;
  }

  measure: percentage_of_retried_packages {
    type: number
    description: "Percentage of packages that contained at least one retried payment request"
    value_format_name: "percent_2"
    sql: DIV0(${count_retried_packages}, ${count_packages});;
  }

  measure: percentage_of_paid_via_api {
    type: number
    description: "Percentage of requests that has been paid via API"
    value_format_name: "percent_2"
    sql: DIV0(${count_paid_via_api}, ${count_request_ids});;
  }

  measure: percentage_of_packages_executed_via_api {
    type: number
    description: "Percentage of packages that has been executed via API"
    value_format_name: "percent_2"
    sql: DIV0(${count_packages_executed_via_api}, ${count_packages});;
  }

  measure: count_packages_executed_automatically {
    type: count_distinct
    description: "The number of packages that has been successfully executed automatically and via API"
    sql: ${package_id};;
    filters: [is_executed_automatically: "yes"]
  }

  measure: percentage_of_packages_executed_automatically {
    type: number
    description: "Percentage of packages that has been successfully executed automatically"
    value_format_name: "percent_2"
    sql: DIV0(${count_packages_executed_automatically}, ${count_packages});;
  }

  measure: count_packages_on_time {
    type: count_distinct
    description: "The number of packages that have been completed on time, meaning the due date of the payout package is after the last updated date of the request when status is SUCCEEDED"
    sql: ${package_id};;
    filters: [is_on_time: "yes"]
  }

  measure: percentage_of_packages_on_time {
    type: number
    description: "Percentage of packages that have been completed on time"
    value_format_name: "percent_2"
    sql: DIV0(${count_packages_on_time}, ${count_packages});;
  }

  measure: count_packages_initiated_on_time {
    type: count_distinct
    description: "The number of packages that have been initiated before the execution date. It only applies for EOR and GP SALARY and not manual request parts, otherwise it's always Yes"
    sql: ${package_id};;
    filters: [is_initiated_on_time: "yes"]
  }

  measure: percentage_of_packages_initiated_on_time {
    type: number
    description: "Percentage of packages that has been initiated on time"
    value_format_name: "percent_2"
    sql: DIV0(${count_packages_initiated_on_time}, ${count_packages});;
  }

  measure: count_perfect_packages {
    type: count_distinct
    description: "The number of packages that has been successfully executed automatically and via API, completed and initiated on time"
    sql: ${package_id};;
    filters: [is_executed_automatically: "yes", is_on_time: "yes", is_initiated_on_time: "yes"]
  }

  measure: percentage_of_perfect_packages {
    type: number
    description: "Percentage of packages that has been successfully executed automatically and via API, completed and initiated on time"
    value_format_name: "percent_2"
    sql: DIV0(${count_perfect_packages}, ${count_packages});;
  }

  measure: count_third_party_packages {
    type: count_distinct
    sql: ${package_id}  ;;
    filters: [is_third_party_package: "yes"]
    description: "Distinct count of third party liabilities packages"
  }

  measure: count_debit_confirmed_requests {
    type: count_distinct
    sql: ${request_id} ;;
    filters: [is_debit_confirmed: "yes"]
    description: "Distinct count of payment requests where money has reached the beneficiary's account"
  }

  measure: count_automated_debit_confirmed_requests {
    type: count_distinct
    sql: ${request_id} ;;
    filters: [treasury_id: "-NULL", is_debit_confirmed: "yes"]
    description: "Distinct count of payment requests that has been successfully executed automatically and where money has reached the beneficiary's account"
  }

  measure: pct_debit_confirmed_requests {
    type: number
    description: "Percentage of requests where money has reached the beneficiary's account out of total number of requests"
    value_format_name: "percent_2"
    sql: DIV0(${count_debit_confirmed_requests}, ${count_request_ids});;
  }

  measure: pct_automated_debit_confirmed_requests {
    type: number
    description: "Percentage of requests that has been successfully executed automatically and where money has reached the beneficiary's account out of total number of requests"
    value_format_name: "percent_2"
    sql: DIV0(${count_automated_debit_confirmed_requests}, ${count_request_ids});;
  }

  measure: max_request_completed_date {
    type: date
    description: "Last date when the request was completed"
    sql: max(${request_completed_date}) ;;
  }

  measure: max_request_approved_date {
    type: date
    description: "Last date when the request was approved"
    sql: max(${request_approved_date}) ;;
  }

  measure: max_request_execution_date {
    type: date
    description: "Last date when the request was executed"
    sql: max(${last_execution_date}) ;;
  }
}
