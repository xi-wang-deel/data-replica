include: "../base/fact_payment_requests.view.lkml"
view: +fact_payment_requests {


############
#---SETS---#
############

#{
  set: detail {
    fields: [
      package_name,
      package_id,
      employment_country,
      payroll_cycle_start_month,
      currency,
      is_payment_executed_via_api,
      product,
      legal_entity_id,
      legal_entity_name,
      manual_psp
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: debtor_details_api {
    type: string
    description: "API name from the debtor details"
    sql: ${TABLE}.debtor_details['api'][0]::string ;;
  }

  dimension: is_executed_automatically {
    type: yesno
    sql: ${last_automation_status} = 'SUCCEEDED' and ${is_payment_executed_via_api};;
    description: "Boolean field indicates whether the payout package has been successfully executed automatically and via API"
  }

  dimension: is_true_automated {
    group_label: "Automation details"
    type: yesno
    sql: ${last_automation_status} = 'SUCCEEDED' and ${is_payment_executed_via_api} and ${is_automation_triggered};;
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

  #}

#################
#--- MEASURES ---#
#################

#{

  #### Count requests ####

  measure: count {
    type: count
    group_label: "Count Requests"
    drill_fields: []
  }

  measure: count_request_ids {
    type: count_distinct
    group_label: "Count Requests"
    sql: ${request_id}  ;;
    drill_fields: [detail*]
  }

  measure: count_retried_requests {
    type: count_distinct
    group_label: "Count Requests"
    sql: ${request_id}  ;;
    filters: [is_payment_retried: "yes"]
    drill_fields: [detail*]
  }

  measure: count_paid_via_api {
    type: count_distinct
    group_label: "Count Requests"
    description: "Distinct count of request id where is_payment_executed_via_api is yes"
    sql: ${request_id}  ;;
    filters: [is_payment_executed_via_api: "yes"]
    drill_fields: [detail*]
  }

  measure: count_paid_manually {
    type: count_distinct
    group_label: "Count Requests"
    description: "Distinct count of request id where manual_psp is not null, marked as Paid by Ops"
    sql: ${request_id}  ;;
    filters: [is_payment_executed_via_api: "no"]
    drill_fields: [detail*]
  }

  measure: count_paid_e2e_automatically {
    type: count_distinct
    group_label: "Count Requests"
    description: "Distinct count of request id where last_automation_status = SUCCEEDED and paid via API"
    sql: ${request_id}  ;;
    filters: [is_executed_automatically: "yes"]
    drill_fields: [detail*]
  }

  measure: count_succeeded {
    type: count_distinct
    group_label: "Count Requests"
    sql: case when ${status} = 'SUCCEEDED' then ${request_id} end  ;;
    drill_fields: [detail*]
  }

  measure: count_requests_failed_or_cancelled {
    type: count_distinct
    group_label: "Count Requests"
    sql: case when ${status} in ('REQUEST_FAILED', 'FAILED', 'CANCELLED') then ${request_id} end  ;;
    drill_fields: [detail*]
  }

  measure: count_debit_confirmed_requests {
    type: count_distinct
    group_label: "Count Requests"
    sql: ${request_id} ;;
    filters: [is_debit_confirmed: "yes"]
    description: "Distinct count of payment requests where money has reached the beneficiary's account"
    drill_fields: [detail*]
  }

  measure: count_automated_debit_confirmed_requests {
    type: count_distinct
    group_label: "Count Requests"
    sql: ${request_id} ;;
    filters: [treasury_id: "-NULL", is_debit_confirmed: "yes"]
    description: "Distinct count of payment requests that has been successfully executed automatically and where money has reached the beneficiary's account"
    drill_fields: [detail*]
  }

  #### Count packages ####

  measure: count_packages {
    type: count_distinct
    group_label: "Count Packages"
    sql: ${package_id}  ;;
    description: "Distinct count of payout_package_id"
    drill_fields: [detail*]
  }

  measure: count_packages_executed_via_api {
    type: count_distinct
    group_label: "Count Packages"
    description: "Distinct count of package id where is_payment_executed_via_api is yes"
    sql: ${package_id}  ;;
    filters: [is_payment_executed_via_api: "yes"]
    drill_fields: [detail*]
  }

  measure: count_packages_paid_manually {
    type: count_distinct
    group_label: "Count Packages"
    description: "Distinct count of package id where manual_psp is not null, marked as Paid by Ops"
    sql: ${package_id}  ;;
    filters: [is_payment_executed_via_api: "no"]
    drill_fields: [detail*]
  }

  measure: count_retried_packages {
    type: count_distinct
    group_label: "Count Packages"
    description: "A package is considered retried if any of the payment requests in it was retried"
    sql: ${package_id}  ;;
    filters: [is_payment_retried: "yes"]
    drill_fields: [detail*]
  }

  measure: count_packages_executed_automatically {
    type: count_distinct
    group_label: "Count Packages"
    description: "The number of packages that has been successfully executed automatically and via API"
    sql: ${package_id};;
    filters: [is_executed_automatically: "yes"]
    drill_fields: [detail*]
  }

  measure: count_packages_on_time {
    type: count_distinct
    group_label: "Count Packages"
    description: "The number of packages that have been completed on time, meaning the due date of the payout package is after the last updated date of the request when status is SUCCEEDED"
    sql: ${package_id};;
    filters: [is_on_time: "yes"]
    drill_fields: [detail*]
  }

  measure: count_packages_initiated_on_time {
    type: count_distinct
    group_label: "Count Packages"
    description: "The number of packages that have been initiated before the execution date. It only applies for EOR and GP SALARY and not manual request parts, otherwise it's always Yes"
    sql: ${package_id};;
    filters: [is_initiated_on_time: "yes"]
    drill_fields: [detail*]
  }

  measure: count_third_party_packages {
    type: count_distinct
    group_label: "Count Packages"
    sql: ${package_id}  ;;
    filters: [is_third_party_package: "yes"]
    description: "Distinct count of third party liabilities packages"
    drill_fields: [detail*]
  }

  measure: count_perfect_packages {
    type: count_distinct
    group_label: "Count Packages"
    description: "The number of packages that has been successfully executed automatically and via API, completed and initiated on time"
    sql: ${package_id};;
    filters: [is_executed_automatically: "yes", is_on_time: "yes", is_initiated_on_time: "yes"]
    drill_fields: [detail*]
  }

  measure: count_packages_succeeded {
    type: count_distinct
    group_label: "Count Packages"
    description: "Distinct count of succeeded package id"
    sql: ${package_id}  ;;
    filters: [status: "SUCCEEDED"]
    drill_fields: [detail*]
  }

  #### Pct requests ####

  measure: percentage_of_retried_requests {
    type: number
    group_label: "Pct Requests"
    description: "Percentage of requests that has been retried at least once"
    value_format_name: "percent_4"
    sql: DIV0(${count_retried_requests}, ${count_request_ids});;
  }

  measure: percentage_of_paid_via_api {
    type: number
    group_label: "Pct Requests"
    description: "Percentage of requests that has been paid via API"
    value_format_name: "percent_2"
    sql: DIV0(${count_paid_via_api}, ${count_request_ids});;
  }

  measure: pct_of_requests_paid_manually {
    type: number
    group_label: "Pct Requests"
    description: "Percentage of requests paid not via API"
    value_format_name: "percent_2"
    sql: DIV0(${count_paid_manually}, ${count_request_ids});;
  }

  measure: pct_of_requests_paid_e2e_automatically {
    type: number
    group_label: "Pct Requests"
    description: "Percentage of requests last_automation_status = SUCCEEDED and paid via API"
    value_format_name: "percent_2"
    sql: DIV0(${count_paid_e2e_automatically}, ${count_request_ids});;
  }

  measure: pct_debit_confirmed_requests {
    type: number
    group_label: "Pct Requests"
    description: "Percentage of requests where money has reached the beneficiary's account out of total number of requests"
    value_format_name: "percent_2"
    sql: DIV0(${count_debit_confirmed_requests}, ${count_request_ids});;
  }

  measure: pct_automated_debit_confirmed_requests {
    type: number
    group_label: "Pct Requests"
    description: "Percentage of requests that have been successfully executed automatically and where money has reached the beneficiary's account out of total number of requests"
    value_format_name: "percent_2"
    sql: DIV0(${count_automated_debit_confirmed_requests}, ${count_request_ids});;
  }

  #### Pct packages ####

  measure: percentage_of_packages_executed_via_api {
    type: number
    group_label: "Pct Packages"
    description: "Percentage of packages that have been executed via API"
    value_format_name: "percent_2"
    sql: DIV0(${count_packages_executed_via_api}, ${count_packages});;
  }

  measure: percentage_of_packages_executed_automatically {
    type: number
    group_label: "Pct Packages"
    description: "Percentage of packages that have been successfully executed automatically"
    value_format_name: "percent_2"
    sql: DIV0(${count_packages_executed_automatically}, ${count_packages});;
  }

  measure: percentage_of_packages_paid_manually {
    type: number
    group_label: "Pct Packages"
    description: "Percentage of packages that have not been paid via API"
    value_format_name: "percent_2"
    sql: DIV0(${count_packages_paid_manually}, ${count_packages});;
  }

  measure: percentage_of_packages_on_time {
    type: number
    group_label: "Pct Packages"
    description: "Percentage of packages that have been completed on time"
    value_format_name: "percent_2"
    sql: DIV0(${count_packages_on_time}, ${count_packages});;
  }

  measure: percentage_of_packages_initiated_on_time {
    type: number
    group_label: "Pct Packages"
    description: "Percentage of packages that has been initiated on time"
    value_format_name: "percent_2"
    sql: DIV0(${count_packages_initiated_on_time}, ${count_packages});;
  }

  measure: percentage_of_perfect_packages {
    type: number
    group_label: "Pct Packages"
    description: "Percentage of packages that has been successfully executed automatically and via API, completed and initiated on time"
    value_format_name: "percent_2"
    sql: DIV0(${count_perfect_packages}, ${count_packages});;
  }

  measure: percentage_of_retried_packages {
    type: number
    group_label: "Pct Packages"
    description: "Percentage of packages that contained at least one retried payment request"
    value_format_name: "percent_2"
    sql: DIV0(${count_retried_packages}, ${count_packages});;
  }

  #### Amount LC ####

  measure: sum_amount_lc {
    type: sum
    group_label: "Amount LC"
    value_format_name: decimal_2
    sql: ${amount} ;;
    description: "Total amount in local currency"
  }

  measure: amount_paid {
    type: sum
    group_label: "Amount LC"
    sql: case when ${status} = 'SUCCEEDED' then ${amount} end ;;
    description: "Total amount paid (where status was succeeded)"
  }

  #### Amount USD ####

  measure: sum_amount_usd {
    type: sum
    group_label: "Amount USD"
    value_format_name: usd
    sql: ${amount_usd} ;;
    description: "Total amount in USD"
  }

  measure: amount_usd_paid {
    type: sum
    group_label: "Amount USD"
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: case when ${status} = 'SUCCEEDED' then ${amount_usd} end ;;
    description: "Total amount paid in USD (where status was succeeded)"
  }

  #### Other ####

  measure: count_distinct_country {
    type: count_distinct
    sql: ${employment_country}  ;;
  }

  measure: max_request_completed_date {
    type: date
    description: "Last date when the request was completed"
    sql: max(${request_completed_date}) ;;
  }

  measure: max_request_initiated_date {
    type: date
    description: "Last date when the request was approved"
    sql: max(${request_initiated_date}) ;;
  }

  measure: max_request_execution_date {
    type: date
    description: "Last date when the request was executed"
    sql: max(${last_execution_date}) ;;
  }

  measure: max_request_created_date {
    type: date
    description: "Last date when the request was created"
    sql: max(${request_created_date}) ;;
  }

  measure: max_suceeded_request_created_date {
    type: string
    description: "Last date when the successful request was created"
    sql: max(case when ${status} in ('SUCCEEDED', 'PENDING') then ${request_created_date} end) ;;
  }

  measure: count_assignees {
    type: count_distinct
    description: "Count of unique assignee id"
    sql: ${assignee_id} ;;
  }

  measure: packages_per_assignee {
    type: number
    description: "division of packages by assignees"
    value_format_name: "decimal_2"
    sql: DIV0(${count_packages}, ${count_assignees}) ;;
  }

  measure: succeeded_packages_per_assignee {
    type: number
    description: "division of succeeded packages by assignees"
    value_format_name: "decimal_2"
    sql: DIV0(${count_packages_succeeded}, ${count_assignees}) ;;
  }

}
