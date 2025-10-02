view: dim_eor_contracts {
  sql_table_name:
    -- if dev -- dev_analytics.eor.dim_eor_contracts
    -- if prod -- analytics.eor.dim_eor_contracts
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ALAIN_ALAFRIZ' ;;
## Created date:11/30/23;;
## Updated date:01/17/24;;
## Description:'This model consolidates all data that exists at EOR Contract granularity';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: eor_contract_id {
    primary_key: yes
    type: number
    group_label: "IDs"
    description: "Primary key for eor contract"
    sql: ${TABLE}.eor_contract_id ;;
  }

  dimension: active_eor_sow_id {
    type: number
    hidden: yes
    description: "ID of the contract's active SOW (foreign key to fact_eor_sow table)."
    sql: ${TABLE}.active_eor_sow_id ;;

  }

  dimension: contract_id {
    type: number
    group_label: "IDs"
    description: "Link to contracts table where contract_type = 'eor'"
    sql: ${TABLE}.contract_id ;;

  }

  dimension: contract_oid {
    type: string
    group_label: "Contract Core Info"
    description: "Hashed ID for the EOR contract, used on Deel Platform."
    sql: ${TABLE}.contract_oid ;;

  }

  dimension: employee_contract_id {
    hidden: yes
    type: number
    description: "Link to contracts table where contract_type = 'employee'. ID of contract between EOR (usually Deel) and employee"
    sql: ${TABLE}.eor_employee_contract_id ;;

  }

  dimension: employee_contract_oid {
    hidden: yes
    type: string
    description: "Hashed ID for the employee's contract, used on Deel Platform."
    sql: ${TABLE}.eor_employee_contract_oid ;;

  }

  dimension: employee_profile_id {
    type: number
    group_label: "IDs"
    description: "Link to profile table for the profile of the employee"
    sql: ${TABLE}.worker_profile_id ;;

  }

  dimension: eor_id {
    type: number
    group_label: "IDs"
    description: "Link to eors table"
    sql: ${TABLE}.eor_id ;;

  }

  dimension: organization_id {
    type: number
    group_label: "Organization"
    description: "ID representing the organization associated with the contract."
    sql: ${TABLE}.organization_id ;;

  }

  dimension: client_legal_entity_id {
    type: number
    group_label: "IDs"
    description: "Client legal entity ID"
    sql: ${TABLE}.client_legal_entity_id ;;

  }

  dimension: country_data_version_id {
    hidden: yes
    type: number
    description: "ID representing the version of country-specific data for the contract."
    sql: ${TABLE}.country_data_version_id ;;

  }

  dimension: refund_client_method_id {
    hidden: yes
    type: number
    description: "ID of a deposit refund method selected by a client. Link to client methods table"
    sql: ${TABLE}.refund_client_method_id ;;

  }

  dimension: employee_personal_id {
    type: string
    hidden: yes
    description: "Employee Personal ID"
    sql: ${TABLE}.employee_personal_id ;;

  }

  dimension: status {
    type: string
    group_label: "Contract Core Info"
    description: "Current contract status. One of the following values:

    | status                        | description                                |
    |-------------------------------|--------------------------------------------|
    | new                           | Contract is new                            |
    | onboarding                    | Contract is onboarding                     |
    | under_review                  | Contract is under review                   |
    | processing_payment            | Contract is processing payment             |
    | in_progress                   | Contract is in progress                    |
    | awaiting_deposit_payment      | Contract is awaiting deposit payment       |
    | waiting_for_employee_contract | Contract is waiting for employee contract  |
    | waiting_for_client_payment    | Contract is waiting for client payment     |
    | waiting_for_eor_sign          | Contract is waiting for EOR signature      |
    | waiting_for_contractor_sign   | Contract is waiting for contractor sign    |
    | waiting_for_employee_sign     | Contract is waiting for employee signature |
    | waiting_for_client_sign       | Contract is waiting for client signature   |
    | completed                     | Contract is completed                      |
    | user_cancelled                | Contract has been cancelled by the user    |
    | rejected                      | Contract has been rejected                 |"
    sql: ${TABLE}.status ;;

  }

  dimension: compensation_currency {
    type: string
    group_label: "Contract Core Info"
    description: "Payment currency of the contract"
    sql: ${TABLE}.compensation_currency ;;

  }

  dimension: timezone {
    hidden: yes
    type: string
    description: "Contract timezone"
    sql: ${TABLE}.timezone ;;

  }

  dimension: eor_type {
    type: string
    group_label: "EOR Entity details"
    description: "Type of EOR (Employer of Record)."
    sql: ${TABLE}.eor_type ;;

  }

  dimension: eor_type_order {
    hidden: yes
    type: number
    description: "Order assigned based on EOR type. 0 = deel, 1 = partner, 2 = affiliate, 3 = exclusivity"
    sql: ${TABLE}.eor_type_order ;;

  }

  dimension: contract_admin_dash_link {
    type: string
    group_label: "Admin Links"
    description: "Link to the contract on the admin dashboard."
    sql: ${TABLE}.admin_dash_link ;;
    html:
          <a href="{{ value }}" target="_blank">
            <img src="http://www.google.com/s2/favicons?domain=admin.deel.network" height="16" width="16" style="vertical-align: middle;">
            <span>{{ value }}</span>
          </a>
         ;;
    label: "Contract Admin Dashboard Link"
  }

  dimension: employee_contract_admin_dash_link {
    type: string
    group_label: "Admin Links"
    description: "Link to the employee's contract on the admin dashboard."
    sql: ${TABLE}.eor_employee_contract_admin_dash_link ;;
    html:
          <a href="{{ value }}" target="_blank">
            <img src="http://www.google.com/s2/favicons?domain=admin.deel.network" height="16" width="16" style="vertical-align: middle;">
            <span>{{ value }}</span>
          </a>
         ;;
    label: "Employee Contract Admin Dashboard Link"
  }

  dimension: organization_name {
    type: string
    group_label: "Organization"
    description: "Name of the organization associated with the contract."
    sql: ${TABLE}.company_name ;;

  }

  dimension: employment_country {
    type: string
    group_label: "Contract Core Info"
    description: "Country of employment"
    sql: ${TABLE}.employment_country ;;

  }

  dimension: employment_country_name {
    type: string
    group_label: "Contract Core Info"
    description: "Name of the country of employment"
    sql: ${TABLE}.employment_country_full_name ;;

  }

  dimension: deel_region {
    type: string
    group_label: "Contract Core Info"
    description: "Deel region where the contract is active."
    sql: ${TABLE}.employment_country_deel_region ;;

  }

  dimension: employment_state {
    type: string
    group_label: "Contract Core Info"
    description: "State of employment"
    sql: ${TABLE}.employment_state_final ;;

  }

  dimension: employment_state_name {
    type: string
    group_label: "Contract Core Info"
    description: "Full name of state of employment. Only applicable to Canada."
    sql: ${TABLE}.employment_state_name ;;

  }

  dimension: quote_rejection_reason {
    type: string
    group_label: "Quote Info"
    description: "Reason for rejecting the EOR quote"
    sql: ${TABLE}.quote_rejection_reason ;;

  }

  dimension: first_rejection_type {
    type: string
    group_label: "Quote Info"
    description: "Type of the first EOR quote rejection (Rejected by client vs. Rejected by Deel)"
    sql: ${TABLE}.first_rejection_type ;;

  }

  dimension: first_rejection_reason {
    type: string
    group_label: "Quote Info"
    description: "Reason for the first EOR quote rejection."
    sql: ${TABLE}.first_rejection_reason ;;

  }

  dimension: first_rejection_message {
    type: string
    group_label: "Quote Info"
    description: "Detailed reason the first EOR quote rejection."
    sql: ${TABLE}.first_rejection_message ;;

  }

  dimension: created_date_category {
    type: string
    group_label: "Contract Milestones"
    description: "Date in 'yyyy-mm-dd' format if contract was created less than 30 days ago, otherwise it returns '30 days +'"
    sql: ${TABLE}.created_date_category ;;

  }

  dimension: quote {
    hidden: yes
    type: string
    description: "Quote pdf file name"
    sql: ${TABLE}.quote ;;

  }

  dimension: ea_request_changes_reason {
    hidden: yes
    type: string
    description: "Reason why client rejected/requested changes to employee agreement"
    sql: ${TABLE}.ea_request_changes_reason ;;

  }

  dimension: ending_type {
    hidden: yes
    type: string
    description: "TO BE DEPRECATED. Old termination field"
    sql: ${TABLE}.ending_type ;;

  }

  dimension: ending_info_reason {
    hidden: yes
    type: string
    description: "TO BE DEPRECATED. Old termination field"
    sql: ${TABLE}.ending_info_reason ;;

  }

  dimension: ending_approval_status {
    hidden: yes
    type: string
    description: "TO BE DEPRECATED. Old termination field"
    sql: ${TABLE}.ending_approval_status ;;

  }

  dimension: cancellation_reason {
    type: string
    group_label: "Termination Info"
    description: "A broad reason for contract onboarding cancellation."
    sql: ${TABLE}.cancellation_reason ;;

  }

  dimension: cancellation_message {
    type: string
    group_label: "Termination Info"
    description: "A detailed reasoning (free text) behind contract onboarding cancellation."
    sql: ${TABLE}.cancellation_message ;;

  }

  dimension: sow_status {
    type: string
    group_label: "SOW Info"
    description: "Current status of the SOW record."
    sql: ${TABLE}.sow_status ;;

  }

  dimension: scope {
    type: string
    group_label: "SOW Info"
    description: "Job scope"
    sql: ${TABLE}.scope ;;

  }

  dimension: job_title {
    type: string
    group_label: "SOW Info"
    description: "Job title"
    sql: ${TABLE}.job_title ;;

  }

  dimension: employee_legal_name {
    type: string
    group_label: "Worker Info"
    sql:
      case
        when ${organization_id} = '3536' then sha2(${TABLE}.worker_name, 224)
        else ${TABLE}.worker_name
      end ;;
    description: "Employee full name"
  }

  dimension: employee_email {
    type: string
    hidden: yes
    sql:
      case
         when ${organization_id} = '3536' then sha2(${TABLE}.worker_email, 224)
        else ${TABLE}.worker_email
      end
     ;;
    description: "Employee email"
  }

  dimension: employee_address {
    type: string
    hidden: yes
    sql:
      case
         when ${organization_id} = '3536' then sha2(${TABLE}.employee_address, 224)
        else ${TABLE}.employee_address
      end  ;;
    description: "Employee full address"
  }

  dimension: employee_nationality {
    type: string
    group_label: "Worker Info"
    description: "Employee nationality"
    sql: ${TABLE}.worker_citizen_country ;;

  }

  dimension: employment_type {
    type: string
    group_label: "Contract Core Info"
    description: "Part or full time"
    sql: ${TABLE}.employment_type ;;

  }

  dimension: employee_qualification {
    type: string
    group_label: "Worker Info"
    description: "Employee qualification - employee / manager - derived from the last active SOW."
    sql: ${TABLE}.employee_qualification ;;

  }

  dimension: time_off_type {
    type: string
    group_label: "SOW Info"
    description: "Type of time off (STANDARD, PRORATED, or SPECIFIC)"
    sql: ${TABLE}.time_off_type ;;

  }

  dimension: variable {
    hidden: yes
    type: string
    description: "Variable costs in contract currency"
    sql: ${TABLE}.variable ;;

  }

  dimension: organization_type {
    hidden: yes
    type: string
    description: "Type of organization"
    sql: ${TABLE}.organization_type ;;

  }

  dimension: holidays_type {
    hidden: yes
    type: string
    description: "Holidays per year (text)"
    sql: ${TABLE}.holidays_type ;;

  }

  dimension: holidays_per_ea {
    type: number
    group_label: "SOW Info"
    description: "Number of holidays in a year allowable for the contract."
    sql: ${TABLE}.holidays_per_ea ;;
  }

  dimension: probation_period_type {
    type: string
    group_label: "SOW Info"
    description: "Length of probation (text)"
    sql: ${TABLE}.probation_period_type ;;

  }

  dimension: job_category {
    type: string
    group_label: "Onboarding Info"
    description: "Job category"
    sql: ${TABLE}.job_category ;;

  }

  dimension: is_job_category_validated_by_ai {
    type: yesno
    group_label: "Onboarding Info"
    description: "Job category Validated by AI"
    sql: case when ${TABLE}.job_categorisation_validated_by_ai_at is not null then true else false end ;;

  }

  dimension: job_code {
    type: string
    group_label: "Onboarding Info"
    description: "Job Code"
    sql: ${TABLE}.sow_job_code ;;

  }

  dimension_group: compensation_rate_effective_timezone {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "SOW Info"
    description: "SOW Effective Date in the timezone of the contract"
    sql: ${TABLE}.compensation_rate_effective_timezone ;;

  }

  dimension: msa_template_name {
    type: string
    group_label: "MSA Info"
    description: "Name of the latest MSA template."
    sql: ${TABLE}.msa_template_name ;;

  }

  dimension: step_additional_details {
    type: string
    group_label: "Onboarding Info"
    description: "Status of additional_details step in onboarding"
    sql: ${TABLE}.step_additional_details ;;

  }

  dimension: step_bank_details {
    hidden: yes
    type: string
    description: "Status of bank_details step during onboarding"
    sql: ${TABLE}.step_bank_details ;;

  }

  dimension: step_compliance_docs {
    type: string
    group_label: "Onboarding Info"
    description: "Status of compliance_docs step during onboarding"
    sql: ${TABLE}.step_compliance_docs ;;

  }

  dimension: step_deposit {
    hidden: yes
    type: string
    description: "Status of deposit step during onboarding"
    sql: ${TABLE}.step_deposit ;;

  }

  dimension: step_sexual_harassment_training {
    type: string
    group_label: "Onboarding Info"
    description: "Status of sexual_harassment_training step during onboarding"
    sql: ${TABLE}.step_sexual_harassment_training ;;

  }

  dimension: step_sign_contract {
    hidden: yes
    type: string
    description: "Status of sign_contract step during onboarding"
    sql: ${TABLE}.step_sign_contract ;;

  }

  dimension: step_sign_up {
    hidden: yes
    type: string
    description: "Status of sign_up step during onboarding"
    sql: ${TABLE}.step_sign_up ;;

  }

  dimension: step_signing_bonus {
    hidden: yes
    type: string
    description: "Status of signing_bonus step during onboarding"
    sql: ${TABLE}.step_signing_bonus ;;

  }

  dimension: step_verify_your_identity {
    type: string
    group_label: "Onboarding Info"
    description: "Identity verification step in the onboarding process"
    sql: ${TABLE}.step_verify_your_identity ;;
  }

  dimension: proof_of_work_status {
    type: string
    group_label: "SOW Info"
    description: "Current status of Proof of Work - if null then not reviewed or not required."
    sql: ${TABLE}.proof_of_work_status ;;

  }

  dimension: severance_accrual_status {
    hidden: yes
    type: string
    description: "Status of deposit accrual"
    sql: ${TABLE}.severance_accrual_status ;;

  }

  dimension: hiring_objective {
    type: string
    group_label: "SOW Info"
    description: "Reason for hiring the given EOR contract"
    sql: ${TABLE}.hiring_objective ;;
  }

  dimension: hiring_objective_details {
    hidden: yes
    type: string
    description: "Extended details on the reason for hiring the given EOR contract (nullable field)"
    sql: ${TABLE}.hiring_objective_details ;;
  }

  dimension: first_month_employer_cost {
    hidden: yes
    type: number
    description: "Client's cost amount in the first month of employment."
    sql: ${TABLE}.first_month_employer_cost ;;

  }

  dimension: signing_bonus {
    hidden: yes
    type: number
    description: "Signing bonus amount."
    sql: ${TABLE}.signing_bonus ;;

  }

  dimension: signing_bonus_usd {
    hidden: yes
    type: string
    description: "Signing bonus amount in USD"
    sql: ${TABLE}.signing_bonus_usd ;;

  }

  dimension: deposit_months {
    hidden: yes
    type: number
    description: "Months of salary held as deposit"
    sql: ${TABLE}.deposit_months ;;

  }

  dimension: employer_cost {
    hidden: yes
    type: number
    description: "Cost of an employer in local currency."
    sql: ${TABLE}.employer_cost ;;

  }

  dimension: annual_variable_compensation {
    type: number
    group_label: "Contract Core Info"
    description: "Annual variable compensation in local currency from compensation details section."
    sql: ${TABLE}.annual_variable_compensation ;;

  }

  dimension: probation_period {
    hidden: yes
    type: number
    description: "Flag indicating if there is a probation period"
    sql: ${TABLE}.eor_probation_period ;;

  }

  dimension: management_fee {
    type: number
    group_label: "Fees and Revenue"
    description: "Monthly management fee amount in local currency."
    sql: ${TABLE}.management_fee ;;

  }

  dimension: management_fee_usd {
    type: string
    group_label: "Fees and Revenue"
    description: "Monthly management fee in USD"
    sql: ${TABLE}.management_fee_usd ;;

  }

  dimension: health_benefit {
    type: number
    group_label: "Benefit Info"
    description: "TO BE DEPRECATED. Cost of health benefit in contract currency"
    sql: ${TABLE}.health_benefit ;;

  }

  dimension: count_deposits {
    hidden: yes
    type: number
    description: "Count of total deposits associated with the contract."
    sql: ${TABLE}.count_deposits ;;

  }

  dimension: total_deposit_paid {
    hidden: yes
    type: number
    description: "Total amount of deposits paid in local currency."
    sql: ${TABLE}.total_deposit_paid ;;

  }

  dimension: total_deposit_paid_usd {
    hidden: yes
    type: number
    description: "Total deposit paid in USD"
    sql: ${TABLE}.total_deposit_paid_usd ;;

  }

  dimension: eor_management_commission {
    type: number
    group_label: "Fees and Revenue"
    description: "Country-dependent management commission in local currency for EOR."
    sql: ${TABLE}.eor_management_commission ;;

  }

  dimension: pay_day {
    hidden: yes
    type: number
    description: "Day of the month on which payment is made"
    sql: ${TABLE}.pay_day ;;

  }

  dimension: eor_early_invoice_currency {
    description: "Currency of EOR early invoices"
    type: string
    group_label: "Payments and Invoices"
    sql: ${TABLE}."EOR_EARLY_INVOICE_CURRENCY" ;;
  }

  dimension: severance_accrual_amount_paid {
    hidden: yes
    type: string
    description: "Total deposit amount amount paid. Formula is total_amount / total_months * paid_months"
    sql: ${TABLE}.severance_accrual_amount_paid ;;

  }

  dimension: severance_accrual_total_amount {
    hidden: yes
    type: string
    description: "Total deposit accrual"
    sql: ${TABLE}.severance_accrual_total_amount ;;

  }

  dimension: severance_accrual_paid_months {
    hidden: yes
    type: number
    description: "Number of months of deposit paid"
    sql: ${TABLE}.severance_accrual_paid_months ;;

  }

  dimension: severance_accrual_total_months {
    hidden: yes
    type: number
    description: "Number of months accrued"
    sql: ${TABLE}.severance_accrual_total_months ;;

  }

  dimension: total_requirements {
    hidden: yes
    type: number
    description: "Number of all compliance documents required."
    sql: ${TABLE}.total_requirements ;;

  }

  dimension: total_non_optional_requirements {
    hidden: yes
    type: number
    description: "Number of non-optional (mandatory) compliance documents required."
    sql: ${TABLE}.total_non_optional_requirements ;;

  }

  dimension: total_uploaded_files {
    hidden: yes
    type: number
    description: "Number of all compliance documents provided."
    sql: ${TABLE}.total_uploaded_files ;;

  }

  dimension: total_non_optional_uploaded_files {
    hidden: yes
    type: number
    description: "Number of non-optional (mandatory) compliance documents provided."
    sql: ${TABLE}.total_non_optional_uploaded_files ;;

  }

  dimension: total_missing_files {
    hidden: yes
    type: number
    description: "Number of compliance documents missing."
    sql: ${TABLE}.total_missing_files ;;

  }

  dimension: total_non_optional_missing_files {
    type: number
    group_label: "SOW Info"
    description: "Number of non-optional (mandatory) compliance documents missing."
    sql: ${TABLE}.total_non_optional_missing_files ;;

  }

  dimension: total_acrrual_deposit_paid {
    hidden: yes
    type: number
    description: "Total amount of accrual deposits paid in local currency."
    sql: ${TABLE}.total_acrrual_deposit_paid ;;

  }

  dimension: total_acrrual_deposit_paid_usd {
    hidden: yes
    type: number
    description: "Total accrued deposit paid in USD. NOTE: Redundant with accrual_deposit_amount_usd"
    sql: ${TABLE}.total_acrrual_deposit_paid_usd ;;

  }

  dimension: total_active_payslips {
    hidden: yes
    type: number
    description: "Total number of active payslips"
    sql: ${TABLE}.total_active_payslips ;;

  }

  dimension: total_active_payslips_pending_approval {
    hidden: yes
    type: number
    description: "Total number of active payslips pending approval"
    sql: ${TABLE}.total_active_payslips_pending_approval ;;

  }

  dimension: total_active_payslips_approved {
    hidden: yes
    type: number
    description: "Total number of approved active payslips"
    sql: ${TABLE}.total_active_payslips_approved ;;

  }

  dimension: redline_request_count {
    hidden: yes
    type: number
    description: "Count of redline requests"
    sql: ${TABLE}.redline_request_count ;;

  }

  dimension: total_fixed_allowance {
    type: number
    group_label: "Contract Addons/Features"
    sql: ${TABLE}.total_monthly_allowance ;;
    description: "Total recurring fixed (monthly) allowance received in contract currency."
  }

  dimension: fixed_allowance_descriptions {
    type: string
    group_label: "Contract Addons/Features"
    sql: ${TABLE}.allowance_descriptions ;;
    description: "Comma-separated descriptions of all fixed (monthly) allowances of the contract"
  }

  dimension: total_non_recurring_allowance {
    hidden: yes
    type: number
    description: "Total non-recurring (one-off) allowance ever received in contract currency."
    sql: ${TABLE}.total_non_recurring_allowance ;;
  }

  dimension: is_internal {
    type: yesno
    group_label: "Contract Core Info"
    description: "Flag indicating whether the EOR is for hiring internal Deel employees"
    sql: ${TABLE}.is_internal ;;

  }

  dimension: supports_automatic_quote_generation {
    type: yesno
    group_label: "Quote Info"
    description: "whether the country supports automated quote generation"
    sql: ${TABLE}.supports_automatic_quote_generation ;;

  }

  dimension: is_definite_contract {
    type: yesno
    group_label: "Contract Core Info"
    description: "Flag indicating if the contract has a definite duration"
    sql: ${TABLE}.is_definite_contract ;;

  }

  dimension: is_fully_countersigned {
    type: yesno
    group_label: "Contract Core Info"
    description: "Flag indicating if the contract is fully countersigned by Client, Employee, and EOR (Deel)"
    sql: ${TABLE}.is_fully_countersigned ;;

  }

  dimension: has_signing_bonus {
    type: yesno
    group_label: "Contract Addons/Features"
    description: "Flag indicating whether contract has a signing bonus."
    sql: ${TABLE}.has_signing_bonus ;;

  }

  dimension: has_work_visa {
    type: yesno
    group_label: "Contract Addons/Features"
    description: "Contract details section: Needs a work visa?"
    sql: ${TABLE}.has_work_visa ;;

  }

  dimension: is_ea_review_enabled {
    type: yesno
    description: "Is employee agreement review flow enabled for this eor contract"
    sql: ${TABLE}.is_ea_review_enabled ;;
    group_label: "Onboarding flags"
  }

  dimension: is_fx_contract {
    type: yesno
    group_label: "Contract Addons/Features"
    description: "Determines whether the contract has foreign currency"
    sql: ${TABLE}.is_fx_contract ;;

  }

  dimension: is_auto_quote_validation_passed {
    type: yesno
    group_label: "Quote Info"
    description: "Flag indicating if automatic quote validation passed"
    sql: ${TABLE}.is_auto_quote_validation_passed ;;

  }

  dimension: is_registered_by_icp {
    type: yesno
    group_label: "Contract Addons/Features"
    description: "Flag showing if ICP registered employee in payroll software"
    sql: ${TABLE}.is_registered_by_icp ;;

  }

  dimension: was_migrated_to_gp {
    type: yesno
    group_label: "Contract Addons/Features"
    description: "Flag indicating if EOR contracts was migrated to Global Payroll"
    sql: ${TABLE}.was_migrated_to_gp ;;

  }

  dimension: is_payroll_eligible {
    type: yesno
    group_label: "Payroll Info"
    description: "Flag indicating if contract is eligible for payroll. Typically TRUE when contract is fully-countersigned and active"
    sql: ${TABLE}.is_payroll_eligible ;;

  }

  dimension: is_employee_onboarding_delayed {
    hidden: yes
    type: yesno
    description: "Determines if the invite for employee onboarding should be dispatch manually."
    sql: ${TABLE}.is_employee_onboarding_delayed ;;

  }

  dimension: has_variable_compensation {
    type: yesno
    group_label: "Contract Core Info"
    description: "Flag indicating whether the contract has variable compensation."
    sql: ${TABLE}.has_variable_compensation ;;

  }

  dimension: has_probation_period {
    hidden: yes
    type: yesno
    description: "Flag indicating whether there is a probation period."
    sql: ${TABLE}.has_probation_period ;;

  }

  dimension: msa_has_attachment {
    hidden: yes
    type: yesno
    description: "Flag (T/F) whether there is an attachment to the latest MSA."
    sql: ${TABLE}.msa_has_attachment ;;

  }

  dimension: is_offboarding_fee_required {
    hidden: yes
    type: yesno
    description: "Flag (T/F) whether MSA template is either deel_shield_msa or deel_msa_v202208. In both templates, offboarding fees are required."
    sql: ${TABLE}.is_offboarding_fee_required ;;

  }

  dimension: is_fx_currency_allowed {
    type: yesno
    group_label: "Contract Addons/Features"
    description: "Whether clients are able to create contracts using different currency to local currency"
    sql: ${TABLE}.is_fx_currency_allowed ;;

  }

  dimension: is_ea_wet_ink_signature_required {
    type: yesno
    group_label: "Contract Addons/Features"
    description: "Flag indicating if a wet ink signature is required for EA (Employee Agreement) in the EOR Country"
    sql: ${TABLE}.is_ea_wet_ink_signature_required ;;

  }

  dimension: has_adjs_to_approve {
    hidden: yes
    type: yesno
    description: "Flag indicating whether contract has adjustments (allowances) to approve."
    sql: ${TABLE}.has_adjs_to_approve ;;

  }

  dimension: has_fixed_adjustment_from_quote_flow {
    hidden: yes
    type: yesno
    description: "Flag indicating whether contract has fixed adjustments (allowances) from its quote flow"
    sql: ${TABLE}.has_fixed_adjustment_from_quote_flow ;;

  }

  dimension: is_tenure_shorter_than_6_months {
    type: yesno
    group_label: "SOW Info"
    description: "Flag indicating if the tenure is shorter than 6 months"
    sql: ${TABLE}.is_tenure_shorter_than_6_months ;;

  }

  dimension: is_final_invoice_paid {
    hidden: yes
    type: yesno
    description: "Flag indicating whether the final invoice has been paid. NOTE: Consider deprecating as the field has not been used"
    sql: ${TABLE}.is_final_invoice_paid ;;

  }

  dimension: has_mobility_management_fee_subscription {
    type: yesno
    group_label: "Fees and Revenue"
    description: "Indicates if a contract has a subscription in mobility.subscriptions"
    sql: ${TABLE}.has_mobility_management_fee_subscription ;;

  }

  dimension: is_deel_covered_country {
    type: yesno
    group_label: "EOR Entity details"
    description: "Flag indicating if the EOR entity is a Deel entity in the same country as the contract's employment country"
    sql: ${TABLE}.is_deel_covered_country ;;

  }

  dimension: is_active_payroll {
    type: yesno
    group_label: "Payroll Info"
    description: "Is this contract currently on payroll? T/F"
    sql: ${TABLE}.is_active_payroll ;;

  }

  dimension: is_active_payslip {
    type: yesno
    group_label: "Payroll Info"
    description: "Flag indicating if the contract currently has at least one active payslip"
    sql: ${TABLE}.is_active_payslip ;;

  }

  dimension: invoice_updated_after_15th {
    hidden: yes
    type: yesno
    description: "Flag indicating if the latest invoice for the contract was updated after the 15th of the month"
    sql: ${TABLE}.invoice_updated_after_15th ;;

  }

  dimension: invoice_updated_after_25th {
    hidden: yes
    type: yesno
    description: "Flag indicating if the last invoice for the contract was updated after the 25th of the month"
    sql: ${TABLE}.invoice_updated_after_25th ;;

  }

  dimension: is_ex_onhold {
    hidden: yes
    type: yesno
    description: "Was EX profile note left? T/F"
    sql: ${TABLE}.is_ex_onhold ;;

  }

  dimension: has_redline_request {
    type: yesno
    group_label: "Contract Addons/Features"
    description: "Flag indicating whether a redline has been requested for the contract"
    sql: ${TABLE}.has_redline_request ;;

  }

  dimension: is_early_invoice_enabled {
    type: yesno
    group_label: "Payments and Invoices"
    description: "Flag indicating if early invoicing is enabled for the EOR contract. Flag is enabled at an organization-level."
    sql: ${TABLE}.IS_EARLY_INVOICE_ENABLED ;;
  }

  dimension: is_hourly_compensation {
    type: yesno
    group_label: "SOW Info"
    description: "TRUE if the contract is an hourly contract"
    sql: ${TABLE}.is_hourly_compensation ;;

  }

  dimension: is_consultant_contract {
    type: yesno
    group_label: "SOW Info"
    description: "Determines whether EOR is employed by Deel to provide consultancy services to the client."
    sql: ${TABLE}.IS_CONSULTANT_CONTRACT ;;
  }

  dimension: is_insurer_full_file {
    hidden: yes
    type: yesno
    description: "True if the contract is fully countersigned, and its status is one of the following: in_progress, processing_payment, completed, cancelled, user_cancelled"
    sql: ${TABLE}.is_insurer_full_file ;;

  }

  dimension: is_employment_country_different_from_nationality {
    type: yesno
    group_label: "Contract Core Info"
    description: "Flag indicating if contract's employment country is different from the employee's nationality"
    sql: ${TABLE}.is_employment_country_different_from_nationality ;;

  }

  dimension: has_up_to_date_bank_info {
    hidden: yes
    type: yesno
    description: "Flag indicating if contract has up-to-date and approved bank information."
    sql: ${TABLE}.has_up_to_date_bank_info ;;

  }

  dimension: has_nonoptional_missing_contract_requirements {
    hidden: yes
    type: yesno
    description: "Flag indicating if contract has missing contract requirements that are non-optional"
    sql: ${TABLE}.has_nonoptional_missing_contract_requirements ;;

  }

  dimension_group: created_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      day_of_week,
      day_of_week_index,
      month
    ]
    group_label: "Contract Milestones"
    description: "Timestamp of a EOR quote creation date - date when quote was requested."
    sql: ${TABLE}.created_at ;;

  }

  dimension_group: eor_contract_updated_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Contract Milestones"
    description: "Timestamp when the EOR contract was last updated"
    sql: ${TABLE}.updated_at ;;

  }

  dimension_group: quote_requested_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Quote Timestamps"
    description: "TO BE DEPRECATED - incomplete data. Correct date is in created_at dimension"
    sql: ${TABLE}.quote_requested_at ;;

  }

  dimension_group: start {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Contract Milestones"
    sql: ${TABLE}.raw_start_date ;;

  }

  dimension_group: late_start {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Contract Milestones"
    sql: ${TABLE}.late_start_date ;;

  }

  dimension_group: actual_start {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Contract Milestones"
    sql: ${TABLE}.start_date ;;

  }

  dimension: actual_start_date_dd_mm_yyyy {
    type: string
    group_label: "Contract Milestones"
    sql: ${TABLE}.actual_start_date_dd_mm_yyyy ;;

  }

  dimension: is_duplicate {
    type: yesno
    group_label: "Contract Core Info"
    description: "Boolean showing whether the quote is a duplication of an existing quote "
    sql: ${TABLE}.is_duplicate ;;
  }

  dimension_group: end_of_probation_period {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "SOW Info"
    description: "Date indicating the end of the probation period. Probation period is specified in the SOW."
    sql: ${TABLE}.end_of_probation_period ;;

  }

  dimension_group: end {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Termination Timestamps"
    sql: ${TABLE}.end_date ;;
    description: "Date when the employment ends. In case of missing the end date, the expected end date will be stored"
  }

  dimension: eor_expected_pay_date {
    hidden: yes
    type: date
    description: "Expected pay date for eor entity. We take the min() end date from raw here in case there are multiple records"
    sql: ${TABLE}.eor_expected_pay_date ;;

  }

  dimension_group: benefit_reporting_end {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Benefit Info"
    sql: ${TABLE}.expected_end_date ;;

  }

  dimension_group: exclusivity_end {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Contract Core Info"
    description: "End date of exclusivity with deel (1 free employee for a year), if applicable. After this date the full management fee will be charged."
    sql: ${TABLE}.exclusivity_end ;;

  }

  dimension_group: ending_approved_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Termination Timestamps"
    description: "TO BE DEPRECATED. Old termination field"
    sql: ${TABLE}.ending_approved_at ;;

  }

  dimension_group: end_date_confirmed_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Contract Milestones"
    description: "TO BE DEPRECATED. Old termination field"
    sql: ${TABLE}.end_date_confirmed_at ;;

  }

  dimension_group: contract_end {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Contract Milestones"
    sql: ${TABLE}.expected_end_date ;;

  }

  dimension_group: ending_documents_confirmed_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Termination Timestamps"
    description: "TO BE DEPRECATED. Old termination field"
    sql: ${TABLE}.ending_documents_confirmed_at ;;

  }

  dimension_group: ending_final_payment_confirmed_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Termination Timestamps"
    description: "TO BE DEPRECATED. Old termination field"
    sql: ${TABLE}.ending_final_payment_confirmed_at ;;

  }

  dimension_group: sow_effective {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "SOW Timestamps"
    sql: ${TABLE}.sow_effective_date ;;

  }

  dimension_group: msa_effective {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "MSA Info"
    sql: ${TABLE}.msa_effective_date ;;

  }

  dimension_group: termination_completed_end {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      month_name,
      year
    ]
    group_label: "Termination Timestamps"
    sql: ${TABLE}.termination_completed_end_date ;;
  }

  dimension_group: termination_pto_auto_confirmed_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    group_label: "Termination Timestamps"
    sql: ${TABLE}.TERMINATION_PTO_AUTO_CONFIRMED_AT ;;
  }

  dimension_group: termination_client_accepted_resignation_at {
    label: "Client Accepted Resignation At"
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    group_label: "Termination Timestamps"
    description: "Timestamp indicating when EOR resignation was accepted by the client"
    sql: ${TABLE}.termination_client_accepted_resignation_at ;;
  }

  dimension_group: proof_of_work_expiration {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Mobility"
    sql: ${TABLE}.proof_of_work_expiration_date ;;

  }

  dimension_group: first_rejection_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Quote Timestamps"
    description: "Time of the first EOR quote rejection"
    sql: ${TABLE}.first_rejection_at ;;

  }

  dimension_group: quote_responded_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Quote Timestamps"
    description: "TO BE DEPRECATED - incomplete data"
    sql: ${TABLE}.quote_responded_at ;;

  }

  dimension_group: quote_sent_to_client_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Contract Milestones"
    description: "Time the quote was sent to the client (i.e. The worker/contractor signed the contract)"
    sql: ${TABLE}.quote_sent_to_client_at ;;

  }

  dimension_group: deel_sign_sow_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Contract Milestones"
    description: "Date when Deel signed the SOW"
    sql: ${TABLE}.eor_signed_sow_at ;;

  }

  dimension_group: client_sign_sow_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Contract Milestones"
    description: "Date when the client signed the SOW"
    sql: ${TABLE}.client_signed_at ;;

  }

  dimension_group: contract_effective_at {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    group_label: "Contract Milestones"
    sql: ${TABLE}.effective_date ;;
    description: "Date when contract becomes effective (start date)"
  }

  dimension_group: employee_sign_ea_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Contract Milestones"
    description: "Date when the employee signed the EA"
    sql: ${TABLE}.worker_signed_at ;;

  }

  dimension_group: deel_countersign_ea_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Contract Milestones"
    description: "Date when Deel countersigned the EA"
    sql: ${TABLE}.eor_signed_ea_at ;;

  }

  dimension_group: additional_information_reviewed_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Date when additional information was reviewed"
    sql: ${TABLE}.additional_information_reviewed_at ;;

  }

  dimension_group: ea_client_reviewed_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Contract Milestones"
    description: "Timestamp when client reviewed employee agreement"
    sql: ${TABLE}.ea_client_reviewed_at ;;

  }

  dimension_group: registered_by_icp_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Date setup when ICP registered the employee in payroll software"
    sql: ${TABLE}.registered_by_icp_at ;;

  }

  dimension_group: sent_to_client_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Contract Milestones"
    description: "Date contract sent to the client"
    sql: ${TABLE}.sent_to_client_at ;;

  }

  dimension_group: sent_to_employee_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Contract Milestones"
    description: "Date that SOW was sent to the employee"
    sql: ${TABLE}.sent_to_employee_at ;;

  }

  dimension_group: compensation_effective {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "SOW Info"
    description: "Effective date of salary"
    sql: ${TABLE}.compensation_effective_date ;;

  }

  dimension_group: msa_deel_signed_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "MSA Info"
    description: "Timestamp when MSA was signed by Deel."
    sql: ${TABLE}.msa_deel_signed_at ;;

  }

  dimension_group: msa_client_signed_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "MSA Info"
    description: "Timestamp when the MSA was signed by client."
    sql: ${TABLE}.msa_client_signed_at ;;

  }

  dimension_group: employee_signup_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Contract Milestones"
    sql: ${TABLE}.sign_up_date ;;

  }

  dimension_group: first_deposit_created_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Payments and Invoices"
    description: "When the EOR contract's first deposit was created (not paid)"
    sql: ${TABLE}.first_deposit_created_at ;;

  }

  dimension_group: first_deposit_due_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Payments and Invoices"
    description: "When the EOR contract's first deposit is due"
    sql: ${TABLE}.first_deposit_due_at ;;

  }

  dimension_group: first_deposit_paid_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Payments and Invoices"
    description: "Timestamp when first EOR deposit was paid at in the system."
    sql: ${TABLE}.first_deposit_paid_at ;;

  }

  dimension_group: bank_info_updated_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Payments and Invoices"
    description: "Timestamp when employee's bank info was updated for the last time."
    sql: ${TABLE}.bank_info_updated_at ;;

  }

  dimension_group: last_onhold_note_created_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Created/Updated Timestamps"
    description: "When was the last EX profile on-hold note left?"
    sql: ${TABLE}.last_onhold_note_created_at ;;

  }

  dimension_group: last_profile_note_created_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Created/Updated Timestamps"
    description: "When was the last profile note created at?"
    sql: ${TABLE}.last_profile_note_created_at ;;

  }

  dimension_group: first_redline_requested_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Quote Timestamps"
    description: "Time when the first contract redline was requested"
    sql: ${TABLE}.first_redline_requested_at ;;

  }

  dimension: ending_additional_info {
    hidden: yes
    type: string
    description: "TO BE DEPRECATED. Old termination field"
    sql: ${TABLE}.ending_additional_info ;;

  }

  dimension: ammendments_count {
    type: number
    group_label: "I9 dimensions - US only"
    description: "Number of quote amendments associated with the contract."
    sql: ${TABLE}.ammendments_count ;;

  }

  dimension: is_active_now {
    type: yesno
    group_label: "Contract Core Info"
    description: "Boolean showing whether the contract is currently active or not"
    sql: ${TABLE}.is_active_now ;;

  }

  dimension: current_tags {
    type: string
    group_label: "Contract Core Info"
    description: "List of current tags associated with the contract."
    sql: ${TABLE}.current_tags ;;

  }

  dimension: has_mobility_revenue {
    type: yesno
    group_label: "Contract Addons/Features"
    description: "Flag indicating if contract generates revenue from Mobility"
    sql: ${TABLE}.has_mobility_revenue ;;

  }

  dimension: has_mobility_management_fee_revenue {
    type: yesno
    group_label: "Contract Addons/Features"
    description: "Flag indicating if contract generates revenue from Mobility Management Fees"
    sql: ${TABLE}.has_mobility_management_fee_revenue ;;

  }

  dimension: sow_eor_sow_id {
    hidden: yes
    type: number
    description: "nan"
    sql: ${TABLE}.sow_eor_sow_id ;;

  }

  dimension: sow_eor_contract_id {
    hidden: yes
    type: number
    description: "nan"
    sql: ${TABLE}.sow_eor_contract_id ;;

  }

  dimension: sow_employee_template_id {
    hidden: yes
    type: number
    description: "ID representing the employee template associated with the SOW."
    sql: ${TABLE}.sow_employee_template_id ;;

  }

  dimension: sow_client_template_id {
    hidden: yes
    type: number
    description: "ID representing the client template associated with the SOW."
    sql: ${TABLE}.sow_client_template_id ;;

  }

  dimension: sow_seniority_id {
    type: number
    group_label: "IDs"
    description: "ID representing the job seniority associated with the SOW."
    sql: ${TABLE}.sow_seniority_id ;;

  }

  dimension: sow_actioned_by {
    hidden: yes
    type: number
    description: "User who performed the last action on the SOW record."
    sql: ${TABLE}.sow_actioned_by ;;

  }

  dimension: sow_requested_by {
    hidden: yes
    type: number
    description: "Name of the user who requested the SOW record."
    sql: ${TABLE}.sow_requested_by ;;

  }

  dimension: sow_previous_active_eorsow_id {
    hidden: yes
    type: number
    description: "ID representing the previous active EOR SOW associated with the contract."
    sql: ${TABLE}.sow_previous_active_eorsow_id ;;

  }

  dimension: sow_eor_client_signature {
    type: string
    hidden: yes
    description: "Signature of EOR (Deel) on the SOW record."
    sql: ${TABLE}.sow_eor_client_signature ;;

  }

  dimension: sow_eor_employee_signature {
    type: string
    hidden: yes
    sql:
      case
        when ${organization_id} = '3536' then sha2(${TABLE}.sow_eor_employee_signature, 224)
        else ${TABLE}.sow_eor_employee_signature
      end ;;
    description: "Signature of EOR (Deel) on the EA amendment."
  }

  dimension: sow_employee_signature {
    hidden: yes
    type: string
    sql:
      case
        when ${organization_id} = '3536' then sha2(${TABLE}.sow_employee_signature, 224)
        else ${TABLE}.sow_employee_signature
      end ;;
    description: "Signature of the employee on the SOW record."
  }

  dimension: sow_client_signature {
    type: string
    hidden: yes
    description: "Signature of the client on the SOW record."
    sql: ${TABLE}.sow_client_signature ;;

  }

  dimension: sow_notice_period_type {
    hidden: yes
    type: string
    description: "Type of notice period agreed in the SOW record."
    sql: ${TABLE}.sow_notice_period_type ;;

  }

  dimension: sow_document_type {
    hidden: yes
    type: string
    description: "Used primarily for custom amendments, indicating if amendment is sow or sow + ea"
    sql: ${TABLE}.sow_document_type ;;

  }

  dimension: sow_actioner_email {
    type: string
    hidden: yes
    description: "User who performed the last action on the SOW record."
    sql: ${TABLE}.sow_actioner_email ;;

  }

  dimension: sow_requester_name {
    type: string
    hidden: yes
    description: "Name of the user who requested the SOW record."
    sql: ${TABLE}.sow_requester_name ;;

  }

  dimension: sow_requester_email {
    type: string
    hidden: yes
    description: "Email of the user who requested the SOW record."
    sql: ${TABLE}.sow_requester_email ;;

  }

  dimension: sow_holidays {
    type: number
    group_label: "SOW Info"
    description: "nan"
    sql: ${TABLE}.sow_holidays ;;

  }

  dimension: sow_sick_leave_days {
    hidden: yes
    type: number
    description: "Number of sick leave days agreed in the SOW record."
    sql: ${TABLE}.sow_sick_leave_days ;;

  }

  dimension: sow_eor_management_fee {
    hidden: yes
    type: number
    description: "nan"
    sql: ${TABLE}.sow_eor_management_fee ;;

  }

  dimension: sow_eor_management_fee_usd {
    hidden: yes
    type: number
    description: "nan"
    sql: ${TABLE}.sow_eor_management_fee_usd ;;

  }

  dimension: sow_notice_period_after_probation {
    hidden: yes
    type: number
    description: "Notice period after probation period agreed in the SOW record."
    sql: ${TABLE}.sow_notice_period_after_probation ;;

  }

  dimension: sow_work_hours_per_week {
    type: number
    group_label: "SOW Info"
    description: "Number of work hours per week"
    sql: ${TABLE}."SOW_WORK_HOURS_PER_WEEK" ;;
  }

  dimension: sow_notice_period_during_probation {
    hidden: yes
    type: number
    description: "Notice period during probation period agreed in the SOW record."
    sql: ${TABLE}.sow_notice_period_during_probation ;;

  }

  dimension: sow_is_created_by_admin {
    hidden: yes
    type: yesno
    description: "T/F - Indicates if the SOW record is created by an administrator."
    sql: ${TABLE}.sow_is_created_by_admin ;;

  }

  dimension: sow_is_legal_amendment {
    hidden: yes
    type: yesno
    description: "Flag (T/F) indicating if column amended_items_for_legal_review is is not null, then we can assume this is a legal amendment."
    sql: ${TABLE}.sow_is_legal_amendment ;;

  }

  dimension_group: sow_created_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "SOW Timestamps"
    description: "Date when the SOW was created"
    sql: ${TABLE}.sow_created_at ;;

  }

  dimension_group: sow_updated_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "SOW Timestamps"
    description: "Timestamp when the SOW was last updated"
    sql: ${TABLE}.sow_updated_at ;;

  }

  dimension_group: sow_eor_client_signed_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "SOW Timestamps"
    description: "Timestamp when SOW was signed by EOR (Deel)."
    sql: ${TABLE}.sow_eor_client_signed_at ;;

  }

  dimension_group: sow_eor_employee_signed_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "SOW Timestamps"
    description: "Date when the SOW was signed by EOR and employee"
    sql: ${TABLE}.sow_eor_employee_signed_at ;;

  }

  dimension_group: sow_client_signed_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "SOW Timestamps"
    description: "Date when the SOW was signed by the client"
    sql: ${TABLE}.sow_client_signed_at ;;

  }

  dimension_group: sow_employee_signed_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "SOW Timestamps"
    description: "Date when the SOW was signed by the employee"
    sql: ${TABLE}.sow_employee_signed_at ;;

  }

  dimension_group: sow_deel_countersign_ea_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "SOW Timestamps"
    description: "TO BE DEPRECATED. Redundant with DEEL_COUNTERSIGN_EA_AT, but obtained from SOW data"
    sql: ${TABLE}.sow_deel_countersign_ea_at ;;

  }

  dimension: sow_amended_items {
    hidden: yes
    type: string
    description: "JSON column that shows what fields have been modified in the SOW record."
    sql: ${TABLE}.sow_amended_items ;;

  }

  dimension: sow_work_schedule {
    hidden: yes
    type: string
    description: "Working hours agreed in the SOW record."
    sql: ${TABLE}.sow_work_schedule ;;

  }

  dimension: sow_amended_items_for_legal_review {
    hidden: yes
    type: string
    description: "Column indicating what fields have been modified in a legal amendment of the SOW."
    sql: ${TABLE}.sow_amended_items_for_legal_review ;;

  }

  dimension: sow_amendments_order {
    hidden: yes
    type: number
    description: "Order number of the SOW record - if other than 1, it means it's an amendment."
    sql: ${TABLE}.sow_amendments_order ;;

  }

  dimension: sow_is_last_amendment {
    hidden: yes
    type: yesno
    description: "T/F - Indicates if the SOW record is the last amendment created for the contract."
    sql: ${TABLE}.sow_is_last_amendment ;;

  }

  dimension: sow_created_date_category {
    hidden: yes
    type: string
    description: "Date in 'yyyy-mm-dd' format if the contract was created less than 30 days ago, otherwise returns '30 days +'."
    sql: ${TABLE}.sow_created_date_category ;;

  }

  dimension: sow_amendment_admin_link {
    hidden: yes
    type: string
    description: "Link to admin platform for the SOW amendment."
    sql: ${TABLE}.sow_amendment_admin_link ;;

  }

  dimension: sow_hours_since_last_sow_update {
    hidden: yes
    type: number
    description: "Number of hours since the last update of the SOW record."
    sql: ${TABLE}.sow_hours_since_last_sow_update ;;

  }

  dimension: sow_days_since_last_sow_update {
    hidden: yes
    type: number
    description: "Number of days since the last update of the SOW record."
    sql: ${TABLE}.sow_days_since_last_sow_update ;;

  }

  dimension: sow_business_hours_since_last_sow_update {
    hidden: yes
    type: number
    description: "Number of business hours since the last update of the SOW record."
    sql: ${TABLE}.sow_business_hours_since_last_sow_update ;;

  }

  dimension: sow_business_days_since_last_sow_update {
    hidden: yes
    type: number
    description: "Number of business days since the last update of the SOW record."
    sql: ${TABLE}.sow_business_days_since_last_sow_update ;;

  }

  dimension_group: sow_countersinged_at_or_now {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "SOW Timestamps"
    description: "Timestamp when client countersigned SOW. If not yet countersigned, this timestamp shows the current date instead."
    sql: ${TABLE}.sow_countersinged_at_or_now ;;

  }

  dimension: sow_is_ea_countersigned {
    hidden: yes
    type: yesno
    description: "T/F - Indicates if the EA amendment is countersigned."
    sql: ${TABLE}.sow_is_ea_countersigned ;;

  }

  dimension: sow_is_amendment_pre_ea_countersignature {
    hidden: yes
    type: yesno
    description: "T/F - Indicates if the SOW record is an amendment created before EA countersignature."
    sql: ${TABLE}.sow_is_amendment_pre_ea_countersignature ;;

  }

  dimension: sow_time_amendment_sent_to_client_to_signed_by_client_hours {
    hidden: yes
    type: number
    description: "Number of hours between the time that the amendment was sent sent to the client and the time that the amendment was signed by the client."
    sql: ${TABLE}.sow_time_amendment_sent_to_client_to_signed_by_client_hours ;;

  }

  dimension: sow_time_amendment_sent_to_employee_to_signed_by_employee_hours {
    hidden: yes
    type: number
    description: "Number of hours between the time that the amendment was sent sent to the employee and the time that the amendment was signed by the employee."
    sql: ${TABLE}.sow_time_amendment_sent_to_employee_to_signed_by_employee_hours ;;

  }

  dimension: sow_total_processing_time_hours {
    hidden: yes
    type: number
    description: "Total hours taken for processing the SOW record. Time between created_at and client_signed_at."
    sql: ${TABLE}.sow_total_processing_time_hours ;;

  }

  dimension: sow_deel_processing_time_hours {
    hidden: yes
    type: number
    description: "Processing time in hours, only including the amount of time in which Deel was the dependency (i.e. excluding employee and client signature times)"
    sql: ${TABLE}.sow_deel_processing_time_hours ;;

  }

  dimension: sow_time_amendment_sent_to_client_to_signed_by_client_business_hours {
    hidden: yes
    type: number
    description: "Number of business hours between the time that the amendment was sent sent to the client and the time that the amendment was signed by the client."
    sql: ${TABLE}.sow_time_amendment_sent_to_client_to_signed_by_client_business_hours ;;

  }

  dimension: sow_time_amendment_sent_to_employee_to_signed_by_employee_business_hours {
    hidden: yes
    type: number
    description: "Number of business hours between the time that the amendment was sent to the employee and the time that the amendment was signed by the employee."
    sql: ${TABLE}.sow_time_amendment_sent_to_employee_to_signed_by_employee_business_hours ;;

  }

  dimension: sow_total_processing_time_business_hours {
    hidden: yes
    type: number
    description: "Total business hours taken for processing the SOW record. Time between created_at and client_signed_at."
    sql: ${TABLE}.sow_total_processing_time_business_hours ;;

  }

  dimension: sow_deel_processing_time_business_hours {
    hidden: yes
    type: number
    description: "Processing time in business hours, only including the amount of time in which Deel was the dependency (i.e. excluding employee and client signature times)"
    sql: ${TABLE}.sow_deel_processing_time_business_hours ;;

  }

  dimension: has_onboarding_details {
    hidden: yes
    type: yesno
    description: "Flag indicating whether the contract has Onboarding data"
    sql: ${TABLE}.has_onboarding_details ;;

  }

  dimension: onboarding_is_cancelled {
    type: yesno
    group_label: "Onboarding flags"
    description: "T/F - Indicates if the onboarding is cancelled."
    sql: ${TABLE}.onboarding_is_cancelled ;;

  }

  dimension: onboarding_onboarding_id {
    type: number
    group_label: "IDs"
    description: "Unique ID representing the onboarding process associated with the contract."
    sql: ${TABLE}.onboarding_onboarding_id ;;

  }

  dimension: onboarding_current_step {
    type: string
    group_label: "Onboarding Info"
    description: "Currently active onboarding step."
    sql: ${TABLE}.onboarding_current_step ;;

  }

  dimension: onboarding_employee_manager_link {
    type: string
    group_label: "Admin Links"
    description: "Admin link to the employee's manager."
    sql: ${TABLE}.onboarding_employee_manager_link ;;
    html:
          <a href="{{ value }}" target="_blank">
            <img src="http://www.google.com/s2/favicons?domain=admin.deel.network" height="16" width="16" style="vertical-align: middle;">
            <span>{{ value }}</span>
          </a>
         ;;
    label: "Onboarding Employee Manager Link"
  }

  dimension: onboarding_is_completed {
    type: yesno
    group_label: "Onboarding flags"
    description: "Flag indicating if onboarding is completed"
    sql: ${TABLE}.onboarding_is_completed ;;

  }

  dimension: onboarding_onboarding_compliance_docs_status {
    type: string
    group_label: "Onboarding Info"
    description: "Current status of compliance docs check in onboarding."
    sql: ${TABLE}.onboarding_onboarding_compliance_docs_status ;;

  }

  dimension: onboarding_onboarding_payroll_and_compliance_details_status {
    type: string
    group_label: "Onboarding Info"
    description: "Current status of payroll_and_compliance_details step in onboarding."
    sql: ${TABLE}.onboarding_onboarding_payroll_and_compliance_details_status ;;

  }

  dimension: onboarding_onboarding_work_eligibility_status {
    type: string
    group_label: "Onboarding Info"
    description: "Current status of work_eligibility step in onboarding."
    sql: ${TABLE}.onboarding_onboarding_work_eligibility_status ;;

  }

  dimension: onboarding_onboarding_ea_general_status {
    type: string
    group_label: "Onboarding Info"
    description: "Current status of ea_general step in onboarding"
    sql: ${TABLE}.onboarding_onboarding_ea_general_status ;;

  }

  dimension: onboarding_onboarding_ea_additional_details_status {
    type: string
    group_label: "Onboarding Info"
    description: "Current status of ea_additional_details step in onboarding."
    sql: ${TABLE}.onboarding_onboarding_ea_additional_details_status ;;

  }

  dimension: onboarding_onboarding_ea_signing_status {
    type: string
    group_label: "Onboarding Info"
    description: "Current status of ea_signing step in onboarding."
    sql: ${TABLE}.onboarding_onboarding_ea_signing_status ;;

  }

  dimension: onboarding_awaiting_countersign_affiliate_status {
    type: string
    group_label: "Onboarding Info"
    description: "Current status of countersign_affiliate step in onboarding."
    sql: ${TABLE}.onboarding_awaiting_countersign_affiliate_status ;;

  }

  dimension: onboarding_awaiting_countersign_bank_details_status {
    type: string
    group_label: "Onboarding Info"
    description: "Current status of countersign_bank_details step in onboarding"
    sql: ${TABLE}.onboarding_awaiting_countersign_bank_details_status ;;

  }

  dimension: onboarding_awaiting_countersign_deposit_status {
    type: string
    group_label: "Onboarding Info"
    description: "Current status of countersign_deposit step in onboarding"
    sql: ${TABLE}.onboarding_awaiting_countersign_deposit_status ;;

  }

  dimension_group: onboarding_created_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Created/Updated Timestamps"
    description: "Date when onboarding flow was created"
    sql: ${TABLE}.onboarding_created_at ;;

  }

  dimension_group: onboarding_updated_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Created/Updated Timestamps"
    description: "Date when onboarding data was last updated"
    sql: ${TABLE}.onboarding_updated_at ;;

  }

  dimension: onboarding_work_eligibility_data_issue_url {
    hidden: yes
    type: string
    description: "JIRA URL associated with the work eligibility data issue in onboarding."
    sql: ${TABLE}.onboarding_work_eligibility_data_issue_url ;;

  }

  dimension: onboarding_work_eligibility_data_issue_key {
    hidden: yes
    type: string
    description: "JIRA Issue key associated with the work eligibility data issue in onboarding."
    sql: ${TABLE}.onboarding_work_eligibility_data_issue_key ;;

  }

  dimension: onboarding_work_eligibility_data_onhold_description {
    hidden: yes
    type: string
    description: "Description of why work eligibility data is on hold in onboarding. Filled by Deel internally"
    sql: ${TABLE}.onboarding_work_eligibility_data_onhold_description ;;

  }

  dimension: onboarding_work_eligibility_data_onhold_eta_resume_date {
    type: string
    group_label: "Onboarding Timestamps"
    description: "Estimated resume date for onboarding while work eligibility data is on-hold"
    sql: ${TABLE}.onboarding_work_eligibility_data_onhold_eta_resume_date ;;
    label: "Work Eligibility On-hold ETA Resume At"
  }

  dimension: onboarding_work_eligibility_data_onhold_reason {
    type: string
    group_label: "Onboarding Info"
    description: "Technical flag indicating reason for putting work eligibility data on hold in onboarding."
    sql: ${TABLE}.onboarding_work_eligibility_data_onhold_reason ;;
    label: "Work Eligibility On-hold ETA Resume At"
  }

  dimension: onboarding_ea_signing_paused_reason {
    type: string
    group_label: "Onboarding Info"
    description: "Reason for EA signing being paused during onboarding."
    sql: ${TABLE}.onboarding_ea_signing_paused_reason ;;
    label: "EA Signing Paused Reason"
  }

  dimension: onboarding_ea_country_code {
    type: string
    group_label: "Onboarding Info"
    description: "Country code of the EA; extracted from EA Signing Data."
    sql: ${TABLE}.onboarding_ea_country_code ;;
    label: "EA Signing Country Code"
  }

  dimension_group: onboarding_ea_created_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp of when the EA was created; extracted from EA Signing Data."
    sql: ${TABLE}.onboarding_ea_created_at ;;
    label: "EA Signing Created At"
  }

  dimension: onboarding_ea_contract_title {
    type: string
    group_label: "Onboarding Info"
    description: "Contract title of the EA; extracted from EA Signing Data."
    sql: ${TABLE}.onboarding_ea_contract_title ;;
    label: "EA Signing Contract Title"
  }

  dimension: onboarding_is_ea_sent {
    type: yesno
    group_label: "Onboarding flags"
    description: "Boolean to indicate if the EA was sent; extracted from EA Signing Data."
    sql: ${TABLE}.onboarding_is_ea_sent ;;
    label: "Is EA Sent?"
  }

  dimension: onboarding_ea_template_id {
    type: string
    group_label: "IDs"
    description: "Template ID of the EA; extracted from EA Signing Data."
    sql: ${TABLE}.onboarding_ea_template_id ;;
  }

  dimension: onboarding_ea_signing_paused_estimated_resume_date {
    type: date
    group_label: "Onboarding Timestamps"
    description: "Estimated resume date of onboarding after EA signing has been paused"
    sql: ${TABLE}.onboarding_ea_signing_paused_estimated_resume_date ;;
    label: "EA Signing Paused ETA Resume At"
  }

  dimension: onboarding_active_compliance_docs_status {
    type: string
    group_label: "Onboarding Info"
    description: "Current status of compliance docs check - Only applies when contract is already active"
    sql: ${TABLE}.onboarding_active_compliance_docs_status ;;
    label: "Compliance Docs Status"
  }

  dimension: onboarding_active_employment_info_update_status {
    type: string
    group_label: "Onboarding Info"
    description: "Current status of employment info step - Only applies when contract is already active"
    sql: ${TABLE}.onboarding_active_employment_info_update_status ;;
    label: "Employment Info Update Status"
  }

  dimension: onboarding_active_payroll_info_update_status {
    type: string
    group_label: "Onboarding Info"
    description: "Current status of payroll info step - Only applies when contract is already active"
    sql: ${TABLE}.onboarding_active_payroll_info_update_status ;;
    label: "Payroll Info Update Status"
  }

  dimension: onboarding_active_missing_onboarding_data_status {
    type: string
    group_label: "Onboarding Info"
    description: "Current status of missing onboarding data step - Only applies when contract is already active"
    sql: ${TABLE}.onboarding_active_missing_onboarding_data_status ;;
    label: "Missing Data Status"
  }

  dimension: onboarding_post_active_tasks {
    hidden: yes
    type: string
    sql: ${TABLE}.onboarding_post_active_tasks ;;

  }

  dimension_group: onboarding_employee_clicked_activation_link_timestamp {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp from onboarding logs - employee opened email and clicked activation link."
    sql: ${TABLE}.onboarding_employee_clicked_activation_link_timestamp ;;

    label: "Employee Clicked Activation Link At"
  }

  dimension_group: onboarding_employee_provided_additional_info_timestamp_first_attempt {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp from onboarding logs - first time employee provided us with additional info."
    sql: ${TABLE}.onboarding_employee_provided_additional_info_timestamp_first_attempt ;;

    label: "Employee First Provided Additional Info At"
  }

  dimension_group: onboarding_employee_provided_additional_info_timestamp_last_attempt {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp from onboarding logs - last time employee provided us with additional info."
    sql: ${TABLE}.onboarding_employee_provided_additional_info_timestamp_last_attempt ;;

    label: "Employee Last Provided Additional Info At"
  }

  dimension_group: onboarding_employee_provided_payroll_compliance_details_timestamp_first_attempt {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp from onboarding logs - first time employee provided us with payroll compliance details."
    sql: ${TABLE}.onboarding_employee_provided_payroll_compliance_details_timestamp_first_attempt ;;

  }

  dimension_group: onboarding_employee_provided_payroll_compliance_details_timestamp_last_attempt {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp from onboarding logs - last time employee provided payroll compliance details."
    sql: ${TABLE}.onboarding_employee_provided_payroll_compliance_details_timestamp_last_attempt ;;

  }

  dimension_group: onboarding_employee_provided_work_eligibility_details_timestamp_first_attempt {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp from onboarding logs - first time employee provided work eligibility details."
    sql: ${TABLE}.onboarding_employee_provided_work_eligibility_details_timestamp_first_attempt ;;

  }

  dimension_group: onboarding_employee_provided_work_eligibility_details_timestamp_last_attempt {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp from onboarding logs - last time employee provided work eligibility details."
    sql: ${TABLE}.onboarding_employee_provided_work_eligibility_details_timestamp_last_attempt ;;

  }

  dimension_group: onboarding_employee_provided_compliance_docs_timestamp_first_attempt {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp from onboarding logs - first time employee provided us with compliance docs."
    sql: ${TABLE}.onboarding_employee_provided_compliance_docs_timestamp_first_attempt ;;

  }

  dimension_group: onboarding_employee_provided_compliance_docs_timestamp_last_attempt {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp from onboarding logs - last time employee provided us with compliance docs."
    sql: ${TABLE}.onboarding_employee_provided_compliance_docs_timestamp_last_attempt ;;

  }

  dimension_group: onboarding_employee_provided_bank_details_timestamp_first_attempt {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp from onboarding logs - first time employee provided us with bank details."
    sql: ${TABLE}.onboarding_employee_provided_bank_details_timestamp_first_attempt ;;

  }

  dimension_group: onboarding_employee_provided_bank_details_timestamp_last_attempt {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp from onboarding logs - last time employee provided us with bank details."
    sql: ${TABLE}.onboarding_employee_provided_bank_details_timestamp_last_attempt ;;

  }

  dimension_group: onboarding_ex_approved_additonal_info_timestamp {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp from onboarding logs - final EX approval of additional info."
    sql: ${TABLE}.onboarding_ex_approved_additonal_info_timestamp ;;

  }

  dimension_group: onboarding_ex_approved_payroll_compliance_details_timestamp {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp from onboarding logs - final EX approval of payroll compliance details."
    sql: ${TABLE}.onboarding_ex_approved_payroll_compliance_details_timestamp ;;

  }

  dimension_group: onboarding_ex_approved_compliance_docs_timestamp {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp from onboarding logs - final EX approval of compliance docs."
    sql: ${TABLE}.onboarding_ex_approved_compliance_docs_timestamp ;;

  }

  dimension_group: onboarding_ex_approved_work_eligibility_details_timestamp {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp from onboarding logs - final EX approval of work eligibility details."
    sql: ${TABLE}.onboarding_ex_approved_work_eligibility_details_timestamp ;;

  }

  dimension_group: onboarding_ex_sent_ea_timestamp_first_attempt {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp from onboarding logs - first time EA was sent by EX agent."
    sql: ${TABLE}.onboarding_ex_sent_ea_timestamp_first_attempt ;;

  }

  dimension_group: onboarding_ex_sent_ea_timestamp_last_attempt {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp from onboarding logs - last time EA was sent by EX agent."
    sql: ${TABLE}.onboarding_ex_sent_ea_timestamp_last_attempt ;;

  }

  dimension_group: onboarding_employee_signed_ea_timestamp {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp from onboarding logs - EA was signed by employee."
    sql: ${TABLE}.onboarding_employee_signed_ea_timestamp ;;

  }

  dimension_group: onboarding_deposit_marked_as_paid_timestamp {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp when the deposit was marked as paid in Employee Manager during onboarding."
    sql: ${TABLE}.onboarding_deposit_marked_as_paid_timestamp ;;

  }

  dimension_group: onboarding_all_docs_approved_waiting_for_ea_countersign_timestamp {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp indicating when all documents were approved, waiting for EA countersign during onboarding."
    sql: ${TABLE}.onboarding_all_docs_approved_waiting_for_ea_countersign_timestamp ;;

  }

  dimension_group: onboarding_employee_onboarded_timestamp {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp when the employee was successfully onboarded."
    sql: ${TABLE}.onboarding_employee_onboarded_timestamp ;;

  }

  dimension_group: onboarding_deel_countersigned_ea_timestamp {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp when Deel countersigned EA during onboarding."
    sql: ${TABLE}.onboarding_deel_countersigned_ea_timestamp ;;

  }

  dimension: onboarding_number_of_employee_agreements_sent {
    hidden: yes
    type: number
    description: "Count of employee agreements sent in onboarding."
    sql: ${TABLE}.onboarding_number_of_employee_agreements_sent ;;

  }

  dimension: onboarding_number_of_total_rejections {
    hidden: yes
    type: number
    description: "Total count of rejections in onboarding."
    sql: ${TABLE}.onboarding_number_of_total_rejections ;;

  }

  dimension: onboarding_number_of_additional_details_rejections {
    type: number
    group_label: "Onboarding Info"
    description: "Count of rejections in additional details in onboarding."
    sql: ${TABLE}.onboarding_number_of_additional_details_rejections ;;

  }

  dimension: onboarding_number_of_compliance_docs_rejections {
    type: number
    group_label: "Onboarding Info"
    description: "Count of rejections in compliance docs in onboarding."
    sql: ${TABLE}.onboarding_number_of_compliance_docs_rejections ;;

  }

  dimension: onboarding_number_of_work_eligibility_rejections {
    hidden: yes
    type: number
    description: "Count of rejections in work eligibility in onboarding."
    sql: ${TABLE}.onboarding_number_of_work_eligibility_rejections ;;

  }

  dimension: onboarding_number_of_payroll_details_rejections {
    hidden: yes
    type: number
    description: "Count of rejections in payroll details in onboarding."
    sql: ${TABLE}.onboarding_number_of_payroll_details_rejections ;;

  }

  dimension_group: onboarding_work_eligibility_put_onhold_timestamp {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp when work eligibility data was put on hold in onboarding."
    sql: ${TABLE}.onboarding_work_eligibility_put_onhold_timestamp ;;

  }

  dimension_group: onboarding_ea_signing_paused_timestamp {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp when EA signing was paused during onboarding."
    sql: ${TABLE}.onboarding_ea_signing_paused_timestamp ;;

  }

  dimension_group: onboarding_cancelled_timestamp {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp when the onboarding was cancelled."
    sql: ${TABLE}.onboarding_cancelled_timestamp ;;

  }

  dimension_group: onboarding_ex_rejected_additonal_info_timestamp {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp from onboarding logs - final EX rejection of additional info."
    sql: ${TABLE}.onboarding_ex_rejected_additonal_info_timestamp ;;

  }

  dimension_group: onboarding_ex_rejected_payroll_compliance_details_timestamp {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp from onboarding logs - final EX rejection of payroll compliance details."
    sql: ${TABLE}.onboarding_ex_rejected_payroll_compliance_details_timestamp ;;

  }

  dimension_group: onboarding_ex_rejected_compliance_docs_timestamp {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp from onboarding logs - final EX rejection of compliance docs."
    sql: ${TABLE}.onboarding_ex_rejected_compliance_docs_timestamp ;;

  }

  dimension_group: onboarding_ex_rejected_work_eligibility_details_timestamp {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp from onboarding logs - final EX rejection of work eligibility details."
    sql: ${TABLE}.onboarding_ex_rejected_work_eligibility_details_timestamp ;;

  }

  dimension_group: onboarding_active_employee_provided_compliance_docs_timestamp_last_attempt {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp of the employee's last attempt to provide compliance docs during onboarding if the onboarding flow is currently active."
    sql: ${TABLE}.onboarding_active_employee_provided_compliance_docs_timestamp_last_attempt ;;

    label: "Employee Provided Compliance Docs At"
  }

  dimension_group: onboarding_active_employee_updated_employment_info_timestamp_last_attempt {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp of th employee's last attempt to update employment info during onboarding if the onboarding flow is currently active"
    sql: ${TABLE}.onboarding_active_employee_updated_employment_info_timestamp_last_attempt ;;

    label: "Employee Updated Employment Info At"
  }

  dimension_group: onboarding_active_employee_updated_payroll_info_timestamp_last_attempt {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp of th employee's last attempt to update payroll info during onboarding if the onboarding flow is currently active."
    sql: ${TABLE}.onboarding_active_employee_updated_payroll_info_timestamp_last_attempt ;;
    label: "Employee Updates Payroll Info At"

  }

  dimension_group: onboarding_active_employee_provided_mising_data_timestamp_last_attempt {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp of th employee's last attempt to provide missing data during onboarding if the onboarding flow is currently active."
    sql: ${TABLE}.onboarding_active_employee_provided_mising_data_timestamp_last_attempt ;;

    label: "Employee Provided Missing At"
  }

  dimension_group: onboarding_active_ex_approved_compliance_docs_timestamp_last_attempt {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp of the final EX approval of compliance docs during onboarding if the onboarding flow is currently active."
    sql: ${TABLE}.onboarding_active_ex_approved_compliance_docs_timestamp_last_attempt ;;

    label: "HRX Approved Compliance Docs At"
  }

  dimension_group: onboarding_active_ex_approved_employment_info_timestamp_last_attempt {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp of the final EX approval of employment info during onboarding if the onboarding flow is currently active."
    sql: ${TABLE}.onboarding_active_ex_approved_employment_info_timestamp_last_attempt ;;

  }

  dimension_group: onboarding_active_ex_approved_payroll_info_timestamp_last_attempt {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp of the final EX approval of payroll info during onboarding if the onboarding flow is currently active."
    sql: ${TABLE}.onboarding_active_ex_approved_payroll_info_timestamp_last_attempt ;;

  }

  dimension_group: onboarding_active_ex_approved_mising_data_timestamp_last_attempt {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Onboarding Timestamps"
    description: "Timestamp of the final EX approval of missing data during onboarding if the onboarding flow is currently active."
    sql: ${TABLE}.onboarding_active_ex_approved_mising_data_timestamp_last_attempt ;;

  }

  dimension: onboarding_cancellation_actioner_email {
    type: string
    hidden: yes
    description: "Actioner email who cancelled an onboarding"
    sql: ${TABLE}.onboarding_cancellation_actioner_email ;;

  }

  dimension: onboarding_cancellation_actioner_type {
    type: string
    group_label: "Onboarding Info"
    description: "Type of an actioner who cancelled an onboarding - internal or external."
    sql: ${TABLE}.onboarding_cancellation_actioner_type ;;

  }

  dimension: onboarding_has_more_than_one_employee_agreement_sent {
    type: yesno
    group_label: "Onboarding flags"
    description: "T/F - Indicates if more than one employee agreement has been sent."
    sql: ${TABLE}.onboarding_has_more_than_one_employee_agreement_sent ;;

  }

  dimension: onboarding_onboarding_checklist_items_done {
    type: string
    group_label: "Onboarding Info"
    description: "Number of checklist items done in onboarding out of the following 5: Start onboarding, Review EA Additional Details, Payroll Compliance Details, Compliance Docs, Sign EA."
    sql: ${TABLE}.onboarding_onboarding_checklist_items_done ;;

  }

  dimension: onboarding_invited_employee_email {
    type: string
    hidden: yes
    description: "Contractor email when sending invitation"
    sql: ${TABLE}.onboarding_invited_employee_email ;;

  }

  dimension: onboarding_is_ea_signed_by_employee {
    type: yesno
    group_label: "Onboarding flags"
    description: "T/F - Indicates if the EA in onboarding is signed by the employee."
    sql: ${TABLE}.onboarding_is_ea_signed_by_employee ;;

  }

  dimension: onboarding_last_actioner_email {
    hidden: yes
    type: string
    description: "Email of the last actioner so far in the EOR contract onboarding flow"
    sql: ${TABLE}.onboarding_last_actioner_email ;;

  }

  dimension: onboarding_has_additional_info_provided {
    type: yesno
    group_label: "Onboarding flags"
    description: "T/F - Indicates if EA additional info has been provided during onboarding"
    sql: ${TABLE}.onboarding_has_additional_info_provided ;;

  }

  dimension: onboarding_has_compliance_docs_provided {
    type: yesno
    group_label: "Onboarding flags"
    description: "T/F - Indicates if compliance docs have been provided by the employee during onboarding."
    sql: ${TABLE}.onboarding_has_compliance_docs_provided ;;

  }

  dimension: onboarding_has_payroll_and_compliance_details_provided {
    type: yesno
    group_label: "Onboarding flags"
    description: "T/F - Indicates if payroll and compliance details have been provided by the employee during onboarding."
    sql: ${TABLE}.onboarding_has_payroll_and_compliance_details_provided ;;

  }

  dimension: onboarding_has_work_eligibility_provided {
    type: yesno
    group_label: "Onboarding flags"
    description: "T/F - Indicates if work eligibility details have been provided by the employee during onboarding"
    sql: ${TABLE}.onboarding_has_work_eligibility_provided ;;

  }

  dimension: onboarding_onboarding_duration_days {
    type: number
    group_label: "Onboarding Durations"
    description: "Total duration of onboarding in days."
    sql: ${TABLE}.onboarding_onboarding_duration_days ;;

    label: "Created to Countersigned Days"
  }

  dimension: onboarding_onboarding_duration_business_days {
    hidden: yes
    type: number
    description: "Duration of onboarding in business days."
    sql: ${TABLE}.onboarding_onboarding_duration_business_days ;;

  }

  dimension: onboarding_is_ea_countersigned {
    type: yesno
    group_label: "Onboarding flags"
    description: "T/F - Indicates if the EA in onboarding is countersigned by Deel"
    sql: ${TABLE}.onboarding_is_ea_countersigned ;;

  }

  dimension: onboarding_duration_hours_since_employee_provided_additional_info_last_attempt {
    type: number
    group_label: "Onboarding Durations"
    description: "Duration in hours since the last attempt by the employee to provide additional info during onboarding."
    sql: ${TABLE}.onboarding_duration_hours_since_employee_provided_additional_info_last_attempt ;;

    label: "Hours Since Employee Provided Additional Info"
  }

  dimension: onboarding_duration_business_hours_since_employee_provided_additional_info_last_attempt {
    type: number
    group_label: "Onboarding Durations"
    description: "Duration in business hours since the last attempt by the employee to provide additional info during onboarding."
    sql: ${TABLE}.onboarding_duration_business_hours_since_employee_provided_additional_info_last_attempt ;;

    label: "Business Hours Since Employee Provided Additional Info"
  }

  dimension: onboarding_duration_hours_since_employee_provided_compliance_docs_last_attempt {
    type: number
    group_label: "Onboarding Durations"
    description: "Duration in hours since the last attempt by the employee to provide compliance docs during onboarding."
    sql: ${TABLE}.onboarding_duration_hours_since_employee_provided_compliance_docs_last_attempt ;;

    label: "Hours Since Employee Provided Compliance Docs"
  }

  dimension: onboarding_duration_business_hours_since_employee_provided_compliance_docs_last_attempt {
    type: number
    group_label: "Onboarding Durations"
    description: "Duration in business hours since the last attempt by the employee to provide compliance docs during onboarding."
    sql: ${TABLE}.onboarding_duration_business_hours_since_employee_provided_compliance_docs_last_attempt ;;

    label: "Business Hours Since Employee Provided Compliance Docs"
  }

  dimension: onboarding_duration_hours_since_employee_provided_payroll_compliance_details_last_attempt {
    type: number
    group_label: "Onboarding Durations"
    description: "Duration in hours since the last attempt by the employee to provide payroll compliance details during onboarding."
    sql: ${TABLE}.onboarding_duration_hours_since_employee_provided_payroll_compliance_details_last_attempt ;;

    label: "Hours Since Employee Provided Payroll Compliance Details"
  }

  dimension: onboarding_duration_business_hours_since_employee_provided_payroll_compliance_details_last_attempt {
    type: number
    group_label: "Onboarding Durations"
    description: "Duration in business hours since the last attempt by the employee to provide payroll compliance details during onboarding."
    sql: ${TABLE}.onboarding_duration_business_hours_since_employee_provided_payroll_compliance_details_last_attempt ;;

    label: "Business Hours Since Employee Provided Payroll Compliance Details"
  }

  dimension: onboarding_duration_hours_since_employee_provided_work_eligibility_details_last_attempt {
    type: number
    group_label: "Onboarding Durations"
    description: "Duration in hours since the last attempt by the employee to provide work eligibility details during onboarding."
    sql: ${TABLE}.onboarding_duration_hours_since_employee_provided_work_eligibility_details_last_attempt ;;

    label: "Hours Since Employee Provided Work Eligibility Details"
  }

  dimension: onboarding_duration_business_hours_since_employee_provided_work_eligibility_details_last_attempt {
    type: number
    group_label: "Onboarding Durations"
    description: "Duration in business hours since the last attempt by the employee to provide work eligibility details during onboarding."
    sql: ${TABLE}.onboarding_duration_business_hours_since_employee_provided_work_eligibility_details_last_attempt ;;

    label: "Business Hours Since Employee Provided Work Eligibility Details"
  }

  dimension: onboarding_duration_hours_since_awaiting_to_send_employee_agreement_last_attempt {
    type: number
    group_label: "Onboarding Durations"
    description: "Duration in hours since the last attempt to send employee agreement during onboarding."
    sql: ${TABLE}.onboarding_duration_hours_since_awaiting_to_send_employee_agreement_last_attempt ;;

    label: "Hours Since Waiting to Send EA"
  }

  dimension: onboarding_duration_business_hours_since_awaiting_to_send_employee_agreement_last_attempt {
    type: number
    group_label: "Onboarding Durations"
    description: "Duration in business hours since the last attempt to send employee agreement during onboarding."
    sql: ${TABLE}.onboarding_duration_business_hours_since_awaiting_to_send_employee_agreement_last_attempt ;;

    label: "Business Hours Since Waiting to Send EA"
  }

  dimension: onboarding_duration_business_hours_since_oldest_event_actionable_by_deel {
    type: number
    group_label: "Onboarding Durations"
    description: "Duration in business hours since the oldest event actionable by Deel during onboarding."
    sql: ${TABLE}.onboarding_duration_business_hours_since_oldest_event_actionable_by_deel ;;

    label: "Business Hours Since Oldest Actionable Event by Deel"
  }

  dimension: onboarding_active_duration_hours_since_employee_provided_compliance_docs_last_attempt {
    hidden: yes
    type: number
    description: "Duration in hours since the employee's last attempt to provide compliance docs during onboarding if the onboarding flow is currently active."
    sql: ${TABLE}.onboarding_active_duration_hours_since_employee_provided_compliance_docs_last_attempt ;;

  }

  dimension: onboarding_active_duration_business_hours_since_employee_provided_compliance_docs_last_attempt {
    hidden: yes
    type: number
    description: "Duration in business hours since the active employee's last attempt to provide compliance docs during onboarding if the onboarding flow is currently active."
    sql: ${TABLE}.onboarding_active_duration_business_hours_since_employee_provided_compliance_docs_last_attempt ;;

  }

  dimension: onboarding_active_duration_hours_since_employee_updated_employment_info_last_attempt {
    hidden: yes
    type: number
    description: "Duration in hours since the employee's last attempt to update employment info during onboarding if the onboarding flow is currently active."
    sql: ${TABLE}.onboarding_active_duration_hours_since_employee_updated_employment_info_last_attempt ;;

  }

  dimension: onboarding_active_duration_business_hours_since_employee_updated_employment_info_last_attempt {
    hidden: yes
    type: number
    description: "Duration in business hours since the employee's last attempt to update employment info during onboarding if the onboarding flow is currently active."
    sql: ${TABLE}.onboarding_active_duration_business_hours_since_employee_updated_employment_info_last_attempt ;;

  }

  dimension: onboarding_active_duration_hours_since_employee_updated_payroll_info_last_attempt {
    hidden: yes
    type: number
    description: "Duration in hours since the employee's last attempt to update payroll info during onboarding if the onboarding flow is currently active."
    sql: ${TABLE}.onboarding_active_duration_hours_since_employee_updated_payroll_info_last_attempt ;;

  }

  dimension: onboarding_active_duration_business_hours_since_employee_updated_payroll_info_last_attempt {
    hidden: yes
    type: number
    description: "Duration in business hours since the employee's last attempt to update payroll info during onboarding if the onboarding flow is currently active."
    sql: ${TABLE}.onboarding_active_duration_business_hours_since_employee_updated_payroll_info_last_attempt ;;

  }

  dimension: onboarding_active_duration_hours_since_employee_provided_mising_data_last_attempt {
    hidden: yes
    type: number
    description: "Duration in hours since the employee's last attempt to provide missing data during onboarding if the onboarding flow is currently active."
    sql: ${TABLE}.onboarding_active_duration_hours_since_employee_provided_mising_data_last_attempt ;;

  }

  dimension: onboarding_active_duration_business_hours_since_employee_provided_mising_data_last_attempt {
    hidden: yes
    type: number
    description: "Duration in business hours since the employee's last attempt to provide missing data during onboarding if the onboarding flow is currently active."
    sql: ${TABLE}.onboarding_active_duration_business_hours_since_employee_provided_mising_data_last_attempt ;;

  }

  dimension: onboarding_active_duration_hours_since_oldest_event_actionable_by_deel {
    type: number
    group_label: "Onboarding Durations"
    description: "Duration in hours since the oldest event actionable by Deel during onboarding if the onboarding flow is currently active."
    sql: ${TABLE}.onboarding_active_duration_hours_since_oldest_event_actionable_by_deel ;;

    label: "Hours Since Oldest Active Actionable Event by Deel"
  }

  dimension: onboarding_active_duration_business_hours_since_oldest_event_actionable_by_deel {
    type: number
    group_label: "Onboarding Durations"
    description: "Duration in business hours since the oldest event actionable by Deel during onboarding if the onboarding flow is currently active."
    sql: ${TABLE}.onboarding_active_duration_business_hours_since_oldest_event_actionable_by_deel ;;

    label: "Business Hours Since Oldest Active Actionable Event by Deel"
  }

  dimension: onboarding_duration_hours_since_welcome_email_sent {
    type: number
    group_label: "Onboarding Durations"
    description: "Duration in hours since the welcome email was sent during onboarding."
    sql: ${TABLE}.onboarding_duration_hours_since_welcome_email_sent ;;

    label: "Hours Since Welcome Email"
  }

  dimension: onboarding_duration_hours_since_ex_sent_ea_last_attempt {
    type: number
    group_label: "Onboarding Durations"
    description: "Duration in hours since the last attempt to send EA by the EX agent during onboarding."
    sql: ${TABLE}.onboarding_duration_hours_since_ex_sent_ea_last_attempt ;;

    label: "Business Hours Since Welcome Email"
  }

  dimension: onboarding_duration_hours_since_awaiting_additional_info_submit {
    type: number
    group_label: "Onboarding Durations"
    description: "Duration in hours since awaiting additional info submission during onboarding."
    sql: ${TABLE}.onboarding_duration_hours_since_awaiting_additional_info_submit ;;

    label: "Hours Since Awaiting Additional Info"
  }

  dimension: onboarding_duration_hours_since_awaiting_compliance_docs_submit {
    type: number
    group_label: "Onboarding Durations"
    description: "Duration in hours since awaiting compliance docs submission during onboarding."
    sql: ${TABLE}.onboarding_duration_hours_since_awaiting_compliance_docs_submit ;;

    label: "Business Hours Since Awaiting Additional Info"
  }

  dimension: onboarding_duration_hours_since_awaiting_payroll_and_compliance_details_submit {
    type: number
    group_label: "Onboarding Durations"
    description: "Duration in hours since awaiting payroll and compliance details submission during onboarding."
    sql: ${TABLE}.onboarding_duration_hours_since_awaiting_payroll_and_compliance_details_submit ;;

    label: "Hours Since Awaiting Payroll and Compliance Details"
  }

  dimension: onboarding_duration_hours_since_awaiting_work_eligibility_submit {
    type: number
    group_label: "Onboarding Durations"
    description: "Duration in hours since awaiting work eligibility submission during onboarding."
    sql: ${TABLE}.onboarding_duration_hours_since_awaiting_work_eligibility_submit ;;

    label: "Hours Since Awaiting Work Eligibility"
  }

  dimension: onboarding_duration_hours_since_additional_info_rejected {
    type: number
    group_label: "Onboarding Durations"
    description: "Duration in hours since the additional info was rejected during onboarding."
    sql: ${TABLE}.onboarding_duration_hours_since_additional_info_rejected ;;

    label: "Hours Since Additional Info Rejected"
  }

  dimension: onboarding_duration_hours_since_compliance_docs_rejected {
    type: number
    group_label: "Onboarding Durations"
    description: "Duration in hours since compliance docs were rejected during onboarding."
    sql: ${TABLE}.onboarding_duration_hours_since_compliance_docs_rejected ;;

    label: "Hours Since Compliance Docs Rejected"
  }

  dimension: onboarding_duration_hours_since_payroll_and_compliance_details_rejected {
    type: number
    group_label: "Onboarding Durations"
    description: "Duration in hours since payroll and compliance details were rejected during onboarding."
    sql: ${TABLE}.onboarding_duration_hours_since_payroll_and_compliance_details_rejected ;;

    label: "Hours Since Payroll and Compliance Details Rejected"
  }

  dimension: onboarding_duration_hours_since_work_eligibility_rejected {
    type: number
    group_label: "Onboarding Durations"
    description: "Duration in hours since work eligibility was rejected during onboarding."
    sql: ${TABLE}.onboarding_duration_hours_since_work_eligibility_rejected ;;

    label: "Hours Since Work Eligibility Rejected"
  }

  dimension: onboarding_duration_hours_since_work_eligibility_put_onhold {
    hidden: yes
    type: number
    description: "Duration in hours since work eligibility was put on hold during onboarding."
    sql: ${TABLE}.onboarding_duration_hours_since_work_eligibility_put_onhold ;;

  }

  dimension: onboarding_duration_hours_since_ea_signing_paused {
    type: number
    group_label: "Onboarding Durations"
    description: "Duration in hours since EA signing was paused during onboarding."
    sql: ${TABLE}.onboarding_duration_hours_since_ea_signing_paused ;;

    label: "Hours Since EA Signing Paused"
  }

  dimension: onboarding_duration_hours_since_last_onboarding_update {
    hidden: yes
    type: number
    description: "Duration in hours since the last data update (updated_at) during onboarding."
    sql: ${TABLE}.onboarding_duration_hours_since_last_onboarding_update ;;

  }

  dimension: onboarding_duration_business_hours_since_last_onboarding_update {
    hidden: yes
    type: number
    description: "Duration in business hours since the last data update (updated_at) during onboarding."
    sql: ${TABLE}.onboarding_duration_business_hours_since_last_onboarding_update ;;

  }

  dimension: onboarding_is_aged_or_expired {
    type: yesno
    group_label: "Onboarding flags"
    description: "T/F - Indicates if the onboarding is aged or expired, e.g. it has been over 20-30 days since the last significant progress"
    sql: ${TABLE}.onboarding_is_aged_or_expired ;;

  }

  dimension: onboarding_aged_or_expired_category {
    hidden: yes
    type: string
    description: "Indicates the category of onboarding if it's aged or expired (e.g. 'No activity for >20 days')"
    sql: ${TABLE}.onboarding_aged_or_expired_category ;;

  }

  dimension: onboarding_is_actionable_by_deel {
    type: yesno
    group_label: "Onboarding flags"
    description: "T/F - Indicates if the onboarding is actionable by Deel (e.g. Onboarding is awaiting review)"
    sql: ${TABLE}.onboarding_is_actionable_by_deel ;;

  }

  dimension: onboarding_is_active_actionable_by_deel {
    type: yesno
    group_label: "Onboarding flags"
    description: "T/F - Indicates if the onboarding is active and is actionable by Deel (e.g. Onboarding is awaiting review)"
    sql: ${TABLE}.onboarding_is_active_actionable_by_deel ;;

  }

  dimension: has_termination_details {
    group_label: "Termination Flags"
    type: yesno
    description: "Flag indicating if the contract has a termination flow associated with it. Does not include cancelled termination flows."
    sql: ${TABLE}.has_termination_details ;;

  }

  dimension: is_termination_in_progress {
    group_label: "Termination Flags"
    type: number
    description: "Flag indicating if termination is in progress"
    sql: ${TABLE}.is_termination_in_progress ;;

  }

  dimension: is_termination_completed {
    group_label: "Termination Flags"
    type: number
    description: "Flag indicating if termination is completed"
    sql: ${TABLE}.is_termination_completed ;;

  }

  dimension: has_termination_requested_during_probation_period {
    group_label: "Termination Flags"
    type: yesno
    description: "Flag indicating whether termination was requested during the probation period."
    sql: ${TABLE}.has_termination_requested_during_probation_period ;;
  }

  dimension: termination_is_automated_resignation_flow_enabled_on_country {
    group_label: "Termination Flags"
    type: yesno
    description: "Flag indicating whether the automated resignation flow was used or not in the resignation process"
    sql: ${TABLE}.termination_is_automated_resignation_flow_enabled_on_country ;;
  }

  dimension_group: requested_termination_timezone {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Termination Timestamps"
    description: "Desired end date specified in Termination, in the timezone of the contract."
    sql: ${TABLE}.requested_termination_timezone ;;

  }

  dimension_group: amended_start_timezone {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Contract Milestones"
    description: "Start date of the contract in contract's timezone, but only applies if the start date has been amended within an SOW amendment. Otherwise, this field is null."
    sql: ${TABLE}.amended_start_timezone ;;

  }

  dimension: termination_termination_id {
    group_label: "IDs"
    type: number
    description: "primary key Id of the termination"
    sql: ${TABLE}.termination_termination_id ;;

  }

  dimension: termination_requester_id {
    group_label: "Termination details"
    hidden: yes
    type: number
    description: "Id of the requester"
    sql: ${TABLE}.termination_requester_id ;;

  }

  dimension: termination_ex_assignee_id {
    group_label: "Termination details"
    hidden: yes
    type: number
    description: "Id of the EX assignee"
    sql: ${TABLE}.termination_ex_assignee_id ;;

  }

  dimension: termination_old_termination_id {
    group_label: "Termination details"
    hidden: yes
    type: number
    description: "Id from the termination in the old schema"
    sql: ${TABLE}.termination_old_termination_id ;;

  }

  dimension: termination_xstate_template_id {
    group_label: "Termination details"
    hidden: yes
    type: string
    description: "Reference to the template used for creating the machine instance"
    sql: ${TABLE}.termination_xstate_template_id ;;

  }

  dimension: termination_resignation_template_id {
    group_label: "Termination details"
    hidden: yes
    type: number
    description: "Reference to the resignation template used"
    sql: ${TABLE}.termination_resignation_template_id ;;

  }

  dimension: termination_prm_status {
    group_label: "Termination details"
    hidden: yes
    type: string
    description: "PRM request statuses, which only take place when a PRM reviewed the termination request"
    sql: ${TABLE}.termination_prm_status ;;

  }

  dimension: termination_severance_state {
    group_label: "Termination details"
    hidden: yes
    type: string
    description: "Severance state"
    sql: ${TABLE}.termination_severance_state ;;

  }

  dimension: termination_final_invoice_type {
    group_label: "Termination Info"
    type: string
    description: "type If the final payment will be off cycle or on cycle"
    sql: ${TABLE}.termination_final_invoice_type ;;

  }

  dimension: termination_pto_state {
    group_label: "Termination details"
    hidden: yes
    type: string
    description: "PTO state"
    sql: ${TABLE}.termination_pto_state ;;

  }

  dimension: termination_legal_fee_state {
    group_label: "Termination Info"
    type: string
    description: "Termination legal fee state (AMOUNT, NO_NEED, or TBD)"
    sql: ${TABLE}.termination_legal_fee_state ;;

  }

  dimension: termination_triggered_by {
    group_label: "Termination Info"
    type: string
    description: "Enum to show if flow was triggered by client or employee, defaults to client"
    sql: ${TABLE}.termination_triggered_by ;;

  }

  dimension: termination_cancelled_by {
    hidden: yes
    group_label: "Termination details"
    type: number
    description: "Who cancelled the termination"
    sql: ${TABLE}.termination_cancelled_by ;;

  }

  dimension: count_cancelled_terminations {
    type: number
    group_label: "Termination details"
    description: "Number of cancelled terminations of the EOR contract"
    sql: ${TABLE}.count_cancelled_terminations ;;
  }

  dimension: termination_type {
    group_label: "Termination Info"
    type: string
    description: "Termination type"
    sql: ${TABLE}.termination_type ;;

  }

  dimension: termination_status {
    group_label: "Termination Info"
    type: string
    description: "Current termination status"
    sql: ${TABLE}.termination_status ;;

  }

  dimension: termination_csm_review_step__status {
    group_label: "Termination Info"
    type: string
    description: "Status of CSM review step"
    sql: ${TABLE}.termination_csm_review_step__status ;;

  }

  dimension: termination_legal_review_step__status {
    group_label: "Termination Info"
    type: string
    description: "Status of legal review step"
    sql: ${TABLE}.termination_legal_review_step__status ;;

  }

  dimension: termination_deposit_refund_step__status {
    hidden: yes
    group_label: "Termination details"
    type: string
    description: "Status of deposit refund step"
    sql: ${TABLE}.termination_deposit_refund_step__status ;;

  }

  dimension: termination_end_details_step__status {
    group_label: "Termination Info"
    type: string
    description: "Status of end details step"
    sql: ${TABLE}.termination_end_details_step__status ;;

  }

  dimension: termination_documents_step__status {
    group_label: "Termination Info"
    type: string
    description: "Status of documents step"
    sql: ${TABLE}.termination_documents_step__status ;;

  }

  dimension: termination_legal_review_step__severance_type {
    hidden: yes
    group_label: "Termination details"
    type: string
    description: "Severance type from legal review step"
    sql: ${TABLE}.termination_legal_review_step__severance_type ;;

  }

  dimension: termination_request_step__reason {
    group_label: "Termination Info"
    type: string
    description: "Reason why termination was requested"
    sql: ${TABLE}.termination_request_step__reason ;;

  }

  dimension: termination_request_step__additional_reason {
    group_label: "Termination Info"
    type: string
    description: "Additional reason why termination was requested"
    sql: ${TABLE}.termination_request_step__additional_reason ;;

  }

  dimension: termination_request_step__reason_detail {
    group_label: "Termination Info"
    type: string
    description: "Detailed reason / open comment why termination was requested"
    sql: ${TABLE}.termination_request_step__reason_detail ;;

  }

  dimension: termination_request_step__severance_type {
    hidden: yes
    group_label: "Termination details"
    type: string
    description: "Severance type on request step"
    sql: ${TABLE}.termination_request_step__severance_type ;;

  }

  dimension: termination_ex_assignee_email {
    group_label: "Termination Info"
    type: string
    description: "Email of EX assignee to termination flow"
    sql: ${TABLE}.termination_ex_assignee_email ;;

  }

  dimension: termination_active_termination_step {
    group_label: "Termination Info"
    type: string
    description: "Steps in the termination process are consecutive, so only one at the time is active. This dimensions indicates which step is currently ongoing.List of all steps:
    - Cancelled
    - Cancelled
    - Request step
    - EX review step
    - CSM review step
    - Legal review step
    - Resignation step
    - End details step
    - Offboarding payments step
    - Documents step
    - Unenrollment step
    - Off cycle step
    - Fee and adjustments step
    - Deposit refund step"
    sql: ${TABLE}.termination_active_termination_step ;;

  }

  dimension: termination_hrx_actionable_step {
    group_label: "Termination Info"
    type: string
    description: "Dimension indicates what's the current actionable step by HRX team. If termination is not currently actionable by HRX team, value would be null.
    List of all HRX actionable steps:
    - AWAITING_EX_REVIEW
    - AWAITING_EMPLOYEE_SIGNATURE
    - CONFIRMED_EMPLOYEE_SIGNED
    - AWAITING_CLIENT_EMPLOYEE_NOTIFICATION
    - AWAITING_TERMINATION_DOCS_CONFIRMATION
    - AWAITING_OFFBOARDING_PAYMENTS_CONFIRMATION
    - AWAITING_END_DETAILS_CONFIRMATION
    - AWAITING_UNENROLLMENT_CONFIRMATION"
    sql: ${TABLE}.termination_hrx_actionable_step ;;

  }

  dimension: termination_last_confirmed_step {
    group_label: "Termination Info"
    type: string
    description: "The last step in the termination process that has been confirmed."
    sql: ${TABLE}.termination_last_confirmed_step ;;

  }

  dimension: termination_unenrollment_status {
    group_label: "Termination Info"
    type: string
    description: "'Confirmed' if unenrollment step has been confirmed. Otherwise, 'Not confirmed'"
    sql: ${TABLE}.termination_unenrollment_status ;;

  }

  dimension: termination_deposit_refund_status {
    group_label: "Termination Info"
    type: string
    description: "'Confirmed' if deposit refund step has been confirmed. Otherwise, 'Not confirmed'"
    sql: ${TABLE}.termination_deposit_refund_status ;;

  }

  dimension: termination_aged_or_expired_category {
    hidden: yes
    group_label: "Termination details"
    type: string
    description: "Indicates 'Documents being processed longer than 10 b-days' or 'Requested over 14 days ago' for the termination flow"
    sql: ${TABLE}.termination_aged_or_expired_category ;;

  }

  dimension: termination_fees_and_adjustments_status {
    hidden: yes
    group_label: "Termination details"
    type: string
    description: "'Confirmed' if deposit fees and adjustments step has been confirmed. Otherwise, 'Not confirmed'"
    sql: ${TABLE}.termination_fees_and_adjustments_status ;;

  }

  dimension: termination_off_cycle_status {
    hidden: yes
    group_label: "Termination details"
    type: string
    description: "'Confirmed' if off-cycle step has been confirmed. Otherwise, 'Not confirmed'"
    sql: ${TABLE}.termination_off_cycle_status ;;

  }

  dimension: termination_severance_amount {
    group_label: "Termination details"
    hidden: yes
    type: number
    description: "Either cash value or amount of severanceTimeUnit"
    sql: ${TABLE}.termination_severance_amount ;;

  }

  dimension: termination_pto_amount {
    group_label: "Termination details"
    hidden: yes
    type: number
    description: "Either cash value or amount of pto"
    sql: ${TABLE}.termination_pto_amount ;;

  }

  dimension: termination_legal_fee_amount {
    group_label: "Termination Info"
    type: number
    description: "Either cash value or TBD legal fee"
    sql: ${TABLE}.termination_legal_fee_amount ;;

  }

  dimension: termination_time_off_used_in_days {
    group_label: "Termination details"
    hidden: yes
    type: string
    description: "Time off used in days total"
    sql: ${TABLE}.termination_time_off_used_in_days ;;

  }

  dimension: termination_request_step__severance_amount {
    hidden: yes
    group_label: "Termination details"
    type: number
    description: "Severance amount on request step"
    sql: ${TABLE}.termination_request_step__severance_amount ;;

  }

  dimension: termination_days_since_end_date {
    group_label: "Termination Durations"
    type: number
    description: "Number of days since termination end date"
    sql: ${TABLE}.termination_days_since_end_date ;;

  }

  dimension_group: termination_time_from_created_to_documents_confirmed {
    group_label: "Termination Timestamps"
    type: duration
    intervals: [hour, day]
    description: "Number of hours between when the termination was created at when documents were confirmed (documents_step__confirmed_at)"
    sql_start: ${termination_created_at_time} ;;
    sql_end: ${termination_documents_step__confirmed_at_time} ;;
  }

  dimension: termination_confirmed_severance_amount {
    group_label: "Termination Info"
    type: string
    description: "Severance amount if confirmed. If not, then 'Not confirmed'"
    sql: ${TABLE}.termination_confirmed_severance_amount ;;

  }

  dimension: termination_days_since_created {
    hidden: yes
    group_label: "Termination details"
    type: number
    description: "Number of days since the termination was created"
    sql: ${TABLE}.termination_days_since_created ;;

  }

  dimension: termination_request_hours_to_confirmed {
    hidden: yes
    group_label: "Termination details"
    type: number
    description: "Duration in hours between confirmed step (Request) and previous step."
    sql: ${TABLE}.termination_request_hours_to_confirmed ;;

  }

  dimension: termination_ex_review_hours_to_confirmed {
    hidden: yes
    group_label: "Termination details"
    type: number
    description: "Duration in hours between confirmed step (EX Review) and previous step."
    sql: ${TABLE}.termination_ex_review_hours_to_confirmed ;;

  }

  dimension: termination_csm_review_hours_to_confirmed {
    hidden: yes
    group_label: "Termination details"
    type: number
    description: "Duration in hours between confirmed step (CSM Review) and previous step."
    sql: ${TABLE}.termination_csm_review_hours_to_confirmed ;;

  }

  dimension: termination_legal_review_hours_to_confirmed {
    hidden: yes
    group_label: "Termination details"
    type: number
    description: "Duration in hours between confirmed step (Legal Review) and previous step."
    sql: ${TABLE}.termination_legal_review_hours_to_confirmed ;;

  }

  dimension: termination_resignation_hours_to_confirmed {
    hidden: yes
    group_label: "Termination details"
    type: number
    description: "Duration in hours between confirmed step (Resignation) and previous step."
    sql: ${TABLE}.termination_resignation_hours_to_confirmed ;;

  }

  dimension: termination_end_details_hours_to_confirmed {
    hidden: yes
    group_label: "Termination details"
    type: number
    description: "Duration in hours between confirmed step (End Details) and previous step."
    sql: ${TABLE}.termination_end_details_hours_to_confirmed ;;

  }

  dimension: termination_offboarding_payments_hours_to_confirmed {
    hidden: yes
    group_label: "Termination details"
    type: number
    description: "Duration in hours between confirmed step (Offboarding Payments) and previous step."
    sql: ${TABLE}.termination_offboarding_payments_hours_to_confirmed ;;

  }

  dimension: termination_documents_hours_to_confirmed {
    hidden: yes
    group_label: "Termination details"
    type: number
    description: "Duration in hours between confirmed step (Documents) and previous step."
    sql: ${TABLE}.termination_documents_hours_to_confirmed ;;

  }

  dimension: termination_unenrollment_hours_to_confirmed {
    hidden: yes
    group_label: "Termination details"
    type: number
    description: "Duration in hours between confirmed step (Unenrollment) and previous step."
    sql: ${TABLE}.termination_unenrollment_hours_to_confirmed ;;

  }

  dimension: termination_offcycle_invoice_hours_to_confirmed {
    hidden: yes
    group_label: "Termination details"
    type: number
    description: "Duration in hours between confirmed step (Offcycle) and previous step."
    sql: ${TABLE}.termination_offcycle_invoice_hours_to_confirmed ;;

  }

  dimension: termination_fee_and_adjustments_hours_to_confirmed {
    hidden: yes
    group_label: "Termination details"
    type: number
    description: "Duration in hours between confirmed step (Fee and adjustments) and previous step."
    sql: ${TABLE}.termination_fee_and_adjustments_hours_to_confirmed ;;

  }

  dimension: termination_deposit_hours_to_confirmed {
    hidden: yes
    group_label: "Termination details"
    type: number
    description: "Duration in hours between confirmed step (Deposit) and previous step."
    sql: ${TABLE}.termination_deposit_hours_to_confirmed ;;

  }

  dimension: termination_hours_from_request_to_unenrollment_confirmed {
    group_label: "Termination Durations"
    type: number
    description: "Duration to complete step in hours, calculated as the time from termination created date to unenrollment step confirmed at."
    sql: ${TABLE}.termination_hours_from_request_to_unenrollment_confirmed ;;

  }

  dimension: termination_employee_experience_processing_time_hours {
    group_label: "Termination Durations"
    type: number
    description: "Processing time in hours by HRX team. It includes steps: EX review, end details, offboarding payments, doucuments, unenrollment."
    sql: ${TABLE}.termination_employee_experience_processing_time_hours ;;
  }

  dimension: termination_employee_experience_processing_time_business_hours {
    group_label: "Termination Durations"
    type: number
    description: "Processing time in business hours by HRX team (excluding weekends). It includes steps: EX review, end details, offboarding payments, doucuments, unenrollment."
    sql: ${TABLE}.termination_employee_experience_processing_time_business_hours ;;

  }

  dimension: termination_active_step_documents_duration_business_days {
    hidden: yes
    group_label: "Termination details"
    type: number
    description: "Processing time in business days (excluding weekends) of Documents step, only when currently active. When completed then null."
    sql: ${TABLE}.termination_active_step_documents_duration_business_days ;;

  }

  dimension: termination_is_sensitive {
    group_label: "Termination details"
    hidden: yes
    type: yesno
    description: "True if the termination is set as sensitive"
    sql: ${TABLE}.termination_is_sensitive ;;

  }

  dimension: termination_is_addressable {
    group_label: "Termination Flags"
    type: yesno
    description: "True if the eor termination is addressable. Defined by a combination of Reason and Additional Reasons."
    sql: ${TABLE}.termination_is_addressable ;;

  }

  dimension: termination_ex_review_step__is_csm_input_required {
    group_label: "Termination details"
    hidden: yes
    type: yesno
    description: "True if CSM input is required"
    sql: ${TABLE}.termination_ex_review_step__is_csm_input_required ;;

  }

  dimension: termination_ex_review_step__is_legal_input_required {
    group_label: "Termination details"
    hidden: yes
    type: yesno
    description: "True if legal input is required"
    sql: ${TABLE}.termination_ex_review_step__is_legal_input_required ;;

  }

  dimension: termination_documents_step__is_employee_informed {
    hidden: yes
    group_label: "Termination details"
    type: yesno
    description: "True if employee has been informed about termination"
    sql: ${TABLE}.termination_documents_step__is_employee_informed ;;

  }

  dimension: termination_is_migrated {
    group_label: "Termination details"
    hidden: yes
    type: yesno
    description: "Is termination record migrated from previous termination flow? (T/F)"
    sql: ${TABLE}.termination_is_migrated ;;

  }

  dimension: termination_offboarding_payments_step__is_severance_confirmed {
    hidden: yes
    group_label: "Termination details"
    type: yesno
    description: "Is severance confirmed on offboarding payment step? (T/F)"
    sql: ${TABLE}.termination_offboarding_payments_step__is_severance_confirmed ;;

  }

  dimension: termination_has_client_provided_consent_to_get_hired {
    group_label: "Termination details"
    hidden: yes
    type: yesno
    description: "Indicates if client provided consent to get hired"
    sql: ${TABLE}.termination_has_client_provided_consent_to_get_hired ;;

  }

  dimension: termination_is_employee_staying_with_deel {
    group_label: "Termination Flags"
    type: yesno
    description: "User selected TRUE when asked if employee is staying with Deel. In the case that the user did not select any option,
    we assume that this is FALSE."
    sql: ${TABLE}.termination_is_employee_staying_with_deel ;;

  }

  dimension: termination_is_employee_notified_by_client {
    group_label: "Termination Flags"
    type: yesno
    description: "Flag indicating whether or not employee was notified about the termination by the client during the documents step"
    sql: ${TABLE}.termination_is_employee_notified_by_client ;;

  }

  dimension: termination_is_final_invoice_confirmed {
    group_label: "Termination Flags"
    type: yesno
    description: "Flag indicating whether final invoice has been confirmed as part of the termination flow"
    sql: ${TABLE}.termination_is_final_invoice_confirmed ;;

  }

  dimension: termination_is_aged_or_expired {
    group_label: "Termination Flags"
    type: yesno
    description: "Flag indicating if the termination was requested over 14 days ago"
    sql: ${TABLE}.termination_is_aged_or_expired ;;

  }

  dimension: termination_is_termination_general_duration_sla_breached {
    hidden: yes
    group_label: "Termination details"
    type: yesno
    description: "Flag indicating if the overall time to process the termination breaches a specified SLA (e.g. 120 hours). Applies if termination is an actual termination and not a resignation."
    sql: ${TABLE}.termination_is_termination_general_duration_sla_breached ;;

  }

  dimension: termination_is_termination_ex_duration_sla_breached {
    hidden: yes
    group_label: "Termination details"
    type: yesno
    description: "Flag indicating if the time for EX to process the termination breaches a specified SLA (e.g. 72 hours). Applies if termination is an actual termination and not a resignation."
    sql: ${TABLE}.termination_is_termination_ex_duration_sla_breached ;;

  }

  dimension: termination_is_resignation_general_duration_sla_breached {
    hidden: yes
    group_label: "Termination details"
    type: yesno
    description: "Flag indicating if the overall time to process the termination breaches a specified SLA (e.g. 120 hours). Applies if termination is a resignation"
    sql: ${TABLE}.termination_is_resignation_general_duration_sla_breached ;;

  }

  dimension: termination_is_resignation_ex_duration_sla_breached {
    group_label: "Termination Flags"
    type: yesno
    description: "Flag indicating if the time for EX to process the termination breaches a specified SLA (e.g. 72 hours). Applies if termination is a resignation"
    sql: ${TABLE}.termination_is_resignation_ex_duration_sla_breached ;;

  }

  dimension: termination_is_termination_ex_duration_excluding_weekends_sla_breached {
    group_label: "Termination Flags"
    type: yesno
    description: "Flag indicating if the time for EX to process the termination breaches a specified SLA (e.g. 72 hours) excluding weekends. Applies if termination is an actual termination and not a resignation."
    sql: ${TABLE}.termination_is_termination_ex_duration_excluding_weekends_sla_breached ;;

  }

  dimension: termination_is_resignation_ex_duration_excluding_weekends_sla_breached {
    group_label: "Termination Flags"
    type: yesno
    description: "Flag indicating if the time for EX to process the termination breaches a specified SLA (e.g. 72 hours) excluding weekends. Applies if termination is a resignation"
    sql: ${TABLE}.termination_is_resignation_ex_duration_excluding_weekends_sla_breached ;;

  }

  dimension_group: termination_desired_end {
    group_label: "Termination Timestamps"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.requested_termination_timezone ;;

  }

  dimension_group: termination_end {
    group_label: "Termination Timestamps"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.termination_end_date ;;

  }

  dimension_group: termination_cancelled_at {
    group_label: "Termination Timestamps"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    description: "When the termination was cancelled"
    sql: ${TABLE}.termination_cancelled_at ;;

  }

  dimension_group: termination_created_at {
    group_label: "Termination Timestamps"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      month_name,
      year
    ]
    sql: ${TABLE}.termination_created_at ;;

  }

  dimension_group: termination_updated_at {
    group_label: "Termination Timestamps"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    description: "Timestamp when termination flow was last updated"
    sql: ${TABLE}.termination_updated_at ;;

  }

  dimension_group: termination_request_step__confirmed_at {
    group_label: "Termination Timestamps"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    description: "Timestamp when step Request was confirmed (finished)"
    sql: ${TABLE}.termination_request_step__confirmed_at ;;

  }

  dimension_group: termination_ex_review_step__confirmed_at {
    group_label: "Termination Timestamps"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    description: "Timestamp when step EX review was confirmed (finished)"
    sql: ${TABLE}.termination_ex_review_step__confirmed_at ;;

  }

  dimension_group: termination_csm_review_step__confirmed_at {
    group_label: "Termination Timestamps"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    description: "Timestamp when step CSM review was confirmed (finished)"
    sql: ${TABLE}.termination_csm_review_step__confirmed_at ;;

  }

  dimension_group: termination_legal_review_step__confirmed_at {
    group_label: "Termination Timestamps"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    description: "Timestamp when step Legal review was confirmed (finished)"
    sql: ${TABLE}.termination_legal_review_step__confirmed_at ;;

  }

  dimension_group: termination_resignation_step__confirmed_at {
    group_label: "Termination Timestamps"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    description: "Timestamp when step Resignation was confirmed (finished)"
    sql: ${TABLE}.termination_resignation_step__confirmed_at ;;

  }

  dimension_group: termination_end_details_step__confirmed_at {
    group_label: "Termination Timestamps"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    description: "Timestamp when step End details was confirmed (finished)"
    sql: ${TABLE}.termination_end_details_step__confirmed_at ;;

  }

  dimension_group: termination_offboarding_payments_step__confirmed_at {
    group_label: "Termination Timestamps"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    description: "Timestamp when step Offboarding payments was confirmed (finished)"
    sql: ${TABLE}.termination_offboarding_payments_step__confirmed_at ;;

  }

  dimension_group: termination_documents_step__confirmed_at {
    group_label: "Termination Timestamps"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    description: "Timestamp when step Documents was confirmed (finished)"
    sql: ${TABLE}.termination_documents_step__confirmed_at ;;

  }

  dimension_group: termination_unenrollment_step__confirmed_at {
    group_label: "Termination Timestamps"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    description: "Timestamp when step Unenrollment was confirmed (finished)"
    sql: ${TABLE}.termination_unenrollment_step__confirmed_at ;;

  }

  dimension_group: termination_off_cycle_step__confirmed_at {
    group_label: "Termination Timestamps"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    description: "Timestamp when step Off cycle was confirmed (finished)"
    sql: ${TABLE}.termination_off_cycle_step__confirmed_at ;;

  }

  dimension_group: termination_fee_and_adjustments_step__confirmed_at {
    group_label: "Termination Timestamps"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    description: "Timestamp when step Fee and adjustments was confirmed (finished)"
    sql: ${TABLE}.termination_fee_and_adjustments_step__confirmed_at ;;

  }

  dimension_group: termination_deposit_refund_step__confirmed_at {
    group_label: "Termination Timestamps"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    description: "Timestamp when step Deposit refund was confirmed (finished)"
    sql: ${TABLE}.termination_deposit_refund_step__confirmed_at ;;

  }

  dimension_group: termination_deposit_refund_step__sent_at {
    group_label: "Termination Timestamps"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    description: "Time when we send the deposit refund back to the client"
    sql: ${TABLE}.termination_deposit_refund_step__sent_at ;;

  }

  dimension_group: termination_last_step_confirmed_at {
    group_label: "Termination Timestamps"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    description: "Dimension indicates what's the confirmed at timestamp of the latest completed termination step."
    sql: ${TABLE}.termination_last_step_confirmed_at ;;

  }

  dimension_group: termination_off_cycle_or_fee_and_adjustments_step__confirmed {
    group_label: "Termination Timestamps"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    description: "Timestamp when fee and adjustments step was confirmed, if available. If not, then timestamp when off-cycle step was confirmed"
    sql: ${TABLE}.termination_off_cycle_or_fee_and_adjustments_step__confirmed ;;

  }

  dimension_group: termination_notice_end {
    group_label: "Termination Info"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    description: "End of termination notice period"
    sql: ${TABLE}.termination_notice_end ;;

  }

  dimension: termination_confirmed_severance_time {
    group_label: "Termination Info"
    type: string
    description: "Field not working - pending fix"
    sql: ${TABLE}.termination_confirmed_severance_time ;;

  }

  dimension: termination_request_step__time_off_used_in_days_by_year {
    group_label: "Termination Info"
    type: string
    description: "Time of used in days split by year"
    sql: ${TABLE}.termination_request_step__time_off_used_in_days_by_year ;;

  }

  dimension: termination_current_statuses_array {
    group_label: "Termination Info"
    type: string
    description: "Array containing current statuses for termination record. Data derived from termination_flow_status table."
    sql: ${TABLE}.termination_current_statuses_array::text ;;

  }

  dimension: termination_client_documents_sent_offline {
    group_label: "Termination Flags"
    type: yesno
    sql: ${TABLE}.termination_client_documents_sent_offline ;;
    description: "Boolean field to determine if client signed off termination documents offline"
  }

  dimension: termination_employee_documents_sent_offline {
    group_label: "Termination details"
    type: yesno
    sql: ${TABLE}.termination_employee_documents_sent_offline ;;
    description: "Boolean field to determine if employee signed off termination documents offline"
  }

  dimension_group: updated_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Created/Updated Timestamps"
    description: "Timestamp when the EOR contract was last updated"
    sql: ${TABLE}.updated_at ;;

  }

  dimension_group: start_end_date_updated_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Contract Milestones"
    description: "Date when the start date or end date was last updated"
    sql: ${TABLE}.start_end_date_updated_at ;;

  }

  dimension: i9_deadline {
    type: date
    group_label: "I9 dimensions - US only"
    description: "Deadline for the I9 form"
    sql: ${TABLE}.i9_deadline ;;

  }

  dimension: i9_days_left_before_deadline {
    type: number
    group_label: "I9 dimensions - US only"
    description: "Days left before the deadline for the I9 form"
    sql: ${TABLE}.i9_days_left_before_deadline ;;

  }

  dimension_group: contract_anticipated_or_realized_end_date {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      month_name,
      year
    ]
    group_label: "Contract Milestones"
    sql: ${TABLE}.end_date ;;

  }

  dimension: benefit_effective_date {
    hidden: yes
    type: date
    sql: ${TABLE}.benefit_effective_date ;;

  }

  dimension: salary_end_date {
    type: date
    group_label: "SOW Info"
    sql: ${TABLE}.actual_end_date ;;

  }

  dimension: compensation_rate_number_2dp {
    type: string
    group_label: "SOW Info"
    description: "Annual salary in contract currency, cast as a string with 2 decimal places"
    sql: ${TABLE}.compensation_rate_number_2dp ;;

  }

  dimension: health_allowance {
    type: string
    group_label: "Benefit Info"
    sql: ${TABLE}.health_allowance ;;

  }

  dimension: health_insurance_plan_status {
    hidden: yes
    type: string
    sql: ${TABLE}.health_insurance_plan_status ;;

  }

  dimension_group: health_plan_enrolled_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Benefit Info"
    sql: ${TABLE}.health_plan_enrolled_at_date ;;

  }

  dimension: is_healthcare_benefit_offered {
    type: yesno
    group_label: "Benefit Info"
    description: "Flag (T/F) indicating if healthcare benefit was ever offered to an employee"
    sql: ${TABLE}.is_healthcare_benefit_offered ;;
  }

  dimension: is_life_benefit_offered {
    type: yesno
    group_label: "Benefit Info"
    description: "Flag (T/F) indicating if life insurance benefit was ever offered to an employee"
    sql: ${TABLE}.is_life_benefit_offered ;;
  }

  dimension: is_pension_benefit_offered {
    type: yesno
    group_label: "Benefit Info"
    description: "Flag (T/F) indicating if pension benefit was ever offered to an employee"
    sql: ${TABLE}.is_pension_benefit_offered ;;  }

  dimension: is_meal_voucher_benefit_offered {
    type: yesno
    group_label: "Benefit Info"
    sql: ${TABLE}.is_meal_voucher_offered ;;
    description: "Flag (T/F) indicating if benefit was ever offered to an employee"
  }

  dimension: is_fertility_benefit_offered {
    type: yesno
    group_label: "Benefit Info"
    sql: ${TABLE}.is_fertility_benefit_offered ;;
    description: "Flag (T/F) indicating if fertility benefit was ever offered to an employee"
  }

  dimension: is_mental_health_benefit_offered {
    type: yesno
    group_label: "Benefit Info"
    sql: ${TABLE}.is_mental_health_benefit_offered ;;
    description: "Flag (T/F) indicating if mental health benefit was ever offered to an employee"
  }

  dimension: is_enrolled_to_healthcare_benefit {
    type: yesno
    group_label: "Benefit Info"
    description: "Flag (T/F) indicating if employee is currently enrolled to a healthcare benefit"
    sql: ${TABLE}.is_enrolled_to_healthcare_benefit ;;
  }

  dimension: is_enrolled_to_life_benefit {
    type: yesno
    group_label: "Benefit Info"
    description: "Flag (T/F) indicating if employee is currently enrolled to a life insurance benefit"
    sql: ${TABLE}.is_enrolled_to_life_benefit ;;
  }

  dimension: is_enrolled_to_pension_benefit {
    type: yesno
    group_label: "Benefit Info"
    description: "Flag (T/F) indicating if employee is currently enrolled to a pension benefit"
    sql: ${TABLE}.is_enrolled_to_pension_benefit ;;
  }

  dimension: is_enrolled_to_meal_voucher_benefit {
    type: yesno
    group_label: "Benefit Info"
    description: "Flag (T/F) indicating if employee is currently enrolled to a meal voucher benefit"
    sql: ${TABLE}.is_enrolled_to_meal_voucher_benefit ;;
  }

  dimension: is_enrolled_to_fertility_benefit {
    type: yesno
    group_label: "Benefit Info"
    description: "Flag (T/F) indicating if employee is currently enrolled to a fertility benefit"
    sql: ${TABLE}.is_enrolled_to_fertility_benefit ;;
  }

  dimension: is_enrolled_to_mental_health_benefit {
    type: yesno
    group_label: "Benefit Info"
    description: "Flag (T/F) indicating if employee is currently enrolled to a mental health benefit"
    sql: ${TABLE}.is_enrolled_to_mental_health_benefit ;;
  }

  dimension: is_healthcare_benefit_mandatory {
    type: yesno
    group_label: "Benefit Info"
    description: "Flag (T/F) indicating if healthcare benefit is mandatory for the employee"
    sql: ${TABLE}.is_healthcare_benefit_mandatory ;;
  }

  dimension: is_life_benefit_mandatory {
    type: yesno
    group_label: "Benefit Info"
    description: "Flag (T/F) indicating if life insurance benefit is mandatory for the employee"
    sql: ${TABLE}.is_life_benefit_mandatory ;;
  }

  dimension: is_pension_benefit_mandatory {
    type: yesno
    group_label: "Benefit Info"
    description: "Flag (T/F) indicating if pension benefit is mandatory for the employee"
    sql: ${TABLE}.is_pension_benefit_mandatory ;;
  }

  dimension: is_meal_voucher_benefit_mandatory {
    type: yesno
    group_label: "Benefit Info"
    description: "Flag (T/F) indicating if meal voucher benefit is mandatory for the employee"
    sql: ${TABLE}.is_meal_voucher_benefit_mandatory ;;
  }

  dimension: is_fertility_benefit_mandatory {
    type: yesno
    group_label: "Benefit Info"
    description: "Flag (T/F) indicating if fertility benefit is mandatory for the employee"
    sql: ${TABLE}.is_fertility_benefit_mandatory ;;
  }

  dimension: is_mental_health_benefit_mandatory {
    type: yesno
    group_label: "Benefit Info"
    description: "Flag (T/F) indicating if mental health benefit is mandatory for the employee"
    sql: ${TABLE}.is_mental_health_benefit_mandatory ;;
  }

  dimension: eor_internal_name {
    type: string
    group_label: "EOR Entity details"
    description: "Internal EOR name"
    sql: ${TABLE}.eor_internal_name ;;
  }

  dimension: eor_name {
    type: string
    group_label: "EOR Entity details"
    description: "EOR short name - used for analytical purposes."
    sql: ${TABLE}.eor_name ;;
  }

  dimension: eor_email {
    type: string
    group_label: "EOR Entity details"
    description: "Email of EOR Entity"
    sql: ${TABLE}.eor_email ;;
  }

  dimension: eor_legal_name {
    type: string
    group_label: "EOR Entity details"
    description: "EOR legal entity name."
    sql: ${TABLE}.eor_legal_name ;;
  }

  dimension: eor_legal_entity_name {
    type: string
    group_label: "EOR Entity details"
    sql: ${TABLE}.eor_legal_entity_name ;;
    description: "Legal Entity name of the EOR"
  }

  dimension: eor_state {
    type: string
    group_label: "EOR Entity details"
    description: "State of EOR Entity"
    sql: ${TABLE}.eor_state ;;
  }

  dimension: eor_city {
    type: string
    group_label: "EOR Entity details"
    description: "City of EOR Entity"
    sql: ${TABLE}.eor_city ;;
  }

  dimension: eor_address {
    type: string
    group_label: "EOR Entity details"
    description: "Address of EOR Entity"
    sql: ${TABLE}.eor_address ;;
  }

  dimension: eor_zip {
    type: number
    group_label: "EOR Entity details"
    description: "Zip code of EOR Entity"
    sql: ${TABLE}.eor_zip ;;
  }

  dimension_group: employee_selected_health_plan_enrolled {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Benefit Info"
    sql: ${TABLE}."EMPLOYEE_SELECTED_HEALTH_PLAN_ENROLLED_AT" ;;
  }

  dimension: number_of_dependents_on_plan {
    hidden: yes
    type: number
    description: "nan"
    sql: ${TABLE}."NUMBER_OF_DEPENDENTS_ON_PLAN" ;;
    group_label: "Healthcare - enrollment details"
  }

  dimension: eor_health_insurance_status {
    type: string
    group_label: "Benefit Info"
    description: "To deprecate? Investigate"
    sql: ${TABLE}."EOR_HEALTH_INSURANCE_STATUS" ;;
  }

  dimension: eor_country_insurance_fee {
    hidden: yes
    type: number
    description: "Country-scoped Insurance Fee. TO DO: validate if this field is still accurate."
    sql: ${TABLE}."EOR_COUNTRY_INSURANCE_FEE" ;;
  }

  dimension: eor_payroll_cycle_type {
    type: number
    group_label: "Payroll Info"
    description: "Payroll cycle type scoped by EOR - monthly or bimonthly."
    sql: ${TABLE}."EOR_PAYROLL_CYCLE_TYPE" ;;
  }
  dimension: eor_legal_entity_id {
    type: number
    group_label: "IDs"
    description: "ID of the EOR legal entity - can be used to join dim_legal_entity table."
    sql: ${TABLE}."EOR_LEGAL_ENTITY_ID" ;;
  }
  dimension: eor_icp_id {
    hidden: yes
    type: number
    group_label: "EOR"
    description: "ID of an ICP (In Country Partner)."
    sql: ${TABLE}."EOR_ICP_ID" ;;
  }
  dimension: eor_icp_name {
    type: string
    group_label: "EOR Entity details"
    description: "ID of the EOR's ICP (In Country Partner)."
    sql: ${TABLE}."EOR_ICP_NAME" ;;
  }
  dimension: eor_country_code {
    type: number
    group_label: "EOR Entity details"
    description: "ISO 2 alpha country code"
    sql: ${TABLE}."EOR_COUNTRY_CODE" ;;
  }
  dimension: eor_is_countersign_enabled {
    type: yesno
    group_label: "EOR Entity details"
    description: "Flag indicating if auto-countersign flow for amendments is enabled for the EOR"
    sql: ${TABLE}."EOR_IS_COUNTERSIGN_ENABLED" ;;
  }
  dimension_group: eor_auto_quote_validation_enabled_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    description: "Timestamp when auto quote validation was enabled for the EOR entity"
    sql: ${TABLE}."EOR_AUTO_QUOTE_VALIDATION_ENABLED_AT" ;;
    group_label: "EOR Entity details"
  }
  dimension: eor_billing_legal_entity_id {
    hidden: yes
    type: number
    group_label: "EOR Entity details"
    description: "ID of the EOR billing legal entity - can be used to join dim_legal_entity table."
    sql: ${TABLE}."EOR_BILLING_LEGAL_ENTITY_ID" ;;
  }
  dimension: eor_billing_legal_entity_name {
    type: string
    group_label: "EOR Entity details"
    description: "Name of legal entity for billing EOR"
    sql: ${TABLE}."EOR_BILLING_LEGAL_ENTITY_NAME" ;;
  }
  dimension: eor_profile_id {
    hidden: yes
    type: string
    group_label: "EOR"
    description: "Profile ID of the EOR - can be used to join dim_profile table."
    sql: ${TABLE}."EOR_PROFILE_ID" ;;
  }
  dimension: eor_has_health_insurance {
    type: yesno
    group_label: "EOR Entity details"
    description: "Investigate. This is all null, but original doc is: 'Info about health insurance offered by EOR - enabled or disabled.'"
    sql: ${TABLE}."EOR_HAS_HEALTH_INSURANCE" ;;
  }
  dimension: eor_is_affiliate {
    type: yesno
    group_label: "EOR Entity details"
    description: "Flag - is EOR an affiliate."
    sql: ${TABLE}."EOR_IS_AFFILIATE" ;;
  }
  dimension: eor_is_auto_quote_validation_enabled {
    type: yesno
    group_label: "EOR Entity details"
    description: "Flag indicating whether auto quote validation is enabled for the EOR entity"
    sql: ${TABLE}."EOR_IS_AUTO_QUOTE_VALIDATION_ENABLED" ;;
  }
  dimension: eor_is_countersigned_enabled {
    hidden: yes
    type: yesno
    group_label: "EOR"
    sql: ${TABLE}."EOR_IS_COUNTERSIGNED_ENABLED" ;;
  }
  dimension: eor_is_deel {
    hidden: yes
    type: yesno
    group_label: "EOR"
    description: "Flag - is EOR a Deel entity."
    sql: ${TABLE}."EOR_IS_DEEL" ;;
  }
  dimension: eor_is_enabled {
    type: yesno
    group_label: "EOR Entity details"
    description: "Flag indicates if EOR is currently active - can be used to hire employees."
    sql: ${TABLE}."EOR_IS_ENABLED" ;;
  }
  dimension: eor_is_internal {
    type: yesno
    group_label: "EOR Entity details"
    sql: ${TABLE}."EOR_IS_INTERNAL" ;;
  }
  dimension: eor_last_health_provider_id {
    type: number
    group_label: "IDs"
    description: "ID of last health provider EOR enrolled"
    sql: ${TABLE}."EOR_LAST_HEALTH_PROVIDER_ID" ;;
  }
  dimension: eor_legal_entity_phone_number {
    type: number
    group_label: "EOR Entity details"
    description: "Phone number of legal entity for billing EOR"
    sql: ${TABLE}."EOR_LEGAL_ENTITY_PHONE_NUMBER" ;;
  }
  dimension: eor_legal_entity_registration_number {
    type: number
    group_label: "EOR Entity details"
    description: "Registration number of legal entity for billing EOR"
    sql: ${TABLE}."EOR_LEGAL_ENTITY_REGISTRATION_NUMBER" ;;
  }
  dimension: eor_legal_entity_vat_id {
    type: number
    group_label: "EOR Entity details"
    description: "VAT ID of legal entity for billing EOR"
    sql: ${TABLE}."EOR_LEGAL_ENTITY_VAT_ID" ;;
  }
  dimension: eor_quote_currency {
    type: string
    group_label: "Quote Info"
    description: "Quote currency scoped by EOR"
    sql: ${TABLE}."EOR_QUOTE_CURRENCY" ;;
  }
  dimension: eor_sample_ea_file_name {
    type: string
    group_label: "EOR Entity details"
    description: "File name for EOR-specific Sample EA file. Scoped by EOR Entity"
    sql: ${TABLE}."EOR_SAMPLE_EA_FILE_NAME" ;;
  }
  dimension: eor_signatory_position {
    type: string
    group_label: "EOR Entity details"
    description: "EOR Signatory’s position at the EOR entity"
    sql: ${TABLE}."EOR_SIGNATORY_POSITION" ;;
  }
  dimension: eor_signer_name_on_sow_and_ea {
    type: string
    group_label: "EOR Entity details"
    description: "EOR (usually Deel) signatory's name used in SOW and EA"
    sql: ${TABLE}."EOR_SIGNER_NAME_ON_SOW_AND_EA" ;;
  }
  dimension: eor_country_start_date_buffer {
    hidden: yes
    type: number
    group_label: "EOR"
    description: "Country-scoped start date buffer. Presumably in Days."
    sql: ${TABLE}."EOR_COUNTRY_START_DATE_BUFFER" ;;
  }
  dimension_group: eor_early_invoice_enabled_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "EOR Entity details"
    description: "Time when EOR Early Invoices were enabled for the organization"
    sql: ${TABLE}."EOR_EARLY_INVOICE_ENABLED_AT" ;;
  }
  dimension: is_onboarding_cancelled {
    type: yesno
    group_label: "Onboarding flags"
    sql: case when ${onboarding_cancelled_timestamp_date} is not null then true else false end ;;
  }
  dimension: onboarding_has_qes {
    hidden: yes
    type: yesno
    group_label: "EOR"
    description: "Indicates if the contract SOW has a Qualified Electronic Signature"
    sql: ${TABLE}."onboarding_has_qes" ;;
  }
  dimension: onboarding_has_mobility_visa {
    type: yesno
    group_label: "Onboarding flags"
    description: "Indicates if the contract has a mobility visa"
    sql: ${TABLE}."ONBOARDING_HAS_MOBILITY_VISA" ;;
  }
  dimension: onboarding_has_ea_client_review {
    hidden: yes
    type: yesno
    group_label: "EOR"
    description: "Indicates if Onboarding has reached the EA Client review step"
    sql: ${TABLE}."onboarding_has_ea_client_review" ;;
  }
  dimension: onboarding_has_amendment_pre_ea {
    hidden: yes
    type: yesno
    group_label: "EOR"
    description: "Indicates if the contract had any SOW amendments before the EA was sent/signed."
    sql: ${TABLE}."onboarding_has_amendment_pre_ea" ;;
  }
  dimension: onboarding_has_no_obstacles {
    hidden: yes
    type: yesno
    group_label: "EOR"
    description: "Indicates if the contract did not encounter any obstacles included on this table"
    sql: ${TABLE}."onboarding_has_no_obstacles" ;;
  }
  dimension: onboarding_duration_percentile_group {
    type: yesno
    group_label: "Onboarding Durations"
    sql: ${TABLE}."onboarding_onboarding_duration_percentile_group" ;;
    label: "Percentile Group"
  }
  dimension: was_job_title_or_scope_edited_by_deel_employee {
    type: yesno
    group_label: "SOW Info"
    description: "Boolean indicating if job title/description was edited by an internal Deel employee to validate quote."
    sql: ${TABLE}."WAS_JOB_TITLE_OR_SCOPE_EDITED_BY_DEEL_EMPLOYEE" ;;
  }
  dimension: tax_reduction_application_status {
    type: string
    group_label: "Payments and Invoices"
    description: "Status of a tax reduction application"
    sql: ${TABLE}."TAX_REDUCTION_APPLICATION_STATUS" ;;
  }
  dimension: tax_reduction_client_status {
    type: string
    group_label: "Payments and Invoices"
    description: "What is the client status on tax reduction"
    sql: ${TABLE}."TAX_REDUCTION_CLIENT_STATUS" ;;
  }
  dimension: tax_reduction_employee_status {
    type: string
    group_label: "Payments and Invoices"
    description: "What is the employee status on tax reduction"
    sql: ${TABLE}."TAX_REDUCTION_EMPLOYEE_STATUS" ;;
  }
  dimension: tax_reduction_id {
    hidden: yes
    type: string
    group_label: "Tax reduction"
    description: "Primary key for tax_reduction table"
    sql: ${TABLE}."TAX_REDUCTION_ID" ;;
  }
  dimension: is_ai_validation_task_1_passed {
    type: yesno
    group_label: "Quote Info"
    description: "Indicates if AI Validation Task with ID 1 passed during the EOR Quote Creation process.
    This tests if any possible name of company, investors, or partners is mentioned in the Job Scope."
    sql: ${TABLE}."IS_AI_VALIDATION_TASK_1_PASSED" ;;
  }
  dimension: is_ai_validation_task_2_passed {
    type: yesno
    group_label: "Quote Info"
    description: "Indicates if AI Validation Task with ID 2 passed during the EOR Quote Creation process.
    This tests if the Job Scope is a correct and relevant job description for the Job Title."
    sql: ${TABLE}."IS_AI_VALIDATION_TASK_2_PASSED" ;;
  }
  dimension: is_ai_validation_task_3_passed {
    type: yesno
    group_label: "Quote Info"
    description: "Indicates if AI Validation Task with ID 3 passed during the EOR Quote Creation process.
    This tests if the Job Scope contains the following:
    - Seperate lists of requirements and responsibilities
    - Motivation points
    - Employee's education/qualifications/abilities
    - How to treat others or the style in which to communicate with them
    - Numerical KPIs
    - Words: you, they, we
    - Company general information such as company description or goals of the company"
    sql: ${TABLE}."IS_AI_VALIDATION_TASK_3_PASSED" ;;
  }
  dimension: is_ai_validation_task_4_passed {
    type: yesno
    group_label: "Quote Info"
    description: "Indicates if AI Validation Task with ID 4 passed during the EOR Quote Creation process.
    This tests if the Job Scope is too general/generic."
    sql: ${TABLE}."IS_AI_VALIDATION_TASK_4_PASSED" ;;
  }
  dimension: is_ai_validation_task_5_passed {
    type: yesno
    group_label: "Quote Info"
    description: "Indicates if AI Validation Task with ID 5 passed during the EOR Quote Creation process.
    This tests if the Job Scope contains any specific information on the following:
    Salary, work schedule, specific travel dates, information on budgeting, or information on holidays"
    sql: ${TABLE}."IS_AI_VALIDATION_TASK_5_PASSED" ;;
  }
  dimension: is_ai_validation_task_6_passed {
    type: yesno
    group_label: "Quote Info"
    description: "Boolean field to determine if the quote passed AI Task 6."
    sql: ${TABLE}."IS_AI_VALIDATION_TASK_38_PASSED" ;;
  }
  dimension_group: resubmitted_at {
    type: time
    description: "Timestamp when contract was resubmitted"
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Quote Timestamps"
    sql: ${TABLE}."RESUBMITTED_AT" ;;
  }
  dimension: is_early_invoice_in_contract_currency {
    type: yesno
    description: "Organization-level flag. If true, early invoices will be created in contract currency"
    group_label: "Payments and Invoices"
    sql: ${TABLE}."IS_EARLY_INVOICE_IN_CONTRACT_CURRENCY" ;;
  }
  dimension_group: org_first_eor_contract_onboarded_at {
    type: time
    description: "Timestamp when the contract's organization had its first EOR contract onboarding completed"
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}."ORG_FIRST_EOR_CONTRACT_ONBOARDED_AT" ;;
    group_label: "Organization"
  }
  dimension: is_org_first_eor_contract_onboarded {
    hidden: yes
    type: yesno
    description: "Flag indicating if the contract is its organization's first EOR contract that completed onboarding"
    sql: ${TABLE}."IS_ORG_FIRST_EOR_CONTRACT_ONBOARDED" ;;
  }
  dimension_group: org_first_eor_contract_created_at {
    type: time
    description: "Timestamp when the contract's organization created its first EOR contract."
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}."ORG_FIRST_EOR_CONTRACT_CREATED_AT" ;;
    group_label: "Organization"
  }
  dimension: is_org_first_eor_contract_created {
    type: yesno
    description: "Flag indicating if the contract is its organization's first EOR contract created."
    group_label: "Organization"
    sql: ${TABLE}."IS_ORG_FIRST_EOR_CONTRACT_CREATED" ;;
  }
  dimension: is_new_eor_organization {
    type: yesno
    description: "nan"
    group_label: "Organization"
    sql: ${TABLE}."IS_NEW_EOR_ORGANIZATION" ;;
  }
  dimension: eor_is_employee_agreement_countersign_enabled {
    type: yesno
    description: "Controls the automatic countersignature by Deel on the Employment Agreement docs"
    group_label: "EOR Entity details"
    sql: ${TABLE}."EOR_IS_EMPLOYEE_AGREEMENT_COUNTERSIGN_ENABLED" ;;
  }
  dimension: has_background_check {
    type: yesno
    description: "True if the contract is associated with a background check"
    group_label: "Contract Addons/Features"
    sql: ${TABLE}."HAS_BACKGROUND_CHECK" ;;
  }
  dimension: is_job_scope_and_title_from_template {
    hidden: yes
    type: yesno
    description: "Flag indicating if job scope was filled via a pre-existing template"
    sql: ${TABLE}."IS_JOB_SCOPE_AND_TITLE_FROM_TEMPLATE" ;;
  }
  dimension: is_probable_fake_quote {
    type: yesno
    description: "Flag indicating if EOR contract is most likely a fake quote. Not expected to be 100% accurate."
    group_label: "Contract Core Info"
    sql: ${TABLE}."IS_PROBABLE_FAKE_QUOTE" ;;
  }
  dimension_group: invitation_sent_at {
    type: time
    description: "Timestamp when email invitation was sent to employee"
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.invitation_date ;;
    group_label: "Contract Milestones"
  }
  dimension: was_in_mass_upload {
    type: yesno
    description: "True if the contract was created using the mass upload tool from the add people page"
    group_label: "Onboarding flags"
    sql: ${TABLE}."WAS_IN_MASS_UPLOAD" ;;
  }

  dimension_group: step_additional_details_completed_at {
    type: time
    group_label: "Onboarding Timestamps"
    description: "Timestamp when step_additional_details was completed."
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.additional_docs_submitted_date ;;
  }

  dimension_group: step_bank_details_completed_at {
    type: time
    group_label: "Onboarding Timestamps"
    description: "Timestamp when step_bank_details was completed."
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.bank_details_completed_date ;;
  }

  dimension_group: step_compliance_docs_completed_at {
    type: time
    group_label: "Onboarding Timestamps"
    description: "Timestamp when step_compliance_docs was completed."
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.compliance_docs_submitted_date ;;
  }

  dimension_group: step_deposit_completed_at {
    type: time
    group_label: "Onboarding Timestamps"
    description: "Timestamp when step_deposit was completed."
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}."STEP_DEPOSIT_COMPLETED_AT" ;;
  }

  dimension_group: step_sexual_harassment_training_completed_at {
    type: time
    group_label: "Onboarding Timestamps"
    description: "Timestamp when step_sexual_harassment was completed."
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}."STEP_SEXUAL_HARASSMENT_TRAINING_COMPLETED_AT" ;;
  }

  dimension_group: step_sign_contract_completed_at {
    type: time
    group_label: "Onboarding Timestamps"
    description: "Timestamp when step_sign_contract was completed."
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}."STEP_SIGN_CONTRACT_COMPLETED_AT" ;;
  }

  dimension_group: step_sign_up_completed_at {
    type: time
    group_label: "Onboarding Timestamps"
    description: "Timestamp when step_sign_up was completed."
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.sign_up_date ;;
  }

  dimension_group: step_signing_bonus_completed_at {
    type: time
    group_label: "Onboarding Timestamps"
    description: "Timestamp when step_signing_bonus was completed."
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}."STEP_SIGNING_BONUS_COMPLETED_AT" ;;
  }

  dimension_group: step_verify_your_identity_completed_at {
    type: time
    group_label: "Onboarding Timestamps"
    description: "Timestamp when step_verify_your_identity was completed."
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}."STEP_VERIFY_YOUR_IDENTITY_COMPLETED_AT" ;;
  }

  dimension: termination_is_deel_pto_confirmed {
    type: yesno
    description: "Boolean field to mark whether the client validated the PTO amount during the termination process"
    group_label: "Termination Flags"
    sql: ${TABLE}."TERMINATION_IS_DEEL_PTO_CONFIRMED" ;;
  }

  dimension: termination_is_pto_auto_confirmed {
    type: yesno
    description: "Boolean indicating whether EOR resignation was auto-confirmed"
    group_label: "Termination Flags"
    sql: ${TABLE}."TERMINATION_IS_PTO_AUTO_CONFIRMED" ;;
  }

  dimension: termination_has_client_accepted_resignation_request {
    label: "Has Client Accepted Resignation Request?"
    type: yesno
    description: "Boolean indicating whether EOR resignation was accepted by the client"
    group_label: "Termination Flags"
    sql: ${TABLE}.termination_has_client_accepted_resignation_request ;;
  }

  dimension: is_quote_from_draft {
    type: yesno
    description: "nan"
    group_label: "Quote Info"
    sql: ${TABLE}."IS_QUOTE_FROM_DRAFT" ;;
  }

  dimension_group: seniority_at {
    type: time
    description: "Applicable only to EORs that are transferred. Transfer settings must be enabled on Deel Engine for the respective country. The seniority date is the original start date."
    timeframes: [
      date,
      week,
      month
    ]
    sql: ${TABLE}."SENIORITY_DATE" ;;
    group_label: "SOW Timestamps"
  }

  dimension: termination_time_off_scheduled_until_end_date_hrx {
    type: number
    description: "Employee remaining PTO until end date, as inputted by HRX"
    group_label: "Termination Info"
    sql: ${TABLE}."TERMINATION_TIME_OFF_SCHEDULED_UNTIL_END_DATE_HRX" ;;
  }

  dimension: termination_time_off_scheduled_until_end_date_client {
    type: number
    description: "Employee remaining PTO until end date, as inputted by the client"
    group_label: "Termination Info"
    sql: ${TABLE}."TERMINATION_TIME_OFF_SCHEDULED_UNTIL_END_DATE_CLIENT" ;;
  }

  dimension: onboarding_ea_auto_send_errors {
    type: string
    description: "Comma-separated list of errors applying to the EA auto-send. Most values will be single values, not a list."
    group_label: "Onboarding Info"
    sql: ${TABLE}."ONBOARDING_EA_AUTO_SEND_ERRORS" ;;
  }

  dimension: onboarding_ea_auto_send_error_type {
    type: string
    description: "EA Auto-send error type, if there is an error."
    group_label: "Onboarding Info"
    sql: ${TABLE}."ONBOARDING_EA_AUTO_SEND_ERROR_TYPE" ;;
  }

  dimension: onboarding_ea_auto_send_error_title {
    type: string
    description: "EA Auto-send error title, if there is an error. Not all errors have titles."
    group_label: "Onboarding Info"
    sql: ${TABLE}."ONBOARDING_EA_AUTO_SEND_ERROR_TITLE" ;;
  }

  dimension: hris_profile_oid {
    type: string
    description: "Profile OID HRIS"
    group_label: "IDs"
    sql: ${TABLE}."HRIS_PROFILE_OID" ;;
  }

  dimension: hris_profile_id {
    type: string
    description: "Profile ID HRIS"
    group_label: "IDs"
    sql: ${TABLE}.hris_profile_id ;;
  }

  dimension: ea_template_id {
    type: string
    group_label: "IDs"
    description: "Template ID of the EA."
    sql: ${TABLE}.ea_template_id ;;
  }

  dimension_group: first_offboarding_calculator_usage_at {
    type: time
    description: "Timestamp when the client first used the offboarding calculator for the contract."
    timeframes: [
      date,
      week,
      month
    ]
    sql: ${TABLE}."FIRST_OFFBOARDING_CALCULATOR_USAGE_AT" ;;
    group_label: "Termination Info"
  }

  dimension_group: first_used_offboarding_assistant_to_end_contract_at {
    type: time
    description: "Timestamp when the client first used the Offboarding Assistant Request Contract End action for this contract"
    timeframes: [
      date,
      week,
      month
    ]
    sql: ${TABLE}.first_used_offboarding_assistant_to_end_contract_at ;;
    group_label: "Termination Info"
  }

  dimension: is_offboarding_calculator_used_before_termination {
    type: yesno
    description: "Flag indicating if client used the offboarding calculator for the contract before creating a termination. This is null if the contract does not have a corresponding termination."
    group_label: "Termination Info"
    sql: ${TABLE}."IS_OFFBOARDING_CALCULATOR_USED_BEFORE_TERMINATION" ;;
  }

  dimension: is_offboarding_assistant_used_to_request_termination {
    type: yesno
    description: "Flag indicating if client used the offboarding assistant request contract end action for the contract before creating a termination. This is null if the contract does not have a corresponding termination."
    group_label: "Termination Info"
    sql: ${TABLE}.is_offboarding_assistant_used_to_request_termination ;;
  }

  dimension: is_offboarding_tool_used_before_termination {
    type: yesno
    description: "Flag indicating if client used an offboarding tool before terminating this contract. This can be the cost calculator or the offboarding assistant. This is null if the contract does not have a corresponding termination."
    group_label: "Termination Info"
    sql: ${TABLE}.is_offboarding_tool_used_before_termination ;;
  }

  dimension: work_arrangement {
    type: string
    group_label: "IDs"
    description: "Arrangement type of work."
    sql: ${TABLE}.WORK_ARRANGEMENT ;;
  }

  dimension: work_arrangement_description {
    type: string
    group_label: "IDs"
    description: "Description (free text) for the work arrangement."
    sql: ${TABLE}.WORK_ARRANGEMENT_DESCRIPTION ;;
  }

  dimension: origin {
    type: string
    group_label: "Onboarding Info"
    description: "Inidicates whether the EOR Contract was created through the link in the EOR Cost Calculator."
    sql: ${TABLE}.ORIGIN ;;
  }

  dimension: incentive_plan_id {
    type: string
    group_label: "Incentives"
    description: "Unique identifier of the incentive plan"
    sql: ${TABLE}.INCENTIVE_PLAN_ID ;;
  }

  dimension: incentive_plan_type {
    type: string
    group_label: "Incentives"
    description: "Type of the incentive plan"
    sql: ${TABLE}.INCENTIVE_PLAN_TYPE ;;
  }

  dimension: incentive_plan_deposit_invoice_id {
    type: string
    group_label: "Incentives"
    description: "Join key to the Invoices table"
    sql: ${TABLE}.INCENTIVE_PLAN_DEPOSIT_INVOICE_ID ;;
  }

  dimension: incentive_plan_jira_issue_id {
    type: string
    group_label: "Incentives"
    description: "Unique identifier of the JIRA Issue"
    sql: ${TABLE}.INCENTIVE_PLAN_JIRA_ISSUE_ID ;;
  }

  dimension: incentive_plan_rejected_by_user_id {
    type: string
    group_label: "Incentives"
    description: "Reference to the user who rejected the incentive plan"
    sql: ${TABLE}.INCENTIVE_PLAN_REJECTED_BY_USER_ID ;;
  }

  dimension: incentive_plan_agreement_template_instance_id {
    type: string
    hidden: yes
    group_label: "Incentives"
    description: "Template instance ID of the incentive plan agreement"
    sql: ${TABLE}.INCENTIVE_PLAN_AGREEMENT_TEMPLATE_INSTANCE_ID ;;
  }

  dimension: incentive_plan_title {
    type: string
    group_label: "Incentives"
    description: "Title of the incentive plan"
    sql: ${TABLE}.INCENTIVE_PLAN_TITLE ;;
  }

  dimension: incentive_plan_timeframe {
    type: string
    group_label: "Incentives"
    description: "Timeframe for the incentive plan"
    sql: ${TABLE}.INCENTIVE_PLAN_TIMEFRAME ;;
  }

  dimension: incentive_plan_status {
    type: string
    group_label: "Incentives"
    description: "Status of the incentive plan"
    sql: ${TABLE}.INCENTIVE_PLAN_STATUS ;;
  }

  dimension: incentive_plan_conditions {
    type: string
    group_label: "Incentives"
    description: "Conditions of the incentive plan (only for 'Other' type)"
    sql: ${TABLE}.INCENTIVE_PLAN_CONDITIONS ;;
  }

  dimension: incentive_plan_deel_signature {
    type: string
    group_label: "Incentives"
    description: "Deel signature for the incentive plan agreement"
    sql: ${TABLE}.INCENTIVE_PLAN_DEEL_SIGNATURE ;;
  }

  dimension: incentive_plan_employee_signature {
    type: string
    group_label: "Incentives"
    description: "Employee signature for the incentive plan agreement"
    sql: ${TABLE}.INCENTIVE_PLAN_EMPLOYEE_SIGNATURE ;;
  }

  dimension: incentive_plan_rejection_reason {
    type: string
    group_label: "Incentives"
    description: "Rejection reason of the incentive plan"
    sql: ${TABLE}.INCENTIVE_PLAN_REJECTION_REASON ;;
  }

  dimension: incentive_plan_max_amount {
    type: number
    group_label: "Incentives"
    description: "Max amount of the incentive plan"
    sql: ${TABLE}.INCENTIVE_PLAN_MAX_AMOUNT ;;
  }

  dimension: incentive_plan_deposit_amount {
    type: number
    group_label: "Incentives"
    description: "Deposit amount of the incentive plan"
    sql: ${TABLE}.INCENTIVE_PLAN_DEPOSIT_AMOUNT ;;
  }

  dimension: incentive_plan_effective_date {
    type: string
    group_label: "Incentives"
    description: "Effective date of the incentive plan"
    sql: ${TABLE}.INCENTIVE_PLAN_EFFECTIVE_DATE ;;
  }

  dimension_group: incentive_plan_agreement_sent_at {
    type: time
    timeframes: [date, week, month, year]
    group_label: "Incentives"
    description: "Date when the incentive plan agreement was sent to the employee"
    sql: ${TABLE}.INCENTIVE_PLAN_AGREEMENT_SENT_AT ;;
  }

  dimension_group: incentive_plan_deel_signed_at {
    type: time
    timeframes: [date, week, month, year]
    group_label: "Incentives"
    description: "Deel sign date of the incentive plan agreement"
    sql: ${TABLE}.INCENTIVE_PLAN_DEEL_SIGNED_AT ;;
  }

  dimension_group: incentive_plan_employee_signed_at {
    type: time
    timeframes: [date, week, month, year]
    group_label: "Incentives"
    description: "Employee sign date of the incentive plan agreement"
    sql: ${TABLE}.INCENTIVE_PLAN_EMPLOYEE_SIGNED_AT ;;
  }

  dimension_group: incentive_plan_rejected_at {
    type: time
    timeframes: [date, week, month, year]
    group_label: "Incentives"
    description: "Rejection date of the incentive plan"
    sql: ${TABLE}.INCENTIVE_PLAN_REJECTED_AT ;;
  }

  dimension_group: incentive_plan_created_at {
    type: time
    timeframes: [date, week, month, year]
    group_label: "Incentives"
    description: "Timestamp when the incentive plan was created"
    sql: ${TABLE}.INCENTIVE_PLAN_CREATED_AT ;;
  }

  dimension_group: incentive_plan_updated_at {
    type: time
    timeframes: [date, week, month, year]
    group_label: "Incentives"
    description: "Timestamp when the incentive plan was last updated"
    sql: ${TABLE}.INCENTIVE_PLAN_UPDATED_AT ;;
  }

  dimension: incentive_plan_sales_quota_details {
    type: string
    group_label: "Incentives"
    description: "Details of the sales quota incentive plan (only for 'Sales Quota' type)"
    sql: ${TABLE}.INCENTIVE_PLAN_SALES_QUOTA_DETAILS ;;
  }

  dimension_group: bank_details_completed_at {
    type: time
    timeframes: [date, week, month, year]
    group_label: "Onboarding Info"
    description: "Timestamp when bank details where completed"
    sql: ${TABLE}.BANK_DETAILS_COMPLETED_DATE ;;
  }

  dimension_group: employee_agreement_sent_at {
    type: time
    timeframes: [date, week, month, year]
    group_label: "Onboarding Info"
    description: "Timestamp when EA was sent to the employee"
    sql: ${TABLE}.EMPLOYEE_AGREEMENT_SENT_AT ;;
  }

  dimension: termination_has_support_thread {
    type: yesno
    description: "Flag indicating if a support thread was opened for the termination."
    group_label: "Termination Info"
    sql: ${TABLE}."TERMINATION_HAS_SUPPORT_THREAD" ;;
  }

  dimension: pre_onboarding_is_not_invited {
    type:  yesno
    group_label: "Employee Manager"
    description: "Flag to identify contracts that haven't been invited for interview with HRX prior to be invited to Deel platform.Relevant for the UK only for compliance reasons"
    sql: ${TABLE}.onboarding_is_not_invited ;;
  }

  dimension: is_dfs_contract {
    type:  yesno
    group_label: "Contract Core Info"
    description: "Flag indicating whether or not the contract is a DFS contract"
    sql: ${TABLE}.is_dfs_contract ;;
  }

  dimension: offer_letter_id {
    type: string
    group_label: "EOR Offer Letters"
    description: "ID of the offer letter of the contract"
    sql: ${TABLE}.offer_letter_id ;;

  }

  dimension_group: offer_letter_created_at {
    type: time
    group_label: "EOR Offer Letters"
    timeframes: [time, date, week, month, year]
    description: "Timestamp when the offer letter was created"
    sql: ${TABLE}.offer_letter_created_at ;;

  }

  dimension_group: offer_letter_expires_at {
    type: time
    group_label: "EOR Offer Letters"
    timeframes: [time, date, week, month, year]
    description: "Timestamp when the offer letter expires"
    sql: ${TABLE}.offer_letter_expires_at ;;

  }

  dimension_group: offer_letter_updated_at {
    type: time
    group_label: "EOR Offer Letters"
    timeframes: [time, date, week, month, year]
    description: "Timestamp when the offer letter is updated"
    sql: ${TABLE}.offer_letter_updated_at ;;

  }

  dimension: offer_letter_experience {
    type: string
    group_label: "EOR Offer Letters"
    description: "Type of the offer letter template"
    sql: ${TABLE}.offer_letter_experience ;;

  }

  dimension: offer_letter_file_key {
    type: string
    group_label: "EOR Offer Letters"
    description: "Key of the file in the storage system"
    sql: ${TABLE}.offer_letter_file_key ;;

  }

  dimension: offer_letter_hide_fields {
    type: string
    group_label: "EOR Offer Letters"
    description: "Array of fields that should be hidden in the offer letter"
    sql: ${TABLE}.offer_letter_hide_fields ;;

  }

  dimension: offer_letter_rejection_reason {
    type: string
    group_label: "EOR Offer Letters"
    description: "Reason why the offer letter was rejected"
    sql: ${TABLE}.offer_letter_rejection_reason ;;

  }

  dimension: offer_letter_status {
    type: string
    group_label: "EOR Offer Letters"
    description: "Current status of the offer letter"
    sql: ${TABLE}.offer_letter_status ;;

  }

  dimension: offer_letter_option_id {
    type: number
    group_label: "EOR Offer Letters"
    description: "Primary key for the offer letter options"
    sql: ${TABLE}.offer_letter_option_id ;;

  }

  dimension: offer_letter_rejection_id {
    type: number
    group_label: "EOR Offer Letters"
    description: "Primary key for the offer letter rejections"
    sql: ${TABLE}.offer_letter_rejection_id ;;

  }

  dimension: benefit_broker_region {
    type: string
    group_label: "Benefit Info"
    sql:
    CASE
      -- North America
      WHEN ${employment_country_name} IN (
        'Canada', 'United States', 'Mexico', 'Costa Rica', 'Guatemala',
        'Dominican Republic', 'Honduras', 'El Salvador', 'Puerto Rico',
        'Panama', 'Nicaragua', 'Jamaica'
      )
      THEN 'North America'

      -- South America
      WHEN ${employment_country_name} IN (
      'Brazil', 'Colombia', 'Argentina', 'Chile', 'Peru', 'Ecuador', 'Uruguay',
      'Paraguay', 'Bolivia, Plurinational State of'
      )
      THEN 'South America'

      -- Europe
      WHEN ${employment_country_name} IN (
      'United Kingdom', 'Spain', 'Germany', 'Netherlands', 'France', 'Italy',
      'Portugal', 'Ireland', 'Poland', 'Switzerland', 'Sweden', 'Austria',
      'Denmark', 'Bulgaria', 'Romania', 'Greece', 'Belgium', 'Finland', 'Serbia',
      'Hungary', 'Norway', 'Croatia', 'Czechia', 'Russian Federation', 'Lithuania',
      'Turkey', 'Cyprus', 'Estonia', 'Luxembourg', 'Malta', 'Slovakia',
      'North Macedonia', 'Ukraine', 'Iceland', 'Belarus', 'Albania', 'Kosovo',
      'Bosnia and Herzegovina', 'Slovenia', 'Moldova, Republic of', 'Montenegro'
      )
      THEN 'Europe'

      -- Asia
      WHEN ${employment_country_name} IN (
      'India', 'Philippines', 'United Arab Emirates', 'China', 'Japan', 'Malaysia',
      'Viet Nam', 'Singapore', 'Taiwan, Province of China', 'Hong Kong', 'Israel',
      'South Korea', 'Indonesia', 'Thailand', 'Pakistan', 'Georgia', 'Sri Lanka',
      'Armenia', 'Kazakhstan', 'Bangladesh', 'Jordan', 'Qatar', 'Nepal',
      'Cambodia', 'Uzbekistan', 'Bahrain', 'Azerbaijan', 'Oman', 'Mongolia'
      )
      THEN 'Asia'

      -- Africa
      WHEN ${employment_country_name} IN (
      'South Africa', 'Egypt', 'Kenya', 'Morocco', 'Nigeria', 'Tunisia', 'Ghana',
      'Mauritius', 'Uganda', 'Côte d''Ivoire', 'Senegal', 'Ethiopia', 'Rwanda',
      'Cameroon', 'Zambia', 'Namibia', 'Madagascar'
      )
      THEN 'Africa'

      -- Oceania
      WHEN ${employment_country_name} IN ('Australia', 'New Zealand')
      THEN 'Oceania'

      -- Fallback for any other values
      ELSE 'Other'
      END ;;
  }

  dimension: benefit_broker_name {
    type: string
    group_label: "Benefit Info"
    sql:
    CASE
      -- Carlos
      WHEN ${benefit_broker_region} IN ('Africa','Europe')

      THEN  'Carlos'

      --Christine
      WHEN ${benefit_broker_region} IN ('South America','North America')

      THEN  'Christine'
      --Carol
       WHEN ${benefit_broker_region} IN ('Asia','Oceania')

      THEN  'Carol'

      -- Fallback for any other values
      ELSE 'Other'
      END ;;
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
