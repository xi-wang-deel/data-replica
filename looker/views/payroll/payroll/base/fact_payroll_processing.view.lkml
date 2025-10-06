view: fact_payroll_processing {
  label: "payroll"
  sql_table_name:
   -- if dev -- dev_analytics.payroll.fact_payroll_processing
   -- if prod -- analytics.payroll.fact_payroll_processing
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:08/27/2024;;
## Updated date:08/27/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: employment_payroll_event_id {
    type: number
    sql: ${TABLE}.employment_payroll_event_id ;;
    description: "Primary key"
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

  dimension: payroll_settings_id {
    type: string
    sql: ${TABLE}.payroll_settings_id ;;
    description: "Reference to payroll settings (payroll group)"
  }

  dimension: payroll_legal_entity_id {
    type: string
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: "ID of the legal entity handling the payroll for this contract"
  }

  dimension: client_legal_entity_id {
    type: string
    sql: ${TABLE}.client_legal_entity_id ;;
    description: "Reference to entity database"
  }

  dimension: payroll_organization_id {
    type: string
    sql: ${TABLE}.payroll_organization_id ;;
    description: "It is the ID of the organization of the legal entity handling the payroll for this contract"
  }

  dimension: client_organization_id {
    type: string
    sql: ${TABLE}.client_organization_id ;;
    description: "Organization ID of the legal entity that the worker is doing the work for. Always shows the client LE entity that the contract is associated with for all contract types."
  }

  dimension: g2n_report_id {
    type: string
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
    type: string
    sql: ${TABLE}.payslip_id ;;
    description: "Reference to payslips database"
  }

  dimension: payroll_package_id {
    type: string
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

  dimension: payroll_settings_name {
    type: string
    sql: ${TABLE}.payroll_settings_name ;;
    description: "The name of payroll settings (payroll group)"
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
    description: "Name of the organization of the legal entity handling the payroll for this contract"
  }

  dimension: client_organization_name {
    type: string
    sql: ${TABLE}.client_organization_name ;;
    description: "Organization name of the legal entity that the worker is doing the work for. Always shows the client LE entity that the contract is associated with for all contract types."
  }

  dimension: payroll_legal_entity_name {
    type: string
    sql: ${TABLE}.payroll_legal_entity_name ;;
    description: "Name of the legal entity handling the payroll for this contract"
  }

  dimension: client_legal_entity_name {
    type: string
    sql: ${TABLE}.client_legal_entity_name ;;
    description: "Legal entity name that the worker is doing the work for. Always shows the client LE entity that the contract is associated with for all contract types."
  }

  dimension: payroll_legal_entity_country_code {
    type: string
    sql: ${TABLE}.payroll_legal_entity_country_code ;;
    description: "country code in alpha-2 format of the legal entity handling the payroll for this contract"
  }

  dimension: client_legal_entity_country_code {
    type: string
    sql: ${TABLE}.client_legal_entity_country_code ;;
    description: "Alpha-2 format country code of the legal entity that the worker is doing the work for. Always shows the client LE entity that the contract is associated with for all contract types."
  }

  dimension: payout_request_currency_code {
    type: string
    sql: ${TABLE}.payout_request_currency_code ;;
    description: "country code in alpha-2 format of the contract payout request"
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

  dimension: payroll_current_version {
    type: number
    sql: ${TABLE}.payroll_current_version ;;
    description: "Current version of the same payroll cycle"
  }

  dimension: net_pay_ {
    type: number
    sql: ${TABLE}.net_pay ;;
    description: "Take home payment"
  }

  dimension: payroll_last_step_state {
    type: string
    sql: ${TABLE}.payroll_last_step_state ;;
    description: "Last payroll cycle step coming from public.payroll_event_steps data source. Only applies to PEO and GP cycles"
  }

  dimension: g2n_validation_category {
    type: string
    sql: ${TABLE}.g2n_validation_category ;;
    description: "Type of cycle G2N validation at contract level information. Only applies to GP and PEO payroll cycles and  it will be null for contracts without discrepancies between client payroll report and deel g2n report"
  }

  dimension: is_cycle_missing_payroll_package {
    type: yesno
    group_label: "YES/NO Fields"
    sql: ${TABLE}.is_cycle_missing_payroll_package ;;
    description: "TRUE value means the contract cycle doesn't have a payroll package"
  }

  dimension: is_cycle_missing_payroll_step {
    type: yesno
    group_label: "YES/NO Fields"
    sql: ${TABLE}.is_cycle_missing_payroll_step ;;
    description: "TRUE value means the contract cycle doesn't have a payroll at least one step"
  }

  dimension: is_contract_in_client_payroll_report {
    type: yesno
    group_label: "YES/NO Fields"
    sql: ${TABLE}.is_contract_in_client_payroll_report ;;
    description: "TRUE value means the contract is in client payroll report. Only relevant for GP and PEO, for EOR all records show FALSE value"
  }

  dimension: is_cycle_missing_g2n_report {
    type: yesno
    group_label: "YES/NO Fields"
    sql: ${TABLE}.is_cycle_missing_g2n_report ;;
    description: "TRUE value means the contract cycle doesn't have a Deel G2N report generated"
  }

  dimension: has_cycle_g2n_blocking_errors {
    type: yesno
    group_label: "YES/NO Fields"
    sql: ${TABLE}.has_cycle_g2n_blocking_errors ;;
    description: "TRUE value means the contract cycle has a Deel G2N report generated but with blocking errors"
  }

  dimension: is_soft_gp_enabled {
    type: yesno
    group_label: "YES/NO Fields"
    sql: ${TABLE}.is_soft_gp_enabled ;;
    description: "Indicates that an entity payroll is processed by a third party"
  }

  dimension: has_embedded_payroll_enabled {
    type: yesno
    group_label: "YES/NO Fields"
    sql: ${TABLE}.has_embedded_payroll_enabled ;;
    description: "Boolean flag to identify if the payroll setting has embedded payroll enabled. Embedded payroll is an internal term for US Payroll. More information: https://wiki.deel.network/en/internal/pkb/Embedded-payroll/us-embedded-payroll"
  }

  dimension: has_g2n_blocking_errors {
    type: yesno
    group_label: "YES/NO Fields"
    sql: ${TABLE}.has_g2n_blocking_errors ;;
    description: "TRUE if the g2n report has at least one blocking error"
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

  dimension: is_payslip_published_on_time {
    type: yesno
    group_label: "YES/NO Fields"
    sql: ${TABLE}.is_payslip_published_on_time ;;
    description: "TRUE if the payslip on time (in the expected day) or early (before the expected day)"
  }

  dimension_group: cycle_start {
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
    datatype: datetime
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
    datatype: datetime
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.cycle_end_date ;;
    description: "Cycle end date. It represents the payroll cycle last day of work to consider for liabilities calculations (salary, wages and other liabilities)"
  }

  dimension_group: payout_request_due {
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


##################
#----MEASURES----#
##################

#{

  measure: count_contracts {
    type: count_distinct
    sql: ${contract_oid} ;;
    description: "Count distinct contracts"
  }

  measure: base_salary {
    type: sum
    sql: ${TABLE}.base_salary ;;
    description: "The base salary is the fixed amount of money that an employee earns before any additional compensation, such as bonuses, allowances, or overtime pay, is added"
  }

  measure: gross_pay {
    type: sum
    sql: ${TABLE}.gross_pay ;;
    description: "Gross pay is the total amount of money an employee earns in a pay period before any deductions are made. It includes the base salary plus any additional earnings such as bonuses, allowances, and other forms of compensation"
  }

  measure: net_pay {
    type: sum
    sql: ${TABLE}.net_pay ;;
    description: "Net pay, also known as take-home pay, is the amount of money an employee receives after all deductions have been made from the gross pay. These deductions can include taxes, social security contributions, health insurance premiums, and other statutory or voluntary deductions"
  }

  measure: paid_through_deel {
    type: sum
    sql: ${TABLE}.paid_through_deel ;;
    description: "Amount paid through Deel, where Deel owns the workers payment"
  }

  measure: not_paid_through_deel {
    type: sum
    sql: ${TABLE}.not_paid_through_deel ;;
    description: "Amount NOT paid through Deel, e.g, SELF payment by client"
  }

  measure: employer_cost {
    type: sum
    sql: ${TABLE}.employer_cost ;;
    description: "Employer total cost is the total expense incurred by the employer for an employee, including the gross salary, employer contributions, and any other additional costs such as bonuses or allowances."
  }

  measure: funding_amount {
    type: sum
    sql: ${TABLE}.funding_amount ;;
    description: "Funding amount refers to the total sum collected from clients to ensure that Deel can pay employees and cover liabilities on behalf of the client. This is particularly relevant for entities that are Pay through Deel"
  }

  measure: payout_request_amount {
    type: sum
    sql: ${TABLE}.payout_request_amount ;;
    description: "The payout request amount in local currency"
  }

  measure: max_payslip_date {
    type: date
    sql: max(${last_payslip_created_date}) ;;
  }


#}

}
