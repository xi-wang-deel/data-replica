view: rpt_payroll_quality_by_contract {
  label: "payroll"
  sql_table_name:
   -- if dev -- dev_analytics.rpt_payroll.rpt_payroll_quality_by_contract
   -- if prod -- analytics.rpt_payroll.rpt_payroll_quality_by_contract
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:10/17/2024;;
## Updated date:10/17/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    hidden: yes
    description: "Primary key"
  }

  dimension: employment_payroll_event_id {
    type: number
    sql: ${TABLE}.employment_payroll_event_id ;;
    description: "Employment payroll event id"
  }

  dimension: employment_id {
    type: string
    sql: ${TABLE}.employment_id ;;
    description: "Reference to employment database"
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: "Hashed ID for the contract, used on Deel Platform"
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "Numerical contract ID from Deel platform"
  }

  dimension: worker_profile_id {
    type: number
    sql: ${TABLE}.worker_profile_id ;;
    description: "This is the profile id that corresponds to the contractor_profile_id of the relevant contract.
    For eor contracts, this shows the contractor_profile_id of the corresponding employee contract"
  }

  dimension: worker_user_id {
    type: number
    sql: ${TABLE}.worker_user_id ;;
    description: "The id associated with one of the users' profiles which can only be associated
    with a single user_id. This id is only used in the back-end of the app"
  }

  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}.payroll_event_id ;;
    description: "Reference to payroll event database"
  }

  dimension: payroll_legal_entity_id {
    type: number
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: "Reference to entity database"
  }

  dimension: payroll_organization_id {
    type: number
    sql: ${TABLE}.payroll_organization_id ;;
    description: "Organization of the payroll entity running the payroll cycle"
  }

  dimension: g2n_report_id {
    type: number
    sql: ${TABLE}.g2n_report_id ;;
    description: "Reference to G2N database"
  }

  dimension: payout_request_id {
    type: string
    sql: ${TABLE}.payout_request_id ;;
    description: "Reference to payout request database"
  }

  dimension: payout_package_id {
    type: string
    sql: ${TABLE}.payout_package_id ;;
    description: "Reference to payout package database"
  }

  dimension: third_party_id {
    type: string
    sql: ${TABLE}.third_party_id ;;
    description: "Third party table reference"
  }

  dimension: payslip_id {
    type: number
    sql: ${TABLE}.payslip_id ;;
    description: "Reference to payslips database"
  }

  dimension: payroll_package_id {
    type: number
    sql: ${TABLE}.payroll_package_id ;;
    description: "Reference to payroll package database"
  }

  dimension: contract_type_main {
    type: string
    sql: ${TABLE}.contract_type_main ;;
    description: "Main contract type:
    1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
    2. EOR
    3. GP
    4. HRIS
    5. PEO
    6. CMOD"
  }

  dimension: employee_status {
    type: string
    sql: ${TABLE}.employee_status ;;
    description: "active - An employee who is currently employed and actively working. No termination or leave status applied
    leaver - An employee who has left the company, marked with an end date in the payroll report and no longer included in future payroll cycles
    terminated - An employee whose employment has been officially ended by the company. Similar to a leaver but often used to denote a formal termination process and May involve specific procedures and documentation
    on_leave - An employee who is temporarily not working due to approved leave. May include various types of leave such as medical, parental, or unpaid leave.
    amended - An employee whose payroll details have been modified or corrected. Changes may include salary adjustments, corrections to personal details, etc.
    starter - A new employee who has recently joined the company"
  }

  dimension: payroll_cycle_reference {
    type: string
    sql: ${TABLE}.payroll_cycle_reference ;;
    description: "Payroll cycle name. It consists by the year and the type of payroll: weekly, bi-weekly, monthly, etc"
  }

  dimension: cycle_state {
    type: string
    sql: ${TABLE}.cycle_state ;;
    description: "The state of payroll. It could be OPEN, LOCKED or CLOSED"
  }

  dimension: payroll_event_type {
    type: string
    sql: ${TABLE}.payroll_event_type ;;
    description: "Indicates the type of payroll event"
  }

  dimension: experience_type {
    type: string
    sql: ${TABLE}.experience_type ;;
    description: "Identifies the type of experience (GP or EOR) these settings refer to"
  }

  dimension: cycle_action_state {
    type: string
    sql: ${TABLE}.cycle_action_state ;;
    description: "The state of payroll event that is reflected to GP clients"
  }

  dimension: payroll_payment_method {
    type: string
    sql: ${TABLE}.payroll_payment_method ;;
    description: "The entity responsible for paying the payroll, DEEL or the client themselves (SELF)"
  }

  dimension: payroll_organization_name {
    type: string
    sql: ${TABLE}.payroll_organization_name ;;
    description: "Name of organization of payroll entity running payroll cycle"
  }

  dimension: payroll_legal_entity_name {
    type: string
    sql: ${TABLE}.payroll_legal_entity_name ;;
    description: "Payroll legal entity name"
  }

  dimension: payroll_legal_entity_country_code {
    type: string
    sql: ${TABLE}.payroll_legal_entity_country_code ;;
    description: "Payroll legal entity country code in alpha-2 format"
  }

  dimension: payout_request_status {
    type: string
    sql: ${TABLE}.payout_request_status ;;
    description: "The status of the contract payout request"
  }

  dimension: payout_request_payment_timeliness {
    type: string
    sql: ${TABLE}.payout_request_payment_timeliness ;;
    description: "'on_time' - when last payment date is the due date
    'late' - when the last payment is after the due date
    'early' - when the last payment is before the due date
    'due_today' - there is no payment date and the due date is today
    'overdue' - there is no payment date and the due date is overdue
    'due_later' - there is no payment date and the due date is in the future
    'missing_due_date_and_not_paid' - there is no payment date and no due date
    'missing_due_date_and_paid' - there is a payment date, but no due date"
  }

  dimension: last_payslip_status {
    type: string
    sql: ${TABLE}.last_payslip_status ;;
    description: "A contract could have multiples payslip for the same cycle, usually multiples rejected and one published payslip.
    This field identify the status of the last payslip for a specific payroll cycle"
  }

  dimension: payroll_submission_status {
    type: string
    sql: ${TABLE}.payroll_submission_status ;;
    description: "Payroll submission status"
  }

  dimension: payroll_publishing_status {
    type: string
    sql: ${TABLE}.payroll_publishing_status ;;
    description: "Payroll publishing statue"
  }

  dimension: payroll_approval_status {
    type: string
    sql: ${TABLE}.payroll_approval_status ;;
    description: "Payroll approval status"
  }

  dimension: payslip_publishing_status {
    type: string
    sql: ${TABLE}.payslip_publishing_status ;;
    description: "The payslip publishing status can be:
    1. missing_calendar: there is no due date for the publication of the payslip in the calendar uploaded for the payroll cycle
    2. due_today: the payslip has not been published and the deadline is the current date
    3. overdue: the payslip has not been published and the deadline has not been met
    4. due_later: the payslip has not been published and the deadline is ahead of the current date
    5. on_time: the payslip was published on the expected date
    6. early: the payslip was published before the expected date
    7. late: the payslip was published after the expected date"
  }

  dimension: payment_request_status {
    type: string
    sql: ${TABLE}.payment_request_status ;;
    description: "Payment request status"
  }

  dimension: contract_payroll_quality {
    type: string
    sql: ${TABLE}.contract_payroll_quality ;;
    description: "The payroll quality by contract"
  }

  dimension: payroll_current_version {
    type: number
    sql: ${TABLE}.payroll_current_version ;;
    description: "Current version of the same payroll cycle"
  }

  dimension: base_salary {
    type: number
    sql: ${TABLE}.base_salary ;;
    description: "The base salary is the fixed amount of money that an employee earns before any additional compensation, such as bonuses, allowances, or overtime pay, is added"
  }

  dimension: gross_pay {
    type: number
    sql: ${TABLE}.gross_pay ;;
    description: "Gross pay is the total amount of money an employee earns in a pay period before any deductions are made. It includes the base salary plus any additional earnings such as bonuses, allowances, and other forms of compensation"
  }

  dimension: net_pay {
    type: number
    sql: ${TABLE}.net_pay ;;
    description: "Net pay, also known as take-home pay, is the amount of money an employee receives after all deductions have been made from the gross pay. These deductions can include taxes, social security contributions, health insurance premiums, and other statutory or voluntary deductions"
  }

  dimension: paid_through_deel {
    type: number
    sql: ${TABLE}.paid_through_deel ;;
    description: "Amount paid through Deel, whe Deel owns the workers payment"
  }

  dimension: not_paid_through_deel {
    type: number
    sql: ${TABLE}.not_paid_through_deel ;;
    description: "The amount of money an employee receives that is not paid through Deel"
  }

  dimension: employer_cost {
    type: number
    sql: ${TABLE}.employer_cost ;;
    description: "Employer total cost is the total expense incurred by the employer for an employee, including the gross salary, employer contributions, and any other additional costs such as bonuses or allowances."
  }

  dimension: funding_amount {
    type: number
    sql: ${TABLE}.funding_amount ;;
    description: "Funding amount refers to the total sum collected from clients to ensure that Deel can pay employees and cover liabilities on behalf of the client. This is particularly relevant for entities that are Pay through Deel"
  }

  dimension: payout_request_amount {
    type: number
    sql: ${TABLE}.payout_request_amount ;;
    description: "The payout request amount in local currency"
  }


  dimension: is_soft_gp_enabled {
    type: yesno
    sql: ${TABLE}.is_soft_gp_enabled ;;
    description: "Indicates that an entity payroll is processed by a third party"
  }

  dimension: has_embedded_payroll_enabled {
    type: yesno
    sql: ${TABLE}.has_embedded_payroll_enabled ;;
    description: "Boolean flag to identify if the payroll setting has embedded payroll enabled. Embedded payroll is an internal term for US Payroll. More information: https://wiki.deel.network/en/internal/pkb/Embedded-payroll/us-embedded-payroll"
  }

  dimension: has_g2n_blocking_errors {
    type: yesno
    sql: ${TABLE}.has_cycle_g2n_blocking_errors ;;
    description: "TRUE if the g2n report has at least one blocking error"
  }

  dimension: was_payroll_submission_late_more_than_2days {
    type: yesno
    group_label: "Payroll Timeliness Metrics"
    sql: ${TABLE}.was_payroll_submission_late_more_than_2days ;;
    description: "TRUE if the client payroll submission was later than 2 days compared to the expected submission date on the calendar"
  }

  dimension: has_payslip_published_ontime {
    type: yesno
    group_label: "Payroll Timeliness Metrics"
    sql: ${TABLE}.has_payslip_published_ontime ;;
    description: "Boolean flag indicates if the contract has payslips published ontime"
  }

  dimension: has_payslip_reuploaded_after_publishing_date {
    type: yesno
    group_label: "Accuracy Metrics"
    sql: ${TABLE}.has_payslip_reuploaded_after_publishing_date ;;
    description: "TRUE if the contract in that cycle has any payslip reuploaded after the expected publishing date"
  }

  dimension: has_payslip_deleted {
    type: yesno
    group_label: "Accuracy Metrics"
    sql: ${TABLE}.has_payslip_deleted ;;
    description: "TRUE if the contract in that cycle has any payslip deleted"
  }

  dimension: has_single_g2n_uploaded {
    type: yesno
    group_label: "Accuracy Metrics"
    sql: ${TABLE}.has_single_g2n_uploaded ;;
    description: "TRUE if the cycle only has one g2n report uploaded"
  }

  dimension: has_single_liability_uploaded {
    type: yesno
    group_label: "Accuracy Metrics"
    sql: ${TABLE}.has_single_liability_uploaded ;;
    description: "TRUE if the cycle only has one liability report uploaded"
  }

  dimension: was_rejected_by_client {
    type: yesno
    group_label: "Accuracy Metrics"
    sql: ${TABLE}.was_rejected_by_client ;;
    description: "TRUE if the cycle has any rejection from a client user"
  }

  dimension: was_payroll_reverted {
    type: yesno
    group_label: "Accuracy Metrics"
    sql: ${TABLE}.was_payroll_reverted ;;
    description: "TRUE if the cycle has any payroll revert timestamp"
  }

  dimension: was_payment_ontime {
    group_label: "Payroll Timeliness Metrics"
    type: yesno
    sql: ${TABLE}.was_payment_ontime ;;
    description: "Boolean flag indicates if the contract gets their payment ontime"
  }


  dimension_group: last_request_created {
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
    sql: ${TABLE}.last_request_created_at ;;
    description: "Last date when the payout request was created. The same payout request can be create multiples times by manual processes"
  }

  dimension_group: last_request_approved {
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
    sql: ${TABLE}.last_request_approved_at ;;
    description: "Last date when the payout request was approved"
  }

  dimension_group: last_request_payment_done {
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
    sql: ${TABLE}.last_request_payment_done_at ;;
    description: "Last date when the payout request was considered concluded."
  }

  dimension: has_g2n_generated_after_payroll_published {
    type: yesno
    sql: ${TABLE}.has_g2n_generated_after_payroll_published ;;
    description: "Boolean flag indicates if the contract has g2n generated after payroll published"
  }

  dimension: was_cycle_accurate {
    type: yesno
    sql: ${TABLE}.was_cycle_accurate ;;
    description: "Boolean flag indicates if the contract was process accurately in the payroll cycle"
  }

  dimension: was_rejected {
    type: yesno
    sql: ${TABLE}.was_rejected ;;
    description: "Whether the payroll cycle was rejected"
  }

  dimension: has_customer_contact {
    type: yesno
    group_label: "Accuracy Metrics"
    sql: ${TABLE}.has_customer_contact ;;
    description: "Boolean field indicates whether the client sent messages about this contract"
  }

  dimension_group: cycle_start {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.cycle_start_date ;;
    description: "Cycle start date. It represents the payroll cycle first day of work to consider for liabilities calculations (salary, wages and other liabilities)"
  }

  dimension_group: cycle_lock {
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
    sql: ${TABLE}.cycle_lock_at ;;
    description: "Payroll event lock date. Once the lock date is reached, no further adjustments or changes can be made to the data for that specific payroll cycle."
  }

  dimension_group: cycle_end {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.cycle_end_date ;;
    description: "Cycle end date. It represents the payroll cycle last day of work to consider for liabilities calculations (salary, wages and other liabilities)"
  }

  dimension_group: payout_request_due_date {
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
    sql: ${TABLE}.payout_request_due_date ;;
    description: "Expected date to pay the payout request"
  }

  dimension_group: expected_payslips_published_date {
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
    sql: ${TABLE}.expected_payslips_published_date ;;
    description: "Deadline for PRM to publish employee payslips"
  }

  dimension_group: expected_pay_date {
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
    sql: ${TABLE}.expected_pay_date ;;
    description: "Contract's expected pay date"
  }

  dimension_group: payroll_event_created {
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
    sql: ${TABLE}.payroll_event_created_at ;;
    description: "Date when the payroll cycle was created"
  }

  dimension_group: last_payslip_created {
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
    sql: ${TABLE}.last_payslip_created_at ;;
    description: "A contract could have multiples payslip for the same cycle, usually multiples rejected and one published payslip.
    This field shows the payslip creation date for the last payslip for a specific contract and payroll cycle"
  }

  dimension_group: last_payslip_published {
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
    sql: ${TABLE}.last_payslip_published_at ;;
    description: "A contract could have multiples payslip for the same cycle, usually multiples rejected and one published payslip.
    This field shows the payslip publishing date for the last payslip for a specific contract and payroll cycle"
  }

  dimension: count_g2n {
    type: number
    value_format_name: decimal_0
    sql: ${TABLE}.count_g2n ;;
    description: "Count number of total G2N"
  }

  dimension: count_g2n_content_changed {
    type: number
    group_label: "Accuracy Metrics"
    value_format_name: decimal_0
    sql: ${TABLE}.count_g2n_content_changed ;;
    description: "Count number G2N reports with content changed"
  }

  dimension: count_packages_rejected {
    type: number
    group_label: "Accuracy Metrics"
    value_format_name: decimal_0
    sql: ${TABLE}.count_packages_rejected ;;
    description: "Count number of payslips packages rejected"
  }

  dimension: count_liabilities_content_changed {
    type: number
    group_label: "Accuracy Metrics"
    value_format_name: decimal_0
    sql: ${TABLE}.count_liabilities_content_changed ;;
    description: "Count number of liability content changed"
  }

  dimension: payroll_submission_datediff {
    type: number
    group_label: "Payroll Timeliness Metrics"
    value_format_name: decimal_0
    sql: ${TABLE}.payroll_submission_datediff ;;
    description: "Date difference from last client submission date to expected submission date, if this number is positive then it was submitted late"
  }

  dimension: was_payroll_submission_late {
    type: yesno
    group_label: "Payroll Timeliness Metrics"
    sql: ${TABLE}.was_payroll_submission_late ;;
    description: "Boolean flag indicates if the payroll cycle was submitted late by client"
  }

  dimension: has_support_ticket_closed_after_publish {
    type: yesno
    group_label: "Accuracy Metrics"
    sql: ${TABLE}.has_support_ticket_closed_after_publish ;;
    description: "TRUE if the employee in cycle has a Zendesk support ticket closed after payslip is already published"
  }

  dimension_group: ticket_last_solved_or_closed {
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
    sql: ${TABLE}.ticket_last_solved_or_closed_at ;;
    description: "The last timestamp of when the support ticket was solved or closed"
  }

  dimension: was_payroll_approved_late {
    type: yesno
    group_label: "Payroll Timeliness Metrics"
    sql: ${TABLE}.was_payroll_approved_late ;;
    description: "TRUE if the cycle was approved late"

  }

  measure: count_deleted_g2n {
    type: sum
    value_format_name: decimal_0
    sql: ${TABLE}.count_deleted_g2n ;;
    description: "Count number of deleted G2N"
  }

  measure: count_g2n_after_payroll_published {
    type: sum
    value_format_name: decimal_0
    sql: ${TABLE}.count_g2n_after_payroll_published ;;
    description: "Count number of G2N generated after payroll has been published"
  }

  measure: count_rejection {
    type: sum
    value_format_name: decimal_0
    sql: ${TABLE}.count_rejection ;;
    description: "Count overall rejections"
  }

  dimension: count_rejected_by_client {
    type: number
    group_label: "Accuracy Metrics"
    value_format_name: decimal_0
    sql: ${TABLE}.count_rejected_by_client ;;
    description: "Count rejections by client"
  }

  dimension: count_rejection_ {
    type: number
    group_label: "Accuracy Metrics"
    value_format_name: decimal_0
    sql: ${TABLE}.count_rejected_by_client ;;
    description: "Count total rejections"
  }

  dimension: count_total_rejection {
    type: number
    group_label: "Accuracy Metrics"
    value_format_name: decimal_0
    sql: ${TABLE}.count_rejection ;;
    description: "Count total rejections"
  }

  measure: count_items_adjusted_on_payroll_report {
    type: sum
    value_format_name: decimal_0
    sql: ${TABLE}.count_items_adjusted_on_payroll_report ;;
    description: ""
  }

  measure: count_payslips_deleted_after_publishing {
    type: sum
    value_format_name: decimal_0
    sql: ${TABLE}.count_payslips_deleted_after_publishing ;;
    description: "Count payslips deleted after publishing"
  }

  measure: count_pcc_messages_per_contract {
    type: sum
    value_format_name: decimal_0
    sql: ${TABLE}.count_pcc_messages_per_contract ;;
    description: "Count pcc messages per contract"
  }

  measure: count_error_pcc_messages_per_contract {
    type: sum
    value_format_name: decimal_0
    sql: ${TABLE}.count_error_pcc_messages_per_contract ;;
    description: ""
  }

  dimension: contract_payroll_quality_v2 {
    type: string
    sql: ${TABLE}.contract_payroll_quality_v2 ;;
    description: "This is a work in progress of payroll quality by contract, will replace the current payroll quality framework once it is finalized"
  }

  dimension: payroll_external_timeliness {
    type: string
    sql: ${TABLE}.payroll_external_timeliness ;;
    description: "This describe the payroll external timeliness which is a part of v2 payroll quality by contract"
  }

  dimension: payroll_accuracy {
    type: string
    sql: ${TABLE}.payroll_accuracy ;;
    description: "This describe the payroll accuracy of the cycle which is a part of v2 payroll quality by contract"
  }

  dimension: liability_content_changed_2plus {
    type: yesno
    group_label: "Accuracy Metrics"
    sql: ${TABLE}.liability_content_changed_2plus ;;
    description: "TRUE if the count of liabilities reports with content changes is more than 2"
  }

  dimension: has_g2n_content_changed_2plus {
    type: yesno
    group_label: "Accuracy Metrics"
    sql: ${TABLE}.has_g2n_content_changed_2plus ;;
    description: "TRUE if the count of g2n content changes is more than 2 times"
  }

  dimension: has_no_qa_flags_before_publish {
    type: yesno
    sql: ${TABLE}.has_no_qa_flags_before_publish ;;
    description: "TRUE if the payroll cycle has no QA flags created before payroll publishing"
  }

  dimension: has_termination_completed_ontime {
    type: yesno
    sql: ${TABLE}.has_termination_completed_ontime ;;
    description: "TRUE if termination process task in PCC is completed before first payroll published timestamp"
  }

  dimension: has_timeoff_completed_ontime {
    type: yesno
    sql: ${TABLE}.has_timeoff_completed_ontime ;;
    description: "TRUE if the timeoff process task in PCC is completed before first payroll published timestamp"
  }

  dimension: has_datachange_completed_ontime {
    type: yesno
    sql: ${TABLE}.has_datachange_completed_ontime ;;
    description: "TRUE if the data changes task in PCC is completed before first payroll published timestamp"
  }

  dimension: was_rejected_by_client_2plus {
    type: yesno
    group_label: "Accuracy Metrics"
    sql: ${TABLE}.was_rejected_by_client_2plus ;;
    description: "TRUE if the payroll cycle was rejected by client >= 2 times"
  }

  dimension: was_payroll_published_ontime {
    type: yesno
    group_label: "Payroll Timeliness Metrics"
    sql: ${TABLE}.was_payroll_published_ontime ;;
    description: "TRUE if the payroll cycle last published at is on or before expected payroll published in payroll calendar"
  }

  dimension: was_payroll_not_published {
    type: yesno
    group_label: "Payroll Timeliness Metrics"
    sql: ${TABLE}.was_payroll_not_published ;;
    description: "TRUE if the payroll cycle has no published at timestamp but has at least one submitted cycle before"
  }

  dimension: was_payroll_published_late_1day_plus {
    type: yesno
    group_label: "Payroll Timeliness Metrics"
    sql: ${TABLE}.was_payroll_published_late_1day_plus ;;
    description: "TRUE if the payroll cycle is at least 1 day later than expected payroll published date, and the entity has at least one submitted cycle before"
  }

  dimension: rerun_driver {
    type: string
    sql: ${TABLE}.rerun_driver ;;
    description: "The drivers of the rerun if applicable. E.g, Deel Driven, or Client Driven"
  }

  dimension: cycle_rerun_driver {
    type: string
    sql: ${TABLE}.cycle_rerun_driver ;;
    description: "The rerun driver of the entire cycle, if the cycle has a balance split between Client and Deel rerun it will be marked as Neutral"
  }

  dimension: was_payroll_published_ontime_quality {
    type: yesno
    sql: ${TABLE}.was_payroll_published_ontime_check ;;
    description: "The actual payroll published ontime flag with conditions for final quality evaluation."
  }

  dimension: count_variances_post_approval {
    type: number
    sql: ${TABLE}.count_variances_post_approval ;;
    description: "The number of Net Pay variances that were created post first payroll approval"
  }

  dimension: has_net_pay_variance_post_approval {
    type: yesno
    sql: ${TABLE}.has_net_pay_variance_post_approval ;;
    description: "TRUE if the employee has Net Pay variance created post first payroll approval"
  }

  dimension: prm_assigned_email {
    type: string
    sql: ${TABLE}.prm_assigned_email ;;
    description: "List of PRM assigned emails, seperated by ','"
  }

  dimension: prm_assigned_name {
    type: string
    sql: ${TABLE}.prm_assigned_name ;;
    description: "List of PRM assigned names, seperated by ','"
  }

  dimension: count_rejection_events {
    type: number
    sql: ${TABLE}.count_rejection_events ;;
    description: "Count the nunber of rejection events from payroll event steps"
  }

  dimension: was_payroll_cycle_approved {
    type: yesno
    sql: ${TABLE}.was_payroll_cycle_approved ;;
    description: "TRUE if there is a payroll cycle approval timestamp, FALSE if cycle was never approved"
  }

  dimension: has_payroll_component_enabled {
    type: yesno
    sql: ${TABLE}.has_payroll_component_enabled ;;
    description: "The boolean flagged if the cycle has payroll component enabled or not"
  }

  dimension: is_sgp_insource_org {
    type: yesno
    sql: ${TABLE}.is_sgp_insource_org ;;
    description: "TRUE to identify metrics related to organization with SGP Insource tag name in admin"
  }

  dimension: is_paygroup_org {
    type: yesno
    sql: ${TABLE}.is_paygroup_org ;;
    description: "TRUE to identify metrics related to organization with Pay Group tags in admin"
  }

  dimension: has_payslip_published_ontime_justified {
    type: yesno
    sql: ${TABLE}.has_payslip_published_ontime_justified ;;
    description: "If the cycle was approved late then the payslips is justified to be ontime even if it was late"
  }


  dimension_group: first_payroll_component_enabled {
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
    sql: ${TABLE}.first_payroll_component_enabled_at ;;
    description: "The timestamp of the first time the entity is mapped to a payroll component"
  }

  measure: count_payroll_cycles_drilldown {
    type: count_distinct
    sql: ${TABLE}.payroll_event_id ;;
    description: "Count distinct payroll cycles with drill down on contract level"
    drill_fields: [detail*]
  }

  measure: count_contracts_in_cycles {
    type: count_distinct
    sql: ${TABLE}.employment_payroll_event_id ;;
    description: "Count distinct contracts in cycles with drill down on contract level"
    drill_fields: [detail*]
  }

  measure: count_payroll_cycles {
    type: count_distinct
    sql: ${TABLE}.payroll_event_id ;;
    description: "Count distinct payroll cycles"
    drill_fields: [cycle_details*]
  }

  measure: count_payroll_cycles_with_late_payments {
    type: count_distinct
    group_label: "Bad Cycles"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Count distinct payroll cycles with any late payments"
    filters: [ was_payment_ontime: "no"]
    drill_fields: [cycle_details*]
  }

  measure: count_payroll_cycles_with_payslip_deleted {
    type: count_distinct
    group_label: "Bad Cycles"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Count distinct payroll cycles with any deleted payslip"
    filters: [ has_payslip_deleted: "yes"]
    drill_fields: [cycle_details*]
  }

  measure: count_payroll_cycles_with_customers_issue {
    type: count_distinct
    group_label: "Bad Cycles"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Count distinct payroll cycles with any customer issues"
    filters: [ has_customer_contact: "yes"]
    drill_fields: [cycle_details*]
  }

  measure: count_payroll_cycles_liability_content_changed_2plus {
    type: count_distinct
    group_label: "Bad Cycles"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Count distinct payroll cycles with liability report contents changed more than 2 times"
    filters: [ liability_content_changed_2plus: "yes"]
    drill_fields: [cycle_details*]
  }

  measure: count_payroll_cycles_g2n_content_changed_2plus {
    type: count_distinct
    group_label: "Bad Cycles"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Count distinct payroll cycles with g2n report contents changed more than 2 times"
    filters: [has_g2n_content_changed_2plus: "yes"]
    drill_fields: [cycle_details*]
  }

  measure: count_payroll_cycles_rejected_by_client_2plus {
    type: count_distinct
    group_label: "Bad Cycles"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Count distinct payroll cycles that were rejected by client more than 2 times"
    filters: [was_rejected_by_client_2plus: "yes"]
    drill_fields: [cycle_details*]
  }

  measure: count_payroll_cycles_not_published {
    type: count_distinct
    group_label: "Bad Cycles"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Count distinct payroll cycles that were not published though the entity has at least one submitted cycle before"
    filters: [was_payroll_not_published: "yes"]
    drill_fields: [cycle_details*]
  }

  measure: count_payroll_cycles_submitted_later_than_2_days {
    type: count_distinct
    group_label: "Satisfactory Cycles"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Count distinct payroll cycles with submission later than 2 days"
    filters: [ was_payroll_submission_late_more_than_2days: "yes"]
    drill_fields: [cycle_details*]
  }

  measure: count_payroll_cycles_reverted {
    type: count_distinct
    group_label: "Satisfactory Cycles"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Count distinct payroll cycles that were reverted at least once"
    filters: [ was_payroll_reverted: "yes"]
    drill_fields: [cycle_details*]
  }

  measure: count_payroll_cycles_rejected_by_client_once {
    type: count_distinct
    group_label: "Satisfactory Cycles"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Count distinct payroll cycles that were rejected by client once"
    filters: [ count_rejected_by_client: "1"]
    drill_fields: [cycle_details*]
  }

  measure: count_payroll_cycles_late_payslips_published {
    type: count_distinct
    group_label: "Satisfactory Cycles"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Count distinct payroll cycles that were rejected by client once"
    filters: [ payslip_publishing_status: "late, overdue"]
    drill_fields: [cycle_details*]
  }

  measure: count_payroll_cycles_reuploaded_payslip {
    type: count_distinct
    group_label: "Satisfactory Cycles"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Count distinct payroll cycles that reuploaded payslip after publishing date"
    filters: [ has_payslip_reuploaded_after_publishing_date: "yes"]
    drill_fields: [cycle_details*]
  }

  measure: count_payroll_cycles_g2n_changed_once {
    type: count_distinct
    group_label: "Satisfactory Cycles"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Count distinct payroll cycles that g2n content changed once"
    filters: [ count_g2n_content_changed: "1"]
    drill_fields: [cycle_details*]
  }

  measure: count_payroll_cycles_g2n_changed_once_deel_driven {
    type: count_distinct
    group_label: "Satisfactory Cycles"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Count distinct payroll cycles that g2n content changed once"
    filters: [ count_g2n_content_changed: "1",
              cycle_rerun_driver: "Deel Driven"
    ]
    drill_fields: [cycle_details*]
  }

  measure: count_cycles_ticket_closed_post_publish {
    type: count_distinct
    group_label: "Satisfactory Cycles"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Count distinct payroll cycles that have any support ticket closed after payslip publishing"
    filters: [ has_support_ticket_closed_after_publish: "yes"]
    drill_fields: [cycle_details*]
  }

  measure: count_cycles_liability_content_changed_once {
    type: count_distinct
    group_label: "Satisfactory Cycles"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Count distinct payroll cycles that have liability report content changed one time"
    filters: [ count_liabilities_content_changed: "1"]
    drill_fields: [cycle_details*]
  }

  measure: count_cycles_g2n_content_changed {
    type: number
    sql: ${count_payroll_cycles_g2n_changed_once} + ${count_payroll_cycles_g2n_content_changed_2plus} ;;
    description: "Count distinct payroll cycles that have any g2n report content changed"
  }

  measure: count_cycles_g2n_content_changed_deel_driven {
    type: number
    sql: ${count_payroll_cycles_g2n_changed_once_deel_driven} + ${count_payroll_cycles_g2n_content_changed_2plus} ;;
    description: "Count distinct payroll cycles that have any g2n report content changed that ONLY driven by Deel"
  }

  measure: count_cycles_submitted_1_day_late {
    type: count_distinct
    group_label: "Satisfactory Cycles"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Count distinct payroll cycles that were submitted 1 day later than expected submission date"
    filters: [ payroll_submission_datediff: "1"]
    drill_fields: [cycle_details*]
  }

  measure: count_cycles_payslips_package_rejected_once {
    type: count_distinct
    group_label: "Satisfactory Cycles"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Count distinct payroll cycles with payslips package rejected once"
    filters: [ count_packages_rejected: "1"]
    drill_fields: [cycle_details*]
  }

  measure: count_cycles_published_late_1day_plus {
    type: count_distinct
    group_label: "Satisfactory Cycles"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Count distinct payroll cycles with payroll published late 1 day or later"
    filters: [ was_payroll_published_late_1day_plus: "yes"]
    drill_fields: [cycle_details*]
  }

  measure: count_inaccurate_payslips {
    type: count_distinct
    sql: ${TABLE}.payslip_id ;;
    filters: [has_net_pay_variance_post_approval: "yes", rerun_driver: "-Both,-Client Driven"]
    drill_fields: [payroll_event_id,cycle_start_date,cycle_end_date, payroll_legal_entity_id, payroll_legal_entity_name,contract_oid,count_variances_post_approval, rerun_driver]
  }

  measure: count_payroll_cycles_with_payslip_published_ontime_justified {
    type: count_distinct
    group_label: "Perfect Cycles"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Count distinct payroll cycles with payslip published ontime justified"
    filters: [ has_payslip_published_ontime_justified: "yes"]
    drill_fields: [cycle_details*]
  }

  measure: count_payroll_cycles_with_payslip_published_ontime {
    type: count_distinct
    group_label: "Perfect Cycles"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Count distinct payroll cycles with payslip published ontime without payroll approval justify"
    filters: [ has_payslip_published_ontime: "yes"]
    drill_fields: [cycle_details*]
  }

  measure: count_payroll_cycles_not_rejected_by_client {
    type: count_distinct
    group_label: "Perfect Cycles"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Count distinct payroll cycles without any client rejection"
    filters: [ was_rejected_by_client: "no"]
    drill_fields: [cycle_details*]
  }

  measure: count_payroll_cycles_payment_ontime {
    type: count_distinct
    group_label: "Perfect Cycles"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Count distinct payroll cycles with payment ontime"
    filters: [ was_payment_ontime: "yes"]
    drill_fields: [cycle_details*]
  }

  measure: count_payroll_cycles_with_single_g2n_uploaded {
    type: count_distinct
    group_label: "Perfect Cycles"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Count distinct payroll cycles with single g2n uploaded"
    filters: [ has_single_g2n_uploaded: "yes"]
    drill_fields: [cycle_details*]
  }

  measure: count_payroll_cycles_with_single_liability_uploaded {
    type: count_distinct
    group_label: "Perfect Cycles"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Count distinct payroll cycles with single liability upload"
    filters: [ has_single_liability_uploaded: "yes"]
    drill_fields: [cycle_details*]
  }

  measure: count_payroll_cycles_published_ontime {
    type: count_distinct
    group_label: "Perfect Cycles"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Count distinct payroll cycles that were published ontime"
    filters: [ was_payroll_published_ontime: "yes"]
    drill_fields: [cycle_details*]
  }

  measure: count_payroll_cycles_published_ontime_justified {
    type: count_distinct
    group_label: "Perfect Cycles"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Count distinct payroll cycles that were published ontime considering the v3 quality conditions"
    filters: [ was_payroll_published_ontime_quality: "yes"]
    drill_fields: [cycle_details*]
  }

  measure: count_payslips {
    type: count_distinct
    group_label: "PIM Scorecard"
    sql: ${TABLE}.payslip_id ;;
    description: "Count distinct payslips"
    drill_fields: [payslip_id, payroll_event_id, cycle_start_date, cycle_end_date, payroll_legal_entity_name, payroll_legal_entity_id, payslip_publishing_status]
  }

  measure: count_cycles_less_than_2rejects {
    type: count_distinct
    group_label: "PIM Scorecard"
    sql: ${TABLE}.payroll_event_id ;;
    filters: [count_rejection_: "<2"]
    description: "Count distinct cycles with less than 2 rejections"
    drill_fields: [ payroll_event_id, cycle_start_date, cycle_end_date, payroll_legal_entity_name, payroll_legal_entity_id, derived_payroll_quality_by_cycle_v2.payroll_cycle_quality, count_rejection_]
  }

  set: detail {
    fields: [
      payroll_event_id,
      payroll_legal_entity_id,
      payroll_legal_entity_name,
      payroll_legal_entity_country_code,
      cycle_start_date,
      cycle_end_date,
      experience_type,
      payroll_event_type,
      contract_oid,
      net_pay,
      was_payroll_submission_late_more_than_2days,
      was_payment_ontime,
      has_customer_contact,
      has_payslip_deleted,
      payroll_external_timeliness,
      payroll_accuracy,
      contract_payroll_quality_v2
    ]
  }

  set: cycle_details {
    fields: [
      payroll_event_id,
      payroll_legal_entity_id,
      payroll_legal_entity_name,
      payroll_legal_entity_country_code,
      cycle_start_date,
      cycle_end_date,
      experience_type,
      payroll_event_type,
      derived_payroll_quality_by_cycle_v2.payroll_cycle_quality
    ]
  }


#}

}
