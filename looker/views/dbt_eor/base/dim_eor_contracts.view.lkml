view: dim_eor_contracts {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_eor.dim_eor_contracts
    -- if prod -- analytics.dbt_eor.dim_eor_contracts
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
    sql: ${TABLE}.eor_contract_id ;;
    description: "Primary key for eor contract"
  }

  dimension: active_eor_sow_id {
    type: number
    hidden: yes
    sql: ${TABLE}.active_eor_sow_id ;;
    description: ""
  }

  dimension: contract_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.contract_id ;;
    description: ""
  }

  dimension: contract_oid {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.contract_oid ;;
    description: ""
  }

  dimension: employee_contract_id {
    hidden: yes
    type: number
    sql: ${TABLE}.employee_contract_id ;;
    description: ""
  }

  dimension: employee_contract_oid {
    hidden: yes
    type: string
    sql: ${TABLE}.employee_contract_oid ;;
    description: ""
  }

  dimension: employee_profile_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.employee_profile_id ;;
    description: ""
  }

  dimension: eor_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.eor_id ;;
    description: ""
  }

  dimension: organization_id {
    type: number
    group_label: "Organization"
    sql: ${TABLE}.organization_id ;;
    description: ""
  }

  dimension: client_legal_entity_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.client_legal_entity_id ;;
    description: ""
  }

  dimension: country_data_version_id {
    hidden: yes
    type: number
    sql: ${TABLE}.country_data_version_id ;;
    description: ""
  }

  dimension: refund_client_method_id {
    hidden: yes
    type: number
    sql: ${TABLE}.refund_client_method_id ;;
    description: ""
  }

  dimension: employee_personal_id {
    type: string
    hidden: yes
    sql: ${TABLE}.employee_personal_id ;;
    description: ""
  }

  dimension: status {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.status ;;
    description: ""
  }

  dimension: compensation_currency {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.compensation_currency ;;
    description: ""
  }

  dimension: timezone {
    hidden: yes
    type: string
    sql: ${TABLE}.timezone ;;
    description: ""
  }

  dimension: eor_type {
    type: string
    group_label: "EOR Entity details"
    sql: ${TABLE}.eor_type ;;
    description: ""
  }

  dimension: eor_type_order {
    hidden: yes
    type: number
    sql: ${TABLE}.eor_type_order ;;
    description: ""
  }

  dimension: contract_admin_dash_link {
    type: string
    group_label: "Admin Links"
    sql: ${TABLE}.contract_admin_dash_link ;;
    description: ""
  }

  dimension: employee_contract_admin_dash_link {
    type: string
    group_label: "Admin Links"
    sql: ${TABLE}.employee_contract_admin_dash_link ;;
    description: ""
  }

  dimension: organization_name {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.organization_name ;;
    description: ""
  }

  dimension: employment_country {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.employment_country ;;
    description: ""
  }

  dimension: employment_country_name {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.employment_country_name ;;
    description: ""
  }

  dimension: deel_region {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.deel_region ;;
    description: ""
  }

  dimension: employment_state {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.employment_state ;;
    description: ""
  }

  dimension: employment_state_name {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.employment_state_name ;;
    description: ""
  }

  dimension: quote_rejection_reason {
    type: string
    group_label: "Quote Info"
    sql: ${TABLE}.quote_rejection_reason ;;
    description: ""
  }

  dimension: first_rejection_type {
    type: string
    group_label: "Quote Info"
    sql: ${TABLE}.first_rejection_type ;;
    description: ""
  }

  dimension: first_rejection_reason {
    type: string
    group_label: "Quote Info"
    sql: ${TABLE}.first_rejection_reason ;;
    description: ""
  }

  dimension: first_rejection_message {
    type: string
    group_label: "Quote Info"
    sql: ${TABLE}.first_rejection_message ;;
    description: ""
  }

  dimension: created_date_category {
    type: string
    group_label: "Contract Milestones"
    sql: ${TABLE}.created_date_category ;;
    description: ""
  }

  dimension: quote {
    hidden: yes
    type: string
    sql: ${TABLE}.quote ;;
    description: ""
  }

  dimension: ea_request_changes_reason {
    hidden: yes
    type: string
    sql: ${TABLE}.ea_request_changes_reason ;;
    description: ""
  }

  dimension: ending_type {
    hidden: yes
    type: string
    sql: ${TABLE}.ending_type ;;
    description: ""
  }

  dimension: ending_info_reason {
    hidden: yes
    type: string
    sql: ${TABLE}.ending_info_reason ;;
    description: ""
  }

  dimension: ending_approval_status {
    hidden: yes
    type: string
    sql: ${TABLE}.ending_approval_status ;;
    description: ""
  }

  dimension: cancellation_reason {
    type: string
    group_label: "Termination Info"
    sql: ${TABLE}.cancellation_reason ;;
    description: ""
  }

  dimension: cancellation_message {
    type: string
    group_label: "Termination Info"
    sql: ${TABLE}.cancellation_message ;;
    description: ""
  }

  dimension: sow_status {
    type: string
    group_label: "SOW Info"
    sql: ${TABLE}.sow_status ;;
    description: ""
  }

  dimension: scope {
    type: string
    group_label: "SOW Info"
    sql: ${TABLE}.scope ;;
    description: ""
  }

  dimension: job_title {
    type: string
    group_label: "SOW Info"
    sql: ${TABLE}.job_title ;;
    description: ""
  }

  dimension: employee_legal_name {
    type: string
    group_label: "Worker Info"
    sql:
      case
        when ${organization_id} = '3536' then sha2(${TABLE}.employee_legal_name, 224)
        else ${TABLE}.employee_legal_name
      end ;;
    description: ""
  }

  dimension: employee_email {
    type: string
    hidden: yes
    sql:
      case
         when ${organization_id} = '3536' then sha2(${TABLE}.employee_email, 224)
        else ${TABLE}.employee_email
      end
     ;;
    description: ""
  }

  dimension: employee_address {
    type: string
    hidden: yes
    sql:
      case
         when ${organization_id} = '3536' then sha2(${TABLE}.employee_address, 224)
        else ${TABLE}.employee_address
      end  ;;
    description: ""
  }

  dimension: employee_nationality {
    type: string
    group_label: "Worker Info"
    sql: ${TABLE}.employee_nationality ;;
    description: ""
  }

  dimension: employment_type {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.employment_type ;;
    description: ""
  }

  dimension: employee_qualification {
    type: string
    group_label: "Worker Info"
    sql: ${TABLE}.employee_qualification ;;
    description: ""
  }

  dimension: time_off_type {
    type: string
    group_label: "SOW Info"
    sql: ${TABLE}.time_off_type ;;
    description: ""
  }

  dimension: variable {
    hidden: yes
    type: string
    sql: ${TABLE}.variable ;;
    description: ""
  }

  dimension: organization_type {
    hidden: yes
    type: string
    sql: ${TABLE}.organization_type ;;
    description: ""
  }

  dimension: holidays_type {
    hidden: yes
    type: string
    sql: ${TABLE}.holidays_type ;;
    description: ""
  }

  dimension: holidays_per_ea {
    type: number
    group_label: "SOW Info"
    sql: ${TABLE}.holidays_per_ea ;;
    description: "Holiday days on the contract."
  }

  dimension: probation_period_type {
    type: string
    group_label: "SOW Info"
    sql: ${TABLE}.probation_period_type ;;
    description: ""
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
    sql: ${TABLE}.compensation_rate_effective_timezone ;;
    description: ""
  }

  dimension: msa_template_name {
    type: string
    group_label: "MSA Info"
    sql: ${TABLE}.msa_template_name ;;
    description: ""
  }

  dimension: step_additional_details {
    type: string
    group_label: "Onboarding Info"
    sql: ${TABLE}.step_additional_details ;;
    description: ""
  }

  dimension: step_bank_details {
    hidden: yes
    type: string
    sql: ${TABLE}.step_bank_details ;;
    description: ""
  }

  dimension: step_compliance_docs {
    type: string
    group_label: "Onboarding Info"
    sql: ${TABLE}.step_compliance_docs ;;
    description: ""
  }

  dimension: step_deposit {
    hidden: yes
    type: string
    sql: ${TABLE}.step_deposit ;;
    description: ""
  }

  dimension: step_sexual_harassment_training {
    type: string
    group_label: "Onboarding Info"
    sql: ${TABLE}.step_sexual_harassment_training ;;
    description: ""
  }

  dimension: step_sign_contract {
    hidden: yes
    type: string
    sql: ${TABLE}.step_sign_contract ;;
    description: ""
  }

  dimension: step_sign_up {
    hidden: yes
    type: string
    sql: ${TABLE}.step_sign_up ;;
    description: ""
  }

  dimension: step_signing_bonus {
    hidden: yes
    type: string
    sql: ${TABLE}.step_signing_bonus ;;
    description: ""
  }

  dimension: step_verify_your_identity {
    type: string
    group_label: "Onboarding Info"
    sql: ${TABLE}.step_verify_your_identity ;;
    description: "Identity verification step in the onboarding process"
  }

  dimension: proof_of_work_status {
    type: string
    group_label: "SOW Info"
    sql: ${TABLE}.proof_of_work_status ;;
    description: ""
  }

  dimension: severance_accrual_status {
    hidden: yes
    type: string
    sql: ${TABLE}.severance_accrual_status ;;
    description: ""
  }

  dimension: hiring_objective {
    type: string
    group_label: "SOW Info"
    sql: ${TABLE}.hiring_objective ;;
    description: "Reason for hiring the given EOR contract"
  }

  dimension: hiring_objective_details {
    hidden: yes
    type: string
    sql: ${TABLE}.hiring_objective_details ;;
    description: "Extended details on the reason for hiring the given EOR contract (nullable field)"
  }

  dimension: first_month_employer_cost {
    hidden: yes
    type: number
    sql: ${TABLE}.first_month_employer_cost ;;
    description: ""
  }

  dimension: signing_bonus {
    hidden: yes
    type: number
    sql: ${TABLE}.signing_bonus ;;
    description: ""
  }

  dimension: signing_bonus_usd {
    hidden: yes
    type: string
    sql: ${TABLE}.signing_bonus_usd ;;
    description: ""
  }

  dimension: deposit_months {
    hidden: yes
    type: number
    sql: ${TABLE}.deposit_months ;;
    description: ""
  }

  dimension: employer_cost {
    hidden: yes
    type: number
    sql: ${TABLE}.employer_cost ;;
    description: ""
  }

  dimension: annual_variable_compensation {
    type: number
    group_label: "Contract Core Info"
    sql: ${TABLE}.annual_variable_compensation ;;
    description: ""
  }

  dimension: probation_period {
    hidden: yes
    type: number
    sql: ${TABLE}.probation_period ;;
    description: ""
  }

  dimension: management_fee {
    type: number
    group_label: "Fees and Revenue"
    sql: ${TABLE}.management_fee ;;
    description: ""
  }

  dimension: management_fee_usd {
    type: string
    group_label: "Fees and Revenue"
    sql: ${TABLE}.management_fee_usd ;;
    description: ""
  }

  dimension: health_benefit {
    type: number
    group_label: "Benefit Info"
    sql: ${TABLE}.health_benefit ;;
    description: ""
  }

  dimension: count_deposits {
    hidden: yes
    type: number
    sql: ${TABLE}.count_deposits ;;
    description: ""
  }

  dimension: total_deposit_paid {
    hidden: yes
    type: number
    sql: ${TABLE}.total_deposit_paid ;;
    description: ""
  }

  dimension: total_deposit_paid_usd {
    hidden: yes
    type: number
    sql: ${TABLE}.total_deposit_paid_usd ;;
    description: ""
  }

  dimension: eor_management_commission {
    type: number
    group_label: "Fees and Revenue"
    sql: ${TABLE}.eor_management_commission ;;
    description: ""
  }

  dimension: pay_day {
    hidden: yes
    type: number
    sql: ${TABLE}.pay_day ;;
    description: ""
  }

  dimension: eor_early_invoice_currency {
    description: "Currency enabled for Early invoicing in EOR clients"
    type: string
    group_label: "Payments and Invoices"
    sql: ${TABLE}."EOR_EARLY_INVOICE_CURRENCY" ;;
  }

  dimension: severance_accrual_amount_paid {
    hidden: yes
    type: string
    sql: ${TABLE}.severance_accrual_amount_paid ;;
    description: ""
  }

  dimension: severance_accrual_total_amount {
    hidden: yes
    type: string
    sql: ${TABLE}.severance_accrual_total_amount ;;
    description: ""
  }

  dimension: severance_accrual_paid_months {
    hidden: yes
    type: number
    sql: ${TABLE}.severance_accrual_paid_months ;;
    description: ""
  }

  dimension: severance_accrual_total_months {
    hidden: yes
    type: number
    sql: ${TABLE}.severance_accrual_total_months ;;
    description: ""
  }

  dimension: total_requirements {
    hidden: yes
    type: number
    sql: ${TABLE}.total_requirements ;;
    description: ""
  }

  dimension: total_non_optional_requirements {
    hidden: yes
    type: number
    sql: ${TABLE}.total_non_optional_requirements ;;
    description: ""
  }

  dimension: total_uploaded_files {
    hidden: yes
    type: number
    sql: ${TABLE}.total_uploaded_files ;;
    description: ""
  }

  dimension: total_non_optional_uploaded_files {
    hidden: yes
    type: number
    sql: ${TABLE}.total_non_optional_uploaded_files ;;
    description: ""
  }

  dimension: total_missing_files {
    hidden: yes
    type: number
    sql: ${TABLE}.total_missing_files ;;
    description: ""
  }

  dimension: total_non_optional_missing_files {
    type: number
    group_label: "SOW Info"
    sql: ${TABLE}.total_non_optional_missing_files ;;
    description: ""
  }

  dimension: total_acrrual_deposit_paid {
    hidden: yes
    type: number
    sql: ${TABLE}.total_acrrual_deposit_paid ;;
    description: ""
  }

  dimension: total_acrrual_deposit_paid_usd {
    hidden: yes
    type: number
    sql: ${TABLE}.total_acrrual_deposit_paid_usd ;;
    description: ""
  }

  dimension: total_active_payslips {
    hidden: yes
    type: number
    sql: ${TABLE}.total_active_payslips ;;
    description: ""
  }

  dimension: total_active_payslips_pending_approval {
    hidden: yes
    type: number
    sql: ${TABLE}.total_active_payslips_pending_approval ;;
    description: ""
  }

  dimension: total_active_payslips_approved {
    hidden: yes
    type: number
    sql: ${TABLE}.total_active_payslips_approved ;;
    description: ""
  }

  dimension: redline_request_count {
    hidden: yes
    type: number
    sql: ${TABLE}.redline_request_count ;;
    description: ""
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
    sql: ${TABLE}.total_non_recurring_allowance ;;
    description: "Total non-recurring (one-off) allowance ever received in contract currency."
  }

  dimension: is_internal {
    type: yesno
    group_label: "Contract Core Info"
    sql: ${TABLE}.is_internal ;;
    description: ""
  }

  dimension: supports_automatic_quote_generation {
    type: yesno
    group_label: "Quote Info"
    sql: ${TABLE}.supports_automatic_quote_generation ;;
    description: ""
  }

  dimension: is_definite_contract {
    type: yesno
    group_label: "Contract Core Info"
    sql: ${TABLE}.is_definite_contract ;;
    description: ""
  }

  dimension: is_fully_countersigned {
    type: yesno
    group_label: "Contract Core Info"
    sql: ${TABLE}.is_fully_countersigned ;;
    description: ""
  }

  dimension: has_signing_bonus {
    type: yesno
    group_label: "Contract Addons/Features"
    sql: ${TABLE}.has_signing_bonus ;;
    description: ""
  }

  dimension: has_work_visa {
    type: yesno
    group_label: "Contract Addons/Features"
    sql: ${TABLE}.has_work_visa ;;
    description: ""
  }

  dimension: is_ea_review_enabled {
    type: yesno
    sql: ${TABLE}.is_ea_review_enabled ;;
    description: "Is employee agreement review flow enabled for this eor contract"
  }

  dimension: is_fx_contract {
    type: yesno
    group_label: "Contract Addons/Features"
    sql: ${TABLE}.is_fx_contract ;;
    description: ""
  }

  dimension: is_auto_quote_validation_passed {
    type: yesno
    group_label: "Quote Info"
    sql: ${TABLE}.is_auto_quote_validation_passed ;;
    description: ""
  }

  dimension: is_registered_by_icp {
    type: yesno
    group_label: "Contract Addons/Features"
    sql: ${TABLE}.is_registered_by_icp ;;
    description: ""
  }

  dimension: was_migrated_to_gp {
    type: yesno
    group_label: "Contract Addons/Features"
    sql: ${TABLE}.was_migrated_to_gp ;;
    description: ""
  }

  dimension: is_payroll_eligible {
    type: yesno
    group_label: "Payroll Info"
    sql: ${TABLE}.is_payroll_eligible ;;
    description: ""
  }

  dimension: is_employee_onboarding_delayed {
    hidden: yes
    type: yesno
    sql: ${TABLE}.is_employee_onboarding_delayed ;;
    description: ""
  }

  dimension: has_variable_compensation {
    type: yesno
    group_label: "Contract Core Info"
    sql: ${TABLE}.has_variable_compensation ;;
    description: ""
  }

  dimension: has_probation_period {
    hidden: yes
    type: yesno
    sql: ${TABLE}.has_probation_period ;;
    description: ""
  }

  dimension: msa_has_attachment {
    hidden: yes
    type: yesno
    sql: ${TABLE}.msa_has_attachment ;;
    description: ""
  }

  dimension: is_offboarding_fee_required {
    hidden: yes
    type: yesno
    sql: ${TABLE}.is_offboarding_fee_required ;;
    description: ""
  }

  dimension: is_fx_currency_allowed {
    type: yesno
    group_label: "Contract Addons/Features"
    sql: ${TABLE}.is_fx_currency_allowed ;;
    description: ""
  }

  dimension: is_ea_wet_ink_signature_required {
    type: yesno
    group_label: "Contract Addons/Features"
    sql: ${TABLE}.is_ea_wet_ink_signature_required ;;
    description: ""
  }

  dimension: has_adjs_to_approve {
    hidden: yes
    type: yesno
    sql: ${TABLE}.has_adjs_to_approve ;;
    description: ""
  }

  dimension: has_fixed_adjustment_from_quote_flow {
    hidden: yes
    type: yesno
    sql: ${TABLE}.has_fixed_adjustment_from_quote_flow ;;
    description: ""
  }

  dimension: is_tenure_shorter_than_6_months {
    type: yesno
    group_label: "SOW Info"
    sql: ${TABLE}.is_tenure_shorter_than_6_months ;;
    description: ""
  }

  dimension: is_final_invoice_paid {
    hidden: yes
    type: yesno
    sql: ${TABLE}.is_final_invoice_paid ;;
    description: ""
  }

  dimension: has_mobility_management_fee_subscription {
    type: yesno
    group_label: "Fees and Revenue"
    sql: ${TABLE}.has_mobility_management_fee_subscription ;;
    description: ""
  }

  dimension: is_deel_covered_country {
    type: yesno
    group_label: "EOR Entity details"
    sql: ${TABLE}.is_deel_covered_country ;;
    description: ""
  }

  dimension: is_active_payroll {
    type: yesno
    group_label: "Payroll Info"
    sql: ${TABLE}.is_active_payroll ;;
    description: ""
  }

  dimension: is_active_payslip {
    type: yesno
    group_label: "Payroll Info"
    sql: ${TABLE}.is_active_payslip ;;
    description: ""
  }

  dimension: invoice_updated_after_15th {
    hidden: yes
    type: yesno
    sql: ${TABLE}.invoice_updated_after_15th ;;
    description: ""
  }

  dimension: invoice_updated_after_25th {
    hidden: yes
    type: yesno
    sql: ${TABLE}.invoice_updated_after_25th ;;
    description: ""
  }

  dimension: is_ex_onhold {
    hidden: yes
    type: yesno
    sql: ${TABLE}.is_ex_onhold ;;
    description: ""
  }

  dimension: has_redline_request {
    type: yesno
    group_label: "Contract Addons/Features"
    sql: ${TABLE}.has_redline_request ;;
    description: ""
  }

  dimension: is_early_invoice_enabled {
    type: yesno
    group_label: "Payments and Invoices"
    sql: ${TABLE}.IS_EARLY_INVOICE_ENABLED ;;
    description: "Flag indicating if early invoicing is enabled for the EOR contract. Flag is enabled at an organization-level."
  }

  dimension: is_hourly_compensation {
    type: yesno
    group_label: "SOW Info"
    sql: ${TABLE}.is_hourly_compensation ;;
    description: ""
  }

  dimension: is_consultant_contract {
    type: yesno
    group_label: "SOW Info"
    sql: ${TABLE}.IS_CONSULTANT_CONTRACT ;;
    description: "Determines whether EOR is employed by Deel to provide consultancy services to the client."
  }

  dimension: is_insurer_full_file {
    hidden: yes
    type: yesno
    sql: ${TABLE}.is_insurer_full_file ;;
    description: ""
  }

  dimension: is_employment_country_different_from_nationality {
    type: yesno
    group_label: "Contract Core Info"
    sql: ${TABLE}.is_employment_country_different_from_nationality ;;
    description: ""
  }

  dimension: has_up_to_date_bank_info {
    hidden: yes
    type: yesno
    sql: ${TABLE}.has_up_to_date_bank_info ;;
    description: ""
  }

  dimension: has_nonoptional_missing_contract_requirements {
    hidden: yes
    type: yesno
    sql: ${TABLE}.has_nonoptional_missing_contract_requirements ;;
    description: ""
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
    sql: ${TABLE}.created_at ;;
    description: ""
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
    sql: ${TABLE}.eor_contract_updated_at ;;
    description: ""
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
    sql: ${TABLE}.quote_requested_at ;;
    description: ""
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
    description: ""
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
    description: ""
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
    sql: ${TABLE}.actual_start_date ;;
    description: ""
  }

  dimension: actual_start_date_dd_mm_yyyy {
    type: string
    group_label: "Contract Milestones"
    sql: ${TABLE}.actual_start_date_dd_mm_yyyy ;;
    description: ""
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
    sql: ${TABLE}.end_of_probation_period ;;
    description: ""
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
    sql: ${TABLE}.eor_expected_pay_date ;;
    description: ""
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
    description: ""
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
    sql: ${TABLE}.exclusivity_end ;;
    description: ""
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
    sql: ${TABLE}.ending_approved_at ;;
    description: ""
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
    sql: ${TABLE}.end_date_confirmed_at ;;
    description: ""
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
    description: ""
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
    sql: ${TABLE}.ending_documents_confirmed_at ;;
    description: ""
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
    sql: ${TABLE}.ending_final_payment_confirmed_at ;;
    description: ""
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
    description: ""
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
    description: ""
  }

  dimension_group: termination_completed_end {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Termination Timestamps"
    sql: ${TABLE}.termination_completed_end_date ;;
    description: ""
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
    description: ""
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
    sql: ${TABLE}.first_rejection_at ;;
    description: ""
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
    sql: ${TABLE}.quote_responded_at ;;
    description: ""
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
    sql: ${TABLE}.quote_sent_to_client_at ;;
    description: ""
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
    sql: ${TABLE}.deel_sign_sow_at ;;
    description: ""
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
    sql: ${TABLE}.client_sign_sow_at ;;
    description: ""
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
    sql: ${TABLE}.contract_effective_date ;;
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
    sql: ${TABLE}.employee_sign_ea_at ;;
    description: ""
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
    sql: ${TABLE}.deel_countersign_ea_at ;;
    description: ""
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
    sql: ${TABLE}.additional_information_reviewed_at ;;
    description: ""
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
    sql: ${TABLE}.ea_client_reviewed_at ;;
    description: ""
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
    sql: ${TABLE}.registered_by_icp_at ;;
    description: ""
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
    sql: ${TABLE}.sent_to_client_at ;;
    description: ""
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
    sql: ${TABLE}.sent_to_employee_at ;;
    description: ""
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
    sql: ${TABLE}.compensation_effective_date ;;
    description: ""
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
    sql: ${TABLE}.msa_deel_signed_at ;;
    description: ""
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
    sql: ${TABLE}.msa_client_signed_at ;;
    description: ""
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
    sql: ${TABLE}.step_signup_at ;;
    description: ""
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
    sql: ${TABLE}.first_deposit_created_at ;;
    description: ""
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
    sql: ${TABLE}.first_deposit_due_at ;;
    description: ""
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
    sql: ${TABLE}.first_deposit_paid_at ;;
    description: ""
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
    sql: ${TABLE}.bank_info_updated_at ;;
    description: ""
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
    sql: ${TABLE}.last_onhold_note_created_at ;;
    description: ""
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
    sql: ${TABLE}.last_profile_note_created_at ;;
    description: ""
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
    sql: ${TABLE}.first_redline_requested_at ;;
    description: ""
  }

  dimension: ending_additional_info {
    hidden: yes
    type: string
    sql: ${TABLE}.ending_additional_info ;;
    description: ""
  }

  dimension: bank_info_payload {
    type: string
    group_label: "Payments and Invoices"
    sql: ${TABLE}.bank_info_payload ;;
    description: ""
  }

  dimension: ammendments_count {
    type: number
    group_label: "I9 dimensions - US only"
    sql: ${TABLE}.ammendments_count ;;
    description: ""
  }

  dimension: is_active_now {
    type: yesno
    group_label: "Contract Core Info"
    sql: ${TABLE}.is_active_now ;;
    description: ""
  }

  dimension: current_tags {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.current_tags ;;
    description: ""
  }

  dimension: has_mobility_revenue {
    type: yesno
    group_label: "Contract Addons/Features"
    sql: ${TABLE}.has_mobility_revenue ;;
    description: ""
  }

  dimension: has_mobility_management_fee_revenue {
    type: yesno
    group_label: "Contract Addons/Features"
    sql: ${TABLE}.has_mobility_management_fee_revenue ;;
    description: ""
  }

  dimension: sow_eor_sow_id {
    hidden: yes
    type: number
    sql: ${TABLE}.sow_eor_sow_id ;;
    description: ""
  }

  dimension: sow_eor_contract_id {
    hidden: yes
    type: number
    sql: ${TABLE}.sow_eor_contract_id ;;
    description: ""
  }

  dimension: sow_employee_template_id {
    hidden: yes
    type: number
    sql: ${TABLE}.sow_employee_template_id ;;
    description: ""
  }

  dimension: sow_client_template_id {
    hidden: yes
    type: number
    sql: ${TABLE}.sow_client_template_id ;;
    description: ""
  }

  dimension: sow_seniority_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.sow_seniority_id ;;
    description: ""
  }

  dimension: sow_actioned_by {
    hidden: yes
    type: number
    sql: ${TABLE}.sow_actioned_by ;;
    description: ""
  }

  dimension: sow_requested_by {
    hidden: yes
    type: number
    sql: ${TABLE}.sow_requested_by ;;
    description: ""
  }

  dimension: sow_previous_active_eorsow_id {
    hidden: yes
    type: number
    sql: ${TABLE}.sow_previous_active_eorsow_id ;;
    description: ""
  }

  dimension: sow_eor_client_signature {
    type: string
    hidden: yes
    sql: ${TABLE}.sow_eor_client_signature ;;
    description: ""
  }

  dimension: sow_eor_employee_signature {
    type: string
    hidden: yes
    sql:
      case
        when ${organization_id} = '3536' then sha2(${TABLE}.sow_eor_employee_signature, 224)
        else ${TABLE}.sow_eor_employee_signature
      end ;;
    description: ""
  }

  dimension: sow_employee_signature {
    hidden: yes
    type: string
    sql:
      case
        when ${organization_id} = '3536' then sha2(${TABLE}.sow_employee_signature, 224)
        else ${TABLE}.sow_employee_signature
      end ;;
    description: ""
  }

  dimension: sow_client_signature {
    type: string
    hidden: yes
    sql: ${TABLE}.sow_client_signature ;;
    description: ""
  }

  dimension: sow_notice_period_type {
    hidden: yes
    type: string
    sql: ${TABLE}.sow_notice_period_type ;;
    description: ""
  }

  dimension: sow_document_type {
    hidden: yes
    type: string
    sql: ${TABLE}.sow_document_type ;;
    description: ""
  }

  dimension: sow_actioner_email {
    type: string
    hidden: yes
    sql: ${TABLE}.sow_actioner_email ;;
    description: ""
  }

  dimension: sow_requester_name {
    type: string
    hidden: yes
    sql: ${TABLE}.sow_requester_name ;;
    description: ""
  }

  dimension: sow_requester_email {
    type: string
    hidden: yes
    sql: ${TABLE}.sow_requester_email ;;
    description: ""
  }

  dimension: sow_holidays {
    type: number
    group_label: "SOW Info"
    sql: ${TABLE}.sow_holidays ;;
    description: ""
  }

  dimension: sow_sick_leave_days {
    hidden: yes
    type: number
    sql: ${TABLE}.sow_sick_leave_days ;;
    description: ""
  }

  dimension: sow_eor_management_fee {
    hidden: yes
    type: number
    sql: ${TABLE}.sow_eor_management_fee ;;
    description: ""
  }

  dimension: sow_eor_management_fee_usd {
    hidden: yes
    type: number
    sql: ${TABLE}.sow_eor_management_fee_usd ;;
    description: ""
  }

  dimension: sow_notice_period_after_probation {
    hidden: yes
    type: number
    sql: ${TABLE}.sow_notice_period_after_probation ;;
    description: ""
  }

  dimension: sow_work_hours_per_week {
    type: number
    group_label: "SOW Info"
    sql: ${TABLE}."SOW_WORK_HOURS_PER_WEEK" ;;
  }

  dimension: sow_notice_period_during_probation {
    hidden: yes
    type: number
    sql: ${TABLE}.sow_notice_period_during_probation ;;
    description: ""
  }

  dimension: sow_is_created_by_admin {
    hidden: yes
    type: yesno
    sql: ${TABLE}.sow_is_created_by_admin ;;
    description: ""
  }

  dimension: sow_is_legal_amendment {
    hidden: yes
    type: yesno
    sql: ${TABLE}.sow_is_legal_amendment ;;
    description: ""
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
    sql: ${TABLE}.sow_created_at ;;
    description: ""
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
    sql: ${TABLE}.sow_updated_at ;;
    description: ""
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
    sql: ${TABLE}.sow_eor_client_signed_at ;;
    description: ""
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
    sql: ${TABLE}.sow_eor_employee_signed_at ;;
    description: ""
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
    sql: ${TABLE}.sow_client_signed_at ;;
    description: ""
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
    sql: ${TABLE}.sow_employee_signed_at ;;
    description: ""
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
    sql: ${TABLE}.sow_deel_countersign_ea_at ;;
    description: ""
  }

  dimension: sow_amended_items {
    hidden: yes
    type: string
    sql: ${TABLE}.sow_amended_items ;;
    description: ""
  }

  dimension: sow_work_schedule {
    hidden: yes
    type: string
    sql: ${TABLE}.sow_work_schedule ;;
    description: ""
  }

  dimension: sow_amended_items_for_legal_review {
    hidden: yes
    type: string
    sql: ${TABLE}.sow_amended_items_for_legal_review ;;
    description: ""
  }

  dimension: sow_amendments_order {
    hidden: yes
    type: number
    sql: ${TABLE}.sow_amendments_order ;;
    description: ""
  }

  dimension: sow_is_last_amendment {
    hidden: yes
    type: yesno
    sql: ${TABLE}.sow_is_last_amendment ;;
    description: ""
  }

  dimension: sow_created_date_category {
    hidden: yes
    type: string
    sql: ${TABLE}.sow_created_date_category ;;
    description: ""
  }

  dimension: sow_amendment_admin_link {
    hidden: yes
    type: string
    sql: ${TABLE}.sow_amendment_admin_link ;;
    description: ""
  }

  dimension: sow_hours_since_last_sow_update {
    hidden: yes
    type: number
    sql: ${TABLE}.sow_hours_since_last_sow_update ;;
    description: ""
  }

  dimension: sow_days_since_last_sow_update {
    hidden: yes
    type: number
    sql: ${TABLE}.sow_days_since_last_sow_update ;;
    description: ""
  }

  dimension: sow_business_hours_since_last_sow_update {
    hidden: yes
    type: number
    sql: ${TABLE}.sow_business_hours_since_last_sow_update ;;
    description: ""
  }

  dimension: sow_business_days_since_last_sow_update {
    hidden: yes
    type: number
    sql: ${TABLE}.sow_business_days_since_last_sow_update ;;
    description: ""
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
    sql: ${TABLE}.sow_countersinged_at_or_now ;;
    description: ""
  }

  dimension: sow_is_ea_countersigned {
    hidden: yes
    type: yesno
    sql: ${TABLE}.sow_is_ea_countersigned ;;
    description: ""
  }

  dimension: sow_is_amendment_pre_ea_countersignature {
    hidden: yes
    type: yesno
    sql: ${TABLE}.sow_is_amendment_pre_ea_countersignature ;;
    description: ""
  }

  dimension: sow_time_amendment_sent_to_client_to_signed_by_client_hours {
    hidden: yes
    type: number
    sql: ${TABLE}.sow_time_amendment_sent_to_client_to_signed_by_client_hours ;;
    description: ""
  }

  dimension: sow_time_amendment_sent_to_employee_to_signed_by_employee_hours {
    hidden: yes
    type: number
    sql: ${TABLE}.sow_time_amendment_sent_to_employee_to_signed_by_employee_hours ;;
    description: ""
  }

  dimension: sow_total_processing_time_hours {
    hidden: yes
    type: number
    sql: ${TABLE}.sow_total_processing_time_hours ;;
    description: ""
  }

  dimension: sow_deel_processing_time_hours {
    hidden: yes
    type: number
    sql: ${TABLE}.sow_deel_processing_time_hours ;;
    description: ""
  }

  dimension: sow_time_amendment_sent_to_client_to_signed_by_client_business_hours {
    hidden: yes
    type: number
    sql: ${TABLE}.sow_time_amendment_sent_to_client_to_signed_by_client_business_hours ;;
    description: ""
  }

  dimension: sow_time_amendment_sent_to_employee_to_signed_by_employee_business_hours {
    hidden: yes
    type: number
    sql: ${TABLE}.sow_time_amendment_sent_to_employee_to_signed_by_employee_business_hours ;;
    description: ""
  }

  dimension: sow_total_processing_time_business_hours {
    hidden: yes
    type: number
    sql: ${TABLE}.sow_total_processing_time_business_hours ;;
    description: ""
  }

  dimension: sow_deel_processing_time_business_hours {
    hidden: yes
    type: number
    sql: ${TABLE}.sow_deel_processing_time_business_hours ;;
    description: ""
  }

  dimension: has_onboarding_details {
    hidden: yes
    type: yesno
    sql: ${TABLE}.has_onboarding_details ;;
    description: ""
  }

  dimension: onboarding_is_cancelled {
    type: yesno
    group_label: "Onboarding flags"
    sql: ${TABLE}.onboarding_is_cancelled ;;
    description: ""
  }

  dimension: onboarding_onboarding_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.onboarding_onboarding_id ;;
    description: ""
  }

  dimension: onboarding_current_step {
    type: string
    group_label: "Onboarding Info"
    sql: ${TABLE}.onboarding_current_step ;;
    description: ""
  }

  dimension: onboarding_employee_manager_link {
    type: string
    group_label: "Admin Links"
    sql: ${TABLE}.onboarding_employee_manager_link ;;
    description: ""
  }

  dimension: onboarding_is_completed {
    type: yesno
    group_label: "Onboarding flags"
    sql: ${TABLE}.onboarding_is_completed ;;
    description: ""
  }

  dimension: onboarding_onboarding_compliance_docs_status {
    type: string
    group_label: "Onboarding Info"
    sql: ${TABLE}.onboarding_onboarding_compliance_docs_status ;;
    description: ""
  }

  dimension: onboarding_onboarding_payroll_and_compliance_details_status {
    type: string
    group_label: "Onboarding Info"
    sql: ${TABLE}.onboarding_onboarding_payroll_and_compliance_details_status ;;
    description: ""
  }

  dimension: onboarding_onboarding_work_eligibility_status {
    type: string
    group_label: "Onboarding Info"
    sql: ${TABLE}.onboarding_onboarding_work_eligibility_status ;;
    description: ""
  }

  dimension: onboarding_onboarding_ea_general_status {
    type: string
    group_label: "Onboarding Info"
    sql: ${TABLE}.onboarding_onboarding_ea_general_status ;;
    description: ""
  }

  dimension: onboarding_onboarding_ea_additional_details_status {
    type: string
    group_label: "Onboarding Info"
    sql: ${TABLE}.onboarding_onboarding_ea_additional_details_status ;;
    description: ""
  }

  dimension: onboarding_onboarding_ea_signing_status {
    type: string
    group_label: "Onboarding Info"
    sql: ${TABLE}.onboarding_onboarding_ea_signing_status ;;
    description: ""
  }

  dimension: onboarding_awaiting_countersign_affiliate_status {
    type: string
    group_label: "Onboarding Info"
    sql: ${TABLE}.onboarding_awaiting_countersign_affiliate_status ;;
    description: ""
  }

  dimension: onboarding_awaiting_countersign_bank_details_status {
    type: string
    group_label: "Onboarding Info"
    sql: ${TABLE}.onboarding_awaiting_countersign_bank_details_status ;;
    description: ""
  }

  dimension: onboarding_awaiting_countersign_deposit_status {
    type: string
    group_label: "Onboarding Info"
    sql: ${TABLE}.onboarding_awaiting_countersign_deposit_status ;;
    description: ""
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
    sql: ${TABLE}.onboarding_created_at ;;
    description: ""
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
    sql: ${TABLE}.onboarding_updated_at ;;
    description: ""
  }

  dimension: onboarding_work_eligibility_data_issue_url {
    hidden: yes
    type: string
    sql: ${TABLE}.onboarding_work_eligibility_data_issue_url ;;
    description: ""
  }

  dimension: onboarding_work_eligibility_data_issue_key {
    hidden: yes
    type: string
    sql: ${TABLE}.onboarding_work_eligibility_data_issue_key ;;
    description: ""
  }

  dimension: onboarding_work_eligibility_data_onhold_description {
    hidden: yes
    type: string
    sql: ${TABLE}.onboarding_work_eligibility_data_onhold_description ;;
    description: ""
  }

  dimension: onboarding_work_eligibility_data_onhold_eta_resume_date {
    type: string
    group_label: "Onboarding Timestamps"
    sql: ${TABLE}.onboarding_work_eligibility_data_onhold_eta_resume_date ;;
    description: ""
    label: "Work Eligibility On-hold ETA Resume At"
  }

  dimension: onboarding_work_eligibility_data_onhold_reason {
    type: string
    group_label: "Onboarding Info"
    sql: ${TABLE}.onboarding_work_eligibility_data_onhold_reason ;;
    description: ""
    label: "Work Eligibility On-hold ETA Resume At"
  }

  dimension: onboarding_ea_signing_paused_reason {
    type: string
    group_label: "Onboarding Info"
    sql: ${TABLE}.onboarding_ea_signing_paused_reason ;;
    description: ""
    label: "EA Signing Paused Reason"
  }

  dimension: onboarding_ea_signing_paused_estimated_resume_date {
    type: date
    group_label: "Onboarding Timestamps"
    sql: ${TABLE}.onboarding_ea_signing_paused_estimated_resume_date ;;
    description: ""
    label: "EA Signing Paused ETA Resume At"
  }

  dimension: onboarding_active_compliance_docs_status {
    type: string
    group_label: "Onboarding Info"
    sql: ${TABLE}.onboarding_active_compliance_docs_status ;;
    description: ""
    label: "Compliance Docs Status"
  }

  dimension: onboarding_active_employment_info_update_status {
    type: string
    group_label: "Onboarding Info"
    sql: ${TABLE}.onboarding_active_employment_info_update_status ;;
    description: ""
    label: "Employment Info Update Status"
  }

  dimension: onboarding_active_payroll_info_update_status {
    type: string
    group_label: "Onboarding Info"
    sql: ${TABLE}.onboarding_active_payroll_info_update_status ;;
    description: ""
    label: "Payroll Info Update Status"
  }

  dimension: onboarding_active_missing_onboarding_data_status {
    type: string
    group_label: "Onboarding Info"
    sql: ${TABLE}.onboarding_active_missing_onboarding_data_status ;;
    description: ""
    label: "Missing Data Status"
  }

  dimension: onboarding_post_active_tasks {
    hidden: yes
    type: string
    sql: ${TABLE}.onboarding_post_active_tasks ;;
    description: ""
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
    sql: ${TABLE}.onboarding_employee_clicked_activation_link_timestamp ;;
    description: ""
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
    sql: ${TABLE}.onboarding_employee_provided_additional_info_timestamp_first_attempt ;;
    description: ""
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
    sql: ${TABLE}.onboarding_employee_provided_additional_info_timestamp_last_attempt ;;
    description: ""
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
    sql: ${TABLE}.onboarding_employee_provided_payroll_compliance_details_timestamp_first_attempt ;;
    description: ""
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
    sql: ${TABLE}.onboarding_employee_provided_payroll_compliance_details_timestamp_last_attempt ;;
    description: ""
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
    sql: ${TABLE}.onboarding_employee_provided_work_eligibility_details_timestamp_first_attempt ;;
    description: ""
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
    sql: ${TABLE}.onboarding_employee_provided_work_eligibility_details_timestamp_last_attempt ;;
    description: ""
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
    sql: ${TABLE}.onboarding_employee_provided_compliance_docs_timestamp_first_attempt ;;
    description: ""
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
    sql: ${TABLE}.onboarding_employee_provided_compliance_docs_timestamp_last_attempt ;;
    description: ""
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
    sql: ${TABLE}.onboarding_employee_provided_bank_details_timestamp_first_attempt ;;
    description: ""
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
    sql: ${TABLE}.onboarding_employee_provided_bank_details_timestamp_last_attempt ;;
    description: ""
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
    sql: ${TABLE}.onboarding_ex_approved_additonal_info_timestamp ;;
    description: ""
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
    sql: ${TABLE}.onboarding_ex_approved_payroll_compliance_details_timestamp ;;
    description: ""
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
    sql: ${TABLE}.onboarding_ex_approved_compliance_docs_timestamp ;;
    description: ""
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
    sql: ${TABLE}.onboarding_ex_approved_work_eligibility_details_timestamp ;;
    description: ""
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
    sql: ${TABLE}.onboarding_ex_sent_ea_timestamp_first_attempt ;;
    description: ""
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
    sql: ${TABLE}.onboarding_ex_sent_ea_timestamp_last_attempt ;;
    description: ""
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
    sql: ${TABLE}.onboarding_employee_signed_ea_timestamp ;;
    description: ""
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
    sql: ${TABLE}.onboarding_deposit_marked_as_paid_timestamp ;;
    description: ""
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
    sql: ${TABLE}.onboarding_all_docs_approved_waiting_for_ea_countersign_timestamp ;;
    description: ""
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
    sql: ${TABLE}.onboarding_employee_onboarded_timestamp ;;
    description: ""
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
    sql: ${TABLE}.onboarding_deel_countersigned_ea_timestamp ;;
    description: ""
  }

  dimension: onboarding_number_of_employee_agreements_sent {
    hidden: yes
    type: number
    sql: ${TABLE}.onboarding_number_of_employee_agreements_sent ;;
    description: ""
  }

  dimension: onboarding_number_of_total_rejections {
    hidden: yes
    type: number
    sql: ${TABLE}.onboarding_number_of_total_rejections ;;
    description: ""
  }

  dimension: onboarding_number_of_additional_details_rejections {
    type: number
    group_label: "Onboarding Info"
    sql: ${TABLE}.onboarding_number_of_additional_details_rejections ;;
    description: ""
  }

  dimension: onboarding_number_of_compliance_docs_rejections {
    type: number
    group_label: "Onboarding Info"
    sql: ${TABLE}.onboarding_number_of_compliance_docs_rejections ;;
    description: ""
  }

  dimension: onboarding_number_of_work_eligibility_rejections {
    hidden: yes
    type: number
    sql: ${TABLE}.onboarding_number_of_work_eligibility_rejections ;;
    description: ""
  }

  dimension: onboarding_number_of_payroll_details_rejections {
    hidden: yes
    type: number
    sql: ${TABLE}.onboarding_number_of_payroll_details_rejections ;;
    description: ""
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
    sql: ${TABLE}.onboarding_work_eligibility_put_onhold_timestamp ;;
    description: ""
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
    sql: ${TABLE}.onboarding_ea_signing_paused_timestamp ;;
    description: ""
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
    sql: ${TABLE}.onboarding_cancelled_timestamp ;;
    description: ""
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
    sql: ${TABLE}.onboarding_ex_rejected_additonal_info_timestamp ;;
    description: ""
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
    sql: ${TABLE}.onboarding_ex_rejected_payroll_compliance_details_timestamp ;;
    description: ""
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
    sql: ${TABLE}.onboarding_ex_rejected_compliance_docs_timestamp ;;
    description: ""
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
    sql: ${TABLE}.onboarding_ex_rejected_work_eligibility_details_timestamp ;;
    description: ""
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
    sql: ${TABLE}.onboarding_active_employee_provided_compliance_docs_timestamp_last_attempt ;;
    description: ""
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
    sql: ${TABLE}.onboarding_active_employee_updated_employment_info_timestamp_last_attempt ;;
    description: ""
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
    sql: ${TABLE}.onboarding_active_employee_updated_payroll_info_timestamp_last_attempt ;;
    label: "Employee Updates Payroll Info At"
    description: ""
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
    sql: ${TABLE}.onboarding_active_employee_provided_mising_data_timestamp_last_attempt ;;
    description: ""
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
    sql: ${TABLE}.onboarding_active_ex_approved_compliance_docs_timestamp_last_attempt ;;
    description: ""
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
    sql: ${TABLE}.onboarding_active_ex_approved_employment_info_timestamp_last_attempt ;;
    description: ""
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
    sql: ${TABLE}.onboarding_active_ex_approved_payroll_info_timestamp_last_attempt ;;
    description: ""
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
    sql: ${TABLE}.onboarding_active_ex_approved_mising_data_timestamp_last_attempt ;;
    description: ""
  }

  dimension: onboarding_cancellation_actioner_email {
    type: string
    hidden: yes
    sql: ${TABLE}.onboarding_cancellation_actioner_email ;;
    description: ""
  }

  dimension: onboarding_cancellation_actioner_type {
    type: string
    group_label: "Onboarding Info"
    sql: ${TABLE}.onboarding_cancellation_actioner_type ;;
    description: ""
  }

  dimension: onboarding_has_more_than_one_employee_agreement_sent {
    type: yesno
    group_label: "Onboarding flags"
    sql: ${TABLE}.onboarding_has_more_than_one_employee_agreement_sent ;;
    description: ""
  }

  dimension: onboarding_onboarding_checklist_items_done {
    type: string
    group_label: "Onboarding Info"
    sql: ${TABLE}.onboarding_onboarding_checklist_items_done ;;
    description: ""
  }

  dimension: onboarding_invited_employee_email {
    type: string
    hidden: yes
    sql: ${TABLE}.onboarding_invited_employee_email ;;
    description: ""
  }

  dimension: onboarding_is_ea_signed_by_employee {
    type: yesno
    group_label: "Onboarding flags"
    sql: ${TABLE}.onboarding_is_ea_signed_by_employee ;;
    description: ""
  }

  dimension: onboarding_last_actioner_email {
    hidden: yes
    type: string
    sql: ${TABLE}.onboarding_last_actioner_email ;;
    description: ""
  }

  dimension: onboarding_has_additional_info_provided {
    type: yesno
    group_label: "Onboarding flags"
    sql: ${TABLE}.onboarding_has_additional_info_provided ;;
    description: ""
  }

  dimension: onboarding_has_compliance_docs_provided {
    type: yesno
    group_label: "Onboarding flags"
    sql: ${TABLE}.onboarding_has_compliance_docs_provided ;;
    description: ""
  }

  dimension: onboarding_has_payroll_and_compliance_details_provided {
    type: yesno
    group_label: "Onboarding flags"
    sql: ${TABLE}.onboarding_has_payroll_and_compliance_details_provided ;;
    description: ""
  }

  dimension: onboarding_has_work_eligibility_provided {
    type: yesno
    group_label: "Onboarding flags"
    sql: ${TABLE}.onboarding_has_work_eligibility_provided ;;
    description: ""
  }

  dimension: onboarding_onboarding_duration_days {
    type: number
    group_label: "Onboarding Durations"
    sql: ${TABLE}.onboarding_onboarding_duration_days ;;
    description: ""
    label: "Created to Countersigned Days"
  }

  dimension: onboarding_onboarding_duration_business_days {
    hidden: yes
    type: number
    sql: ${TABLE}.onboarding_onboarding_duration_business_days ;;
    description: ""
  }

  dimension: onboarding_is_ea_countersigned {
    type: yesno
    group_label: "Onboarding flags"
    sql: ${TABLE}.onboarding_is_ea_countersigned ;;
    description: ""
  }

  dimension: onboarding_duration_hours_since_employee_provided_additional_info_last_attempt {
    type: number
    group_label: "Onboarding Durations"
    sql: ${TABLE}.onboarding_duration_hours_since_employee_provided_additional_info_last_attempt ;;
    description: ""
    label: "Hours Since Employee Provided Additional Info"
  }

  dimension: onboarding_duration_business_hours_since_employee_provided_additional_info_last_attempt {
    type: number
    group_label: "Onboarding Durations"
    sql: ${TABLE}.onboarding_duration_business_hours_since_employee_provided_additional_info_last_attempt ;;
    description: ""
    label: "Business Hours Since Employee Provided Additional Info"
  }

  dimension: onboarding_duration_hours_since_employee_provided_compliance_docs_last_attempt {
    type: number
    group_label: "Onboarding Durations"
    sql: ${TABLE}.onboarding_duration_hours_since_employee_provided_compliance_docs_last_attempt ;;
    description: ""
    label: "Hours Since Employee Provided Compliance Docs"
  }

  dimension: onboarding_duration_business_hours_since_employee_provided_compliance_docs_last_attempt {
    type: number
    group_label: "Onboarding Durations"
    sql: ${TABLE}.onboarding_duration_business_hours_since_employee_provided_compliance_docs_last_attempt ;;
    description: ""
    label: "Business Hours Since Employee Provided Compliance Docs"
  }

  dimension: onboarding_duration_hours_since_employee_provided_payroll_compliance_details_last_attempt {
    type: number
    group_label: "Onboarding Durations"
    sql: ${TABLE}.onboarding_duration_hours_since_employee_provided_payroll_compliance_details_last_attempt ;;
    description: ""
    label: "Hours Since Employee Provided Payroll Compliance Details"
  }

  dimension: onboarding_duration_business_hours_since_employee_provided_payroll_compliance_details_last_attempt {
    type: number
    group_label: "Onboarding Durations"
    sql: ${TABLE}.onboarding_duration_business_hours_since_employee_provided_payroll_compliance_details_last_attempt ;;
    description: ""
    label: "Business Hours Since Employee Provided Payroll Compliance Details"
  }

  dimension: onboarding_duration_hours_since_employee_provided_work_eligibility_details_last_attempt {
    type: number
    group_label: "Onboarding Durations"
    sql: ${TABLE}.onboarding_duration_hours_since_employee_provided_work_eligibility_details_last_attempt ;;
    description: ""
    label: "Hours Since Employee Provided Work Eligibility Details"
  }

  dimension: onboarding_duration_business_hours_since_employee_provided_work_eligibility_details_last_attempt {
    type: number
    group_label: "Onboarding Durations"
    sql: ${TABLE}.onboarding_duration_business_hours_since_employee_provided_work_eligibility_details_last_attempt ;;
    description: ""
    label: "Business Hours Since Employee Provided Work Eligibility Details"
  }

  dimension: onboarding_duration_hours_since_awaiting_to_send_employee_agreement_last_attempt {
    type: number
    group_label: "Onboarding Durations"
    sql: ${TABLE}.onboarding_duration_hours_since_awaiting_to_send_employee_agreement_last_attempt ;;
    description: ""
    label: "Hours Since Waiting to Send EA"
  }

  dimension: onboarding_duration_business_hours_since_awaiting_to_send_employee_agreement_last_attempt {
    type: number
    group_label: "Onboarding Durations"
    sql: ${TABLE}.onboarding_duration_business_hours_since_awaiting_to_send_employee_agreement_last_attempt ;;
    description: ""
    label: "Business Hours Since Waiting to Send EA"
  }

  dimension: onboarding_duration_business_hours_since_oldest_event_actionable_by_deel {
    type: number
    group_label: "Onboarding Durations"
    sql: ${TABLE}.onboarding_duration_business_hours_since_oldest_event_actionable_by_deel ;;
    description: ""
    label: "Business Hours Since Oldest Actionable Event by Deel"
  }

  dimension: onboarding_active_duration_hours_since_employee_provided_compliance_docs_last_attempt {
    hidden: yes
    type: number
    sql: ${TABLE}.onboarding_active_duration_hours_since_employee_provided_compliance_docs_last_attempt ;;
    description: ""
  }

  dimension: onboarding_active_duration_business_hours_since_employee_provided_compliance_docs_last_attempt {
    hidden: yes
    type: number
    sql: ${TABLE}.onboarding_active_duration_business_hours_since_employee_provided_compliance_docs_last_attempt ;;
    description: ""
  }

  dimension: onboarding_active_duration_hours_since_employee_updated_employment_info_last_attempt {
    hidden: yes
    type: number
    sql: ${TABLE}.onboarding_active_duration_hours_since_employee_updated_employment_info_last_attempt ;;
    description: ""
  }

  dimension: onboarding_active_duration_business_hours_since_employee_updated_employment_info_last_attempt {
    hidden: yes
    type: number
    sql: ${TABLE}.onboarding_active_duration_business_hours_since_employee_updated_employment_info_last_attempt ;;
    description: ""
  }

  dimension: onboarding_active_duration_hours_since_employee_updated_payroll_info_last_attempt {
    hidden: yes
    type: number
    sql: ${TABLE}.onboarding_active_duration_hours_since_employee_updated_payroll_info_last_attempt ;;
    description: ""
  }

  dimension: onboarding_active_duration_business_hours_since_employee_updated_payroll_info_last_attempt {
    hidden: yes
    type: number
    sql: ${TABLE}.onboarding_active_duration_business_hours_since_employee_updated_payroll_info_last_attempt ;;
    description: ""
  }

  dimension: onboarding_active_duration_hours_since_employee_provided_mising_data_last_attempt {
    hidden: yes
    type: number
    sql: ${TABLE}.onboarding_active_duration_hours_since_employee_provided_mising_data_last_attempt ;;
    description: ""
  }

  dimension: onboarding_active_duration_business_hours_since_employee_provided_mising_data_last_attempt {
    hidden: yes
    type: number
    sql: ${TABLE}.onboarding_active_duration_business_hours_since_employee_provided_mising_data_last_attempt ;;
    description: ""
  }

  dimension: onboarding_active_duration_hours_since_oldest_event_actionable_by_deel {
    type: number
    group_label: "Onboarding Durations"
    sql: ${TABLE}.onboarding_active_duration_hours_since_oldest_event_actionable_by_deel ;;
    description: ""
    label: "Hours Since Oldest Active Actionable Event by Deel"
  }

  dimension: onboarding_active_duration_business_hours_since_oldest_event_actionable_by_deel {
    type: number
    group_label: "Onboarding Durations"
    sql: ${TABLE}.onboarding_active_duration_business_hours_since_oldest_event_actionable_by_deel ;;
    description: ""
    label: "Business Hours Since Oldest Active Actionable Event by Deel"
  }

  dimension: onboarding_duration_hours_since_welcome_email_sent {
    type: number
    group_label: "Onboarding Durations"
    sql: ${TABLE}.onboarding_duration_hours_since_welcome_email_sent ;;
    description: ""
    label: "Hours Since Welcome Email"
  }

  dimension: onboarding_duration_hours_since_ex_sent_ea_last_attempt {
    type: number
    group_label: "Onboarding Durations"
    sql: ${TABLE}.onboarding_duration_hours_since_ex_sent_ea_last_attempt ;;
    description: ""
    label: "Business Hours Since Welcome Email"
  }

  dimension: onboarding_duration_hours_since_awaiting_additional_info_submit {
    type: number
    group_label: "Onboarding Durations"
    sql: ${TABLE}.onboarding_duration_hours_since_awaiting_additional_info_submit ;;
    description: ""
    label: "Hours Since Awaiting Additional Info"
  }

  dimension: onboarding_duration_hours_since_awaiting_compliance_docs_submit {
    type: number
    group_label: "Onboarding Durations"
    sql: ${TABLE}.onboarding_duration_hours_since_awaiting_compliance_docs_submit ;;
    description: ""
    label: "Business Hours Since Awaiting Additional Info"
  }

  dimension: onboarding_duration_hours_since_awaiting_payroll_and_compliance_details_submit {
    type: number
    group_label: "Onboarding Durations"
    sql: ${TABLE}.onboarding_duration_hours_since_awaiting_payroll_and_compliance_details_submit ;;
    description: ""
    label: "Hours Since Awaiting Payroll and Compliance Details"
  }

  dimension: onboarding_duration_hours_since_awaiting_work_eligibility_submit {
    type: number
    group_label: "Onboarding Durations"
    sql: ${TABLE}.onboarding_duration_hours_since_awaiting_work_eligibility_submit ;;
    description: ""
    label: "Hours Since Awaiting Work Eligibility"
  }

  dimension: onboarding_duration_hours_since_additional_info_rejected {
    type: number
    group_label: "Onboarding Durations"
    sql: ${TABLE}.onboarding_duration_hours_since_additional_info_rejected ;;
    description: ""
    label: "Hours Since Additional Info Rejected"
  }

  dimension: onboarding_duration_hours_since_compliance_docs_rejected {
    type: number
    group_label: "Onboarding Durations"
    sql: ${TABLE}.onboarding_duration_hours_since_compliance_docs_rejected ;;
    description: ""
    label: "Hours Since Compliance Docs Rejected"
  }

  dimension: onboarding_duration_hours_since_payroll_and_compliance_details_rejected {
    type: number
    group_label: "Onboarding Durations"
    sql: ${TABLE}.onboarding_duration_hours_since_payroll_and_compliance_details_rejected ;;
    description: ""
    label: "Hours Since Payroll and Compliance Details Rejected"
  }

  dimension: onboarding_duration_hours_since_work_eligibility_rejected {
    type: number
    group_label: "Onboarding Durations"
    sql: ${TABLE}.onboarding_duration_hours_since_work_eligibility_rejected ;;
    description: ""
    label: "Hours Since Work Eligibility Rejected"
  }

  dimension: onboarding_duration_hours_since_work_eligibility_put_onhold {
    hidden: yes
    type: number
    sql: ${TABLE}.onboarding_duration_hours_since_work_eligibility_put_onhold ;;
    description: ""
  }

  dimension: onboarding_duration_hours_since_ea_signing_paused {
    type: number
    group_label: "Onboarding Durations"
    sql: ${TABLE}.onboarding_duration_hours_since_ea_signing_paused ;;
    description: ""
    label: "Hours Since EA Signing Paused"
  }

  dimension: onboarding_duration_hours_since_last_onboarding_update {
    hidden: yes
    type: number
    sql: ${TABLE}.onboarding_duration_hours_since_last_onboarding_update ;;
    description: ""
  }

  dimension: onboarding_duration_business_hours_since_last_onboarding_update {
    hidden: yes
    type: number
    sql: ${TABLE}.onboarding_duration_business_hours_since_last_onboarding_update ;;
    description: ""
  }

  dimension: onboarding_is_aged_or_expired {
    type: yesno
    group_label: "Onboarding flags"
    sql: ${TABLE}.onboarding_is_aged_or_expired ;;
    description: ""
  }

  dimension: onboarding_aged_or_expired_category {
    hidden: yes
    type: string
    sql: ${TABLE}.onboarding_aged_or_expired_category ;;
    description: ""
  }

  dimension: onboarding_is_actionable_by_deel {
    type: yesno
    group_label: "Onboarding flags"
    sql: ${TABLE}.onboarding_is_actionable_by_deel ;;
    description: ""
  }

  dimension: onboarding_is_active_actionable_by_deel {
    type: yesno
    group_label: "Onboarding flags"
    sql: ${TABLE}.onboarding_is_active_actionable_by_deel ;;
    description: ""
  }

  dimension: has_termination_details {
    group_label: "Termination Flags"
    type: yesno
    sql: ${TABLE}.has_termination_details ;;
    description: ""
  }

  dimension: is_termination_in_progress {
    group_label: "Termination Flags"
    type: number
    sql: ${TABLE}.is_termination_in_progress ;;
    description: ""
  }

  dimension: is_termination_completed {
    group_label: "Termination Flags"
    type: number
    sql: ${TABLE}.is_termination_completed ;;
    description: ""
  }

  dimension: has_termination_requested_during_probation_period {
    group_label: "Termination Flags"
    type: yesno
    sql: ${TABLE}.has_termination_requested_during_probation_period ;;
    description: "Flag indicating whether termination was requested during the probation period."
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
    sql: ${TABLE}.requested_termination_timezone ;;
    description: ""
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
    sql: ${TABLE}.amended_start_timezone ;;
    description: ""
  }

  dimension: termination_termination_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.termination_termination_id ;;
    description: ""
  }

  dimension: termination_requester_id {
    group_label: "Termination details"
    hidden: yes
    type: number
    sql: ${TABLE}.termination_requester_id ;;
    description: ""
  }

  dimension: termination_ex_assignee_id {
    group_label: "Termination details"
    hidden: yes
    type: number
    sql: ${TABLE}.termination_ex_assignee_id ;;
    description: ""
  }

  dimension: termination_old_termination_id {
    group_label: "Termination details"
    hidden: yes
    type: number
    sql: ${TABLE}.termination_old_termination_id ;;
    description: ""
  }

  dimension: termination_xstate_template_id {
    group_label: "Termination details"
    hidden: yes
    type: string
    sql: ${TABLE}.termination_xstate_template_id ;;
    description: ""
  }

  dimension: termination_resignation_template_id {
    group_label: "Termination details"
    hidden: yes
    type: number
    sql: ${TABLE}.termination_resignation_template_id ;;
    description: ""
  }

  dimension: termination_prm_status {
    group_label: "Termination details"
    hidden: yes
    type: string
    sql: ${TABLE}.termination_prm_status ;;
    description: ""
  }

  dimension: termination_severance_state {
    group_label: "Termination details"
    hidden: yes
    type: string
    sql: ${TABLE}.termination_severance_state ;;
    description: ""
  }

  dimension: termination_final_invoice_type {
    group_label: "Termination Info"
    type: string
    sql: ${TABLE}.termination_final_invoice_type ;;
    description: ""
  }

  dimension: termination_pto_state {
    group_label: "Termination details"
    hidden: yes
    type: string
    sql: ${TABLE}.termination_pto_state ;;
    description: ""
  }

  dimension: termination_legal_fee_state {
    group_label: "Termination Info"
    type: string
    sql: ${TABLE}.termination_legal_fee_state ;;
    description: ""
  }

  dimension: termination_triggered_by {
    hidden: yes
    group_label: "Termination details"
    type: string
    sql: ${TABLE}.termination_triggered_by ;;
    description: ""
  }

  dimension: termination_cancelled_by {
    hidden: yes
    group_label: "Termination details"
    type: number
    sql: ${TABLE}.termination_cancelled_by ;;
    description: ""
  }

  dimension: termination_type {
    group_label: "Termination Info"
    type: string
    sql: ${TABLE}.termination_type ;;
    description: ""
  }

  dimension: termination_status {
    group_label: "Termination Info"
    type: string
    sql: ${TABLE}.termination_status ;;
    description: ""
  }

  dimension: termination_csm_review_step__status {
    group_label: "Termination Info"
    type: string
    sql: ${TABLE}.termination_csm_review_step__status ;;
    description: ""
  }

  dimension: termination_legal_review_step__status {
    group_label: "Termination Info"
    type: string
    sql: ${TABLE}.termination_legal_review_step__status ;;
    description: ""
  }

  dimension: termination_deposit_refund_step__status {
    hidden: yes
    group_label: "Termination details"
    type: string
    sql: ${TABLE}.termination_deposit_refund_step__status ;;
    description: ""
  }

  dimension: termination_end_details_step__status {
    group_label: "Termination Info"
    type: string
    sql: ${TABLE}.termination_end_details_step__status ;;
    description: ""
  }

  dimension: termination_documents_step__status {
    group_label: "Termination Info"
    type: string
    sql: ${TABLE}.termination_documents_step__status ;;
    description: ""
  }

  dimension: termination_legal_review_step__severance_type {
    hidden: yes
    group_label: "Termination details"
    type: string
    sql: ${TABLE}.termination_legal_review_step__severance_type ;;
    description: ""
  }

  dimension: termination_request_step__reason {
    group_label: "Termination Info"
    type: string
    sql: ${TABLE}.termination_request_step__reason ;;
    description: ""
  }

  dimension: termination_request_step__additional_reason {
    group_label: "Termination Info"
    type: string
    sql: ${TABLE}.termination_request_step__additional_reason ;;
    description: ""
  }

  dimension: termination_request_step__reason_detail {
    group_label: "Termination Info"
    type: string
    sql: ${TABLE}.termination_request_step__reason_detail ;;
    description: ""
  }

  dimension: termination_request_step__severance_type {
    hidden: yes
    group_label: "Termination details"
    type: string
    sql: ${TABLE}.termination_request_step__severance_type ;;
    description: ""
  }

  dimension: termination_ex_assignee_email {
    group_label: "Termination Info"
    type: string
    sql: ${TABLE}.termination_ex_assignee_email ;;
    description: ""
  }

  dimension: termination_active_termination_step {
    group_label: "Termination Info"
    type: string
    sql: ${TABLE}.termination_active_termination_step ;;
    description: ""
  }

  dimension: termination_hrx_actionable_step {
    group_label: "Termination Info"
    type: string
    sql: ${TABLE}.termination_hrx_actionable_step ;;
    description: ""
  }

  dimension: termination_last_confirmed_step {
    group_label: "Termination Info"
    type: string
    sql: ${TABLE}.termination_last_confirmed_step ;;
    description: ""
  }

  dimension: termination_unenrollment_status {
    group_label: "Termination Info"
    type: string
    sql: ${TABLE}.termination_unenrollment_status ;;
    description: ""
  }

  dimension: termination_deposit_refund_status {
    group_label: "Termination Info"
    type: string
    sql: ${TABLE}.termination_deposit_refund_status ;;
    description: ""
  }

  dimension: termination_aged_or_expired_category {
    hidden: yes
    group_label: "Termination details"
    type: string
    sql: ${TABLE}.termination_aged_or_expired_category ;;
    description: ""
  }

  dimension: termination_fees_and_adjustments_status {
    hidden: yes
    group_label: "Termination details"
    type: string
    sql: ${TABLE}.termination_fees_and_adjustments_status ;;
    description: ""
  }

  dimension: termination_off_cycle_status {
    hidden: yes
    group_label: "Termination details"
    type: string
    sql: ${TABLE}.termination_off_cycle_status ;;
    description: ""
  }

  dimension: termination_severance_amount {
    group_label: "Termination details"
    hidden: yes
    type: number
    sql: ${TABLE}.termination_severance_amount ;;
    description: ""
  }

  dimension: termination_pto_amount {
    group_label: "Termination details"
    hidden: yes
    type: number
    sql: ${TABLE}.termination_pto_amount ;;
    description: ""
  }

  dimension: termination_legal_fee_amount {
    group_label: "Termination Info"
    type: number
    sql: ${TABLE}.termination_legal_fee_amount ;;
    description: ""
  }

  dimension: termination_time_off_used_in_days {
    group_label: "Termination details"
    hidden: yes
    type: string
    sql: ${TABLE}.termination_time_off_used_in_days ;;
    description: ""
  }

  dimension: termination_request_step__severance_amount {
    hidden: yes
    group_label: "Termination details"
    type: number
    sql: ${TABLE}.termination_request_step__severance_amount ;;
    description: ""
  }

  dimension: termination_days_since_end_date {
    group_label: "Termination Durations"
    type: number
    sql: ${TABLE}.termination_days_since_end_date ;;
    description: ""
  }

  dimension_group: termination_time_from_created_to_documents_confirmed {
    group_label: "Termination Timestamps"
    type: duration
    intervals: [hour, day]
    sql_start: ${termination_created_at_time} ;;
    sql_end: ${termination_documents_step__confirmed_at_time} ;;
    description: "Time between request created and documents confirmed"
  }

  dimension: termination_confirmed_severance_amount {
    group_label: "Termination Info"
    type: string
    sql: ${TABLE}.termination_confirmed_severance_amount ;;
    description: ""
  }

  dimension: termination_days_since_created {
    hidden: yes
    group_label: "Termination details"
    type: number
    sql: ${TABLE}.termination_days_since_created ;;
    description: ""
  }

  dimension: termination_request_hours_to_confirmed {
    hidden: yes
    group_label: "Termination details"
    type: number
    sql: ${TABLE}.termination_request_hours_to_confirmed ;;
    description: ""
  }

  dimension: termination_ex_review_hours_to_confirmed {
    hidden: yes
    group_label: "Termination details"
    type: number
    sql: ${TABLE}.termination_ex_review_hours_to_confirmed ;;
    description: ""
  }

  dimension: termination_csm_review_hours_to_confirmed {
    hidden: yes
    group_label: "Termination details"
    type: number
    sql: ${TABLE}.termination_csm_review_hours_to_confirmed ;;
    description: ""
  }

  dimension: termination_legal_review_hours_to_confirmed {
    hidden: yes
    group_label: "Termination details"
    type: number
    sql: ${TABLE}.termination_legal_review_hours_to_confirmed ;;
    description: ""
  }

  dimension: termination_resignation_hours_to_confirmed {
    hidden: yes
    group_label: "Termination details"
    type: number
    sql: ${TABLE}.termination_resignation_hours_to_confirmed ;;
    description: ""
  }

  dimension: termination_end_details_hours_to_confirmed {
    hidden: yes
    group_label: "Termination details"
    type: number
    sql: ${TABLE}.termination_end_details_hours_to_confirmed ;;
    description: ""
  }

  dimension: termination_offboarding_payments_hours_to_confirmed {
    hidden: yes
    group_label: "Termination details"
    type: number
    sql: ${TABLE}.termination_offboarding_payments_hours_to_confirmed ;;
    description: ""
  }

  dimension: termination_documents_hours_to_confirmed {
    hidden: yes
    group_label: "Termination details"
    type: number
    sql: ${TABLE}.termination_documents_hours_to_confirmed ;;
    description: ""
  }

  dimension: termination_unenrollment_hours_to_confirmed {
    hidden: yes
    group_label: "Termination details"
    type: number
    sql: ${TABLE}.termination_unenrollment_hours_to_confirmed ;;
    description: ""
  }

  dimension: termination_offcycle_invoice_hours_to_confirmed {
    hidden: yes
    group_label: "Termination details"
    type: number
    sql: ${TABLE}.termination_offcycle_invoice_hours_to_confirmed ;;
    description: ""
  }

  dimension: termination_fee_and_adjustments_hours_to_confirmed {
    hidden: yes
    group_label: "Termination details"
    type: number
    sql: ${TABLE}.termination_fee_and_adjustments_hours_to_confirmed ;;
    description: ""
  }

  dimension: termination_deposit_hours_to_confirmed {
    hidden: yes
    group_label: "Termination details"
    type: number
    sql: ${TABLE}.termination_deposit_hours_to_confirmed ;;
    description: ""
  }

  dimension: termination_hours_from_request_to_unenrollment_confirmed {
    group_label: "Termination Durations"
    type: number
    sql: ${TABLE}.termination_hours_from_request_to_unenrollment_confirmed ;;
    description: ""
  }

  dimension: termination_employee_experience_processing_time_hours {
    hidden: yes
    group_label: "Termination details"
    type: number
    sql: ${TABLE}.termination_employee_experience_processing_time_hours ;;
    description: ""
  }

  dimension: termination_employee_experience_processing_time_business_hours {
    group_label: "Termination Durations"
    type: number
    sql: ${TABLE}.termination_employee_experience_processing_time_business_hours ;;
    description: ""
  }

  dimension: termination_active_step_documents_duration_business_days {
    hidden: yes
    group_label: "Termination details"
    type: number
    sql: ${TABLE}.termination_active_step_documents_duration_business_days ;;
    description: ""
  }

  dimension: termination_is_sensitive {
    group_label: "Termination details"
    hidden: yes
    type: yesno
    sql: ${TABLE}.termination_is_sensitive ;;
    description: ""
  }

  dimension: termination_is_addressable {
    group_label: "Termination Flags"
    type: yesno
    sql: ${TABLE}.termination_is_addressable ;;
    description: ""
  }

  dimension: termination_ex_review_step__is_csm_input_required {
    group_label: "Termination details"
    hidden: yes
    type: yesno
    sql: ${TABLE}.termination_ex_review_step__is_csm_input_required ;;
    description: ""
  }

  dimension: termination_ex_review_step__is_legal_input_required {
    group_label: "Termination details"
    hidden: yes
    type: yesno
    sql: ${TABLE}.termination_ex_review_step__is_legal_input_required ;;
    description: ""
  }

  dimension: termination_documents_step__is_employee_informed {
    hidden: yes
    group_label: "Termination details"
    type: yesno
    sql: ${TABLE}.termination_documents_step__is_employee_informed ;;
    description: ""
  }

  dimension: termination_is_migrated {
    group_label: "Termination details"
    hidden: yes
    type: yesno
    sql: ${TABLE}.termination_is_migrated ;;
    description: ""
  }

  dimension: termination_offboarding_payments_step__is_severance_confirmed {
    hidden: yes
    group_label: "Termination details"
    type: yesno
    sql: ${TABLE}.termination_offboarding_payments_step__is_severance_confirmed ;;
    description: ""
  }

  dimension: termination_has_client_provided_consent_to_get_hired {
    group_label: "Termination details"
    hidden: yes
    type: yesno
    sql: ${TABLE}.termination_has_client_provided_consent_to_get_hired ;;
    description: ""
  }

  dimension: termination_is_employee_staying_with_deel {
    group_label: "Termination Flags"
    type: yesno
    sql: ${TABLE}.termination_is_employee_staying_with_deel ;;
    description: ""
  }

  dimension: termination_is_employee_notified_by_client {
    group_label: "Termination Flags"
    type: yesno
    sql: ${TABLE}.termination_is_employee_notified_by_client ;;
    description: ""
  }

  dimension: termination_is_final_invoice_confirmed {
    group_label: "Termination Flags"
    type: yesno
    sql: ${TABLE}.termination_is_final_invoice_confirmed ;;
    description: ""
  }

  dimension: termination_is_aged_or_expired {
    group_label: "Termination Flags"
    type: yesno
    sql: ${TABLE}.termination_is_aged_or_expired ;;
    description: ""
  }

  dimension: termination_is_termination_general_duration_sla_breached {
    hidden: yes
    group_label: "Termination details"
    type: yesno
    sql: ${TABLE}.termination_is_termination_general_duration_sla_breached ;;
    description: ""
  }

  dimension: termination_is_termination_ex_duration_sla_breached {
    hidden: yes
    group_label: "Termination details"
    type: yesno
    sql: ${TABLE}.termination_is_termination_ex_duration_sla_breached ;;
    description: ""
  }

  dimension: termination_is_resignation_general_duration_sla_breached {
    hidden: yes
    group_label: "Termination details"
    type: yesno
    sql: ${TABLE}.termination_is_resignation_general_duration_sla_breached ;;
    description: ""
  }

  dimension: termination_is_resignation_ex_duration_sla_breached {
    group_label: "Termination Flags"
    type: yesno
    sql: ${TABLE}.termination_is_resignation_ex_duration_sla_breached ;;
    description: ""
  }

  dimension: termination_is_termination_ex_duration_excluding_weekends_sla_breached {
    group_label: "Termination Flags"
    type: yesno
    sql: ${TABLE}.termination_is_termination_ex_duration_excluding_weekends_sla_breached ;;
    description: ""
  }

  dimension: termination_is_resignation_ex_duration_excluding_weekends_sla_breached {
    group_label: "Termination Flags"
    type: yesno
    sql: ${TABLE}.termination_is_resignation_ex_duration_excluding_weekends_sla_breached ;;
    description: ""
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
    description: ""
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
    description: ""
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
    sql: ${TABLE}.termination_cancelled_at ;;
    description: ""
  }

  dimension_group: termination_created_at {
    group_label: "Termination Timestamps"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.termination_requested_at ;;
    description: ""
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
    sql: ${TABLE}.termination_updated_at ;;
    description: ""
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
    sql: ${TABLE}.termination_request_step__confirmed_at ;;
    description: ""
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
    sql: ${TABLE}.termination_ex_review_step__confirmed_at ;;
    description: ""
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
    sql: ${TABLE}.termination_csm_review_step__confirmed_at ;;
    description: ""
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
    sql: ${TABLE}.termination_legal_review_step__confirmed_at ;;
    description: ""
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
    sql: ${TABLE}.termination_resignation_step__confirmed_at ;;
    description: ""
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
    sql: ${TABLE}.termination_end_details_step__confirmed_at ;;
    description: ""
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
    sql: ${TABLE}.termination_offboarding_payments_step__confirmed_at ;;
    description: ""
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
    sql: ${TABLE}.termination_documents_step__confirmed_at ;;
    description: ""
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
    sql: ${TABLE}.termination_unenrollment_step__confirmed_at ;;
    description: ""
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
    sql: ${TABLE}.termination_off_cycle_step__confirmed_at ;;
    description: ""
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
    sql: ${TABLE}.termination_fee_and_adjustments_step__confirmed_at ;;
    description: ""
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
    sql: ${TABLE}.termination_deposit_refund_step__confirmed_at ;;
    description: ""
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
    sql: ${TABLE}.termination_deposit_refund_step__sent_at ;;
    description: ""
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
    sql: ${TABLE}.termination_last_step_confirmed_at ;;
    description: ""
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
    sql: ${TABLE}.termination_off_cycle_or_fee_and_adjustments_step__confirmed ;;
    description: ""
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
    sql: ${TABLE}.termination_notice_end ;;
    description: ""
  }

  dimension: termination_confirmed_severance_time {
    group_label: "Termination Info"
    type: string
    sql: ${TABLE}.termination_confirmed_severance_time ;;
    description: ""
  }

  dimension: termination_request_step__time_off_used_in_days_by_year {
    group_label: "Termination Info"
    type: string
    sql: ${TABLE}.termination_request_step__time_off_used_in_days_by_year ;;
    description: ""
  }

  dimension: termination_current_statuses_array {
    group_label: "Termination Info"
    type: string
    sql: ${TABLE}.termination_current_statuses_array::text ;;
    description: ""
  }

  dimension: termination_client_documents_sent_offline {
    group_label: "Termination Flags"
    type: yesno
    sql: ${TABLE}.termination_client_documents_sent_offline ;;
    description: "Boolean field to determine if client signed off termination documents offline"
  }

  dimension: termination_employee_documents_sent_offline {
    hidden: yes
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
    sql: ${TABLE}.updated_at ;;
    description: ""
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
    sql: ${TABLE}.start_end_date_updated_at ;;
    description: ""
  }

  dimension: i9_deadline {
    type: date
    group_label: "I9 dimensions - US only"
    sql: ${TABLE}.i9_deadline ;;
    description: ""
  }

  dimension: i9_days_left_before_deadline {
    type: number
    group_label: "I9 dimensions - US only"
    sql: ${TABLE}.i9_days_left_before_deadline ;;
    description: ""
  }

  dimension_group: contract_anticipated_or_realized_end_date {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    group_label: "Contract Milestones"
    sql: ${TABLE}.end_date ;;
    description: ""
  }

  dimension: benefit_effective_date {
    hidden: yes
    type: date
    sql: ${TABLE}.benefit_effective_date ;;
    description: ""
  }

  dimension: salary_end_date {
    type: date
    group_label: "SOW Info"
    sql: ${TABLE}.actual_end_date ;;
    description: ""
  }

  dimension: compensation_rate_number_2dp {
    type: string
    group_label: "SOW Info"
    sql: ${TABLE}.compensation_rate_number_2dp ;;
    description: ""
  }

  dimension: health_allowance {
    type: string
    group_label: "Benefit Info"
    sql: ${TABLE}.health_allowance ;;
    description: ""
  }

  dimension: health_insurance_plan_status {
    hidden: yes
    type: string
    sql: ${TABLE}.health_insurance_plan_status ;;
    description: ""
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
    description: ""
  }

  dimension: is_healthcare_benefit_offered {
    type: yesno
    group_label: "Benefit Info"
    sql: ${TABLE}.is_healthcare_benefit_offered ;;
    description: "Flag (T/F) indicating if healthcare benefit was ever offered to an employee"
  }

  dimension: is_life_benefit_offered {
    type: yesno
    group_label: "Benefit Info"
    sql: ${TABLE}.is_life_benefit_offered ;;
    description: "Flag (T/F) indicating if life insurance benefit was ever offered to an employee"
  }

  dimension: is_pension_benefit_offered {
    type: yesno
    group_label: "Benefit Info"
    sql: ${TABLE}.is_pension_benefit_offered ;;
    description: "Flag (T/F) indicating if pension benefit was ever offered to an employee"
  }

  dimension: is_meal_voucher_benefit_offered {
    type: yesno
    group_label: "Benefit Info"
    sql: ${TABLE}.is_meal_voucher_offered ;;
    description: "Flag (T/F) indicating if meal voucher benefit was ever offered to an employee"
  }

  dimension: is_enrolled_to_healthcare_benefit {
    type: yesno
    group_label: "Benefit Info"
    sql: ${TABLE}.is_enrolled_to_healthcare_benefit ;;
    description: "Flag (T/F) indicating if employee is currently enrolled to a healthcare benefit"
  }

  dimension: is_enrolled_to_life_benefit {
    type: yesno
    group_label: "Benefit Info"
    sql: ${TABLE}.is_enrolled_to_life_benefit ;;
    description: "Flag (T/F) indicating if employee is currently enrolled to a life insurance benefit"
  }

  dimension: is_enrolled_to_pension_benefit {
    type: yesno
    group_label: "Benefit Info"
    sql: ${TABLE}.is_enrolled_to_pension_benefit ;;
    description: "Flag (T/F) indicating if employee is currently enrolled to a pension benefit"
  }

  dimension: is_enrolled_to_meal_voucher_benefit {
    type: yesno
    group_label: "Benefit Info"
    sql: ${TABLE}.is_enrolled_to_meal_voucher_benefit ;;
    description: "Flag (T/F) indicating if employee is currently enrolled to a meal voucher benefit"
  }

  dimension: eor_internal_name {
    type: string
    group_label: "EOR Entity details"
    sql: ${TABLE}.eor_internal_name ;;
    description: "Internal name of the EOR"
  }

  dimension: eor_name {
    type: string
    group_label: "EOR Entity details"
    sql: ${TABLE}.eor_name ;;
    description: "Name of the EOR"
  }

  dimension: eor_email {
    type: string
    group_label: "EOR Entity details"
    sql: ${TABLE}.eor_email ;;
    description: "Email of the EOR"
  }

  dimension: eor_legal_name {
    type: string
    group_label: "EOR Entity details"
    sql: ${TABLE}.eor_legal_name ;;
    description: "Legal name of the EOR"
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
    sql: ${TABLE}.eor_state ;;
    description: "State of the EOR"
  }

  dimension: eor_city {
    type: string
    group_label: "EOR Entity details"
    sql: ${TABLE}.eor_city ;;
    description: "City name of the EOR"
  }

  dimension: eor_address {
    type: string
    group_label: "EOR Entity details"
    sql: ${TABLE}.eor_address ;;
    description: "Address of the EOR"
  }

  dimension: eor_zip {
    type: number
    group_label: "EOR Entity details"
    sql: ${TABLE}.eor_zip ;;
    description: "ZIP of the EOR"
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
    sql: ${TABLE}."NUMBER_OF_DEPENDENTS_ON_PLAN" ;;
    group_label: "Healthcare - enrollment details"
  }

  dimension: eor_health_insurance_status {
    type: string
    group_label: "Benefit Info"
    sql: ${TABLE}."EOR_HEALTH_INSURANCE_STATUS" ;;
  }

  dimension: eor_country_insurance_fee {
    hidden: yes
    type: number
    sql: ${TABLE}."EOR_COUNTRY_INSURANCE_FEE" ;;
  }

  dimension: eor_payroll_cycle_type {
    type: number
    group_label: "Payroll Info"
    sql: ${TABLE}."EOR_PAYROLL_CYCLE_TYPE" ;;
  }
  dimension: eor_legal_entity_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}."EOR_LEGAL_ENTITY_ID" ;;
  }
  dimension: eor_icp_id {
    hidden: yes
    type: number
    group_label: "EOR"
    sql: ${TABLE}."EOR_ICP_ID" ;;
  }
  dimension: eor_icp_name {
    type: string
    group_label: "EOR Entity details"
    sql: ${TABLE}."EOR_ICP_NAME" ;;
  }
  dimension: eor_country_code {
    type: number
    group_label: "EOR Entity details"
    sql: ${TABLE}."EOR_COUNTRY_CODE" ;;
  }
  dimension: eor_is_countersign_enabled {
    type: yesno
    group_label: "EOR Entity details"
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
    sql: ${TABLE}."EOR_AUTO_QUOTE_VALIDATION_ENABLED_AT" ;;
    group_label: "EOR Entity details"
  }
  dimension: eor_billing_legal_entity_id {
    hidden: yes
    type: number
    group_label: "EOR Entity details"
    sql: ${TABLE}."EOR_BILLING_LEGAL_ENTITY_ID" ;;
  }
  dimension: eor_billing_legal_entity_name {
    type: string
    group_label: "EOR Entity details"
    sql: ${TABLE}."EOR_BILLING_LEGAL_ENTITY_NAME" ;;
  }
  dimension: eor_profile_id {
    hidden: yes
    type: string
    group_label: "EOR"
    sql: ${TABLE}."EOR_PROFILE_ID" ;;
  }
  dimension: eor_has_health_insurance {
    type: yesno
    group_label: "EOR Entity details"
    sql: ${TABLE}."EOR_HAS_HEALTH_INSURANCE" ;;
  }
  dimension: eor_is_affiliate {
    type: yesno
    group_label: "EOR Entity details"
    sql: ${TABLE}."EOR_IS_AFFILIATE" ;;
  }
  dimension: eor_is_auto_quote_validation_enabled {
    type: yesno
    group_label: "EOR Entity details"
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
    sql: ${TABLE}."EOR_IS_DEEL" ;;
  }
  dimension: eor_is_enabled {
    type: yesno
    group_label: "EOR Entity details"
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
    sql: ${TABLE}."EOR_LAST_HEALTH_PROVIDER_ID" ;;
  }
  dimension: eor_legal_entity_phone_number {
    type: number
    group_label: "EOR Entity details"
    sql: ${TABLE}."EOR_LEGAL_ENTITY_PHONE_NUMBER" ;;
  }
  dimension: eor_legal_entity_registration_number {
    type: number
    group_label: "EOR Entity details"
    sql: ${TABLE}."EOR_LEGAL_ENTITY_REGISTRATION_NUMBER" ;;
  }
  dimension: eor_legal_entity_vat_id {
    type: number
    group_label: "EOR Entity details"
    sql: ${TABLE}."EOR_LEGAL_ENTITY_VAT_ID" ;;
  }
  dimension: eor_quote_currency {
    type: string
    group_label: "Quote Info"
    sql: ${TABLE}."EOR_QUOTE_CURRENCY" ;;
  }
  dimension: eor_sample_ea_file_name {
    type: string
    group_label: "EOR Entity details"
    sql: ${TABLE}."EOR_SAMPLE_EA_FILE_NAME" ;;
  }
  dimension: eor_signatory_position {
    type: string
    group_label: "EOR Entity details"
    sql: ${TABLE}."EOR_SIGNATORY_POSITION" ;;
  }
  dimension: eor_signer_name_on_sow_and_ea {
    type: string
    group_label: "EOR Entity details"
    sql: ${TABLE}."EOR_SIGNER_NAME_ON_SOW_AND_EA" ;;
  }
  dimension: eor_country_start_date_buffer {
    hidden: yes
    type: number
    group_label: "EOR"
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
    sql: ${TABLE}."onboarding_has_qes" ;;
  }
  dimension: onboarding_has_mobility_visa {
    type: yesno
    group_label: "Onboarding flags"
    sql: ${TABLE}."onboarding_has_mobility_visa" ;;
  }
  dimension: onboarding_has_ea_client_review {
    hidden: yes
    type: yesno
    group_label: "EOR"
    sql: ${TABLE}."onboarding_has_ea_client_review" ;;
  }
  dimension: onboarding_has_amendment_pre_ea {
    hidden: yes
    type: yesno
    group_label: "EOR"
    sql: ${TABLE}."onboarding_has_amendment_pre_ea" ;;
  }
  dimension: onboarding_has_no_obstacles {
    hidden: yes
    type: yesno
    group_label: "EOR"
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
    description: "Boolean field to flag is the job scope or title was edited by the BOP team."
    sql: ${TABLE}."WAS_JOB_TITLE_OR_SCOPE_EDITED_BY_DEEL_EMPLOYEE" ;;
  }
  dimension: tax_reduction_application_status {
    type: string
    group_label: "Payments and Invoices"
    description: "Status of the client for the tax reduction."
    sql: ${TABLE}."TAX_REDUCTION_APPLICATION_STATUS" ;;
  }
  dimension: tax_reduction_client_status {
    type: string
    group_label: "Payments and Invoices"
    description: "Status of the application for the tax reduction."
    sql: ${TABLE}."TAX_REDUCTION_CLIENT_STATUS" ;;
  }
  dimension: tax_reduction_employee_status {
    type: string
    group_label: "Payments and Invoices"
    description: "Status of the employee for the tax reductionm."
    sql: ${TABLE}."TAX_REDUCTION_EMPLOYEE_STATUS" ;;
  }
  dimension: tax_reduction_id {
    hidden: yes
    type: string
    group_label: "Tax reduction"
    description: "Id of the tax reduction."
    sql: ${TABLE}."TAX_REDUCTION_ID" ;;
  }
  dimension: is_ai_validation_task_1_passed {
    type: yesno
    group_label: "Quote Info"
    description: "Boolean field to determine if the quote passed AI Task 1."
    sql: ${TABLE}."IS_AI_VALIDATION_TASK_1_PASSED" ;;
  }
  dimension: is_ai_validation_task_2_passed {
    type: yesno
    group_label: "Quote Info"
    description: "Boolean field to determine if the quote passed AI Task 2."
    sql: ${TABLE}."IS_AI_VALIDATION_TASK_2_PASSED" ;;
  }
  dimension: is_ai_validation_task_3_passed {
    type: yesno
    group_label: "Quote Info"
    description: "Boolean field to determine if the quote passed AI Task 3."
    sql: ${TABLE}."IS_AI_VALIDATION_TASK_3_PASSED" ;;
  }
  dimension: is_ai_validation_task_4_passed {
    type: yesno
    group_label: "Quote Info"
    description: "Boolean field to determine if the quote passed AI Task 4."
    sql: ${TABLE}."IS_AI_VALIDATION_TASK_4_PASSED" ;;
  }
  dimension: is_ai_validation_task_5_passed {
    type: yesno
    group_label: "Quote Info"
    description: "Boolean field to determine if the quote passed AI Task 5."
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
    description: "Timestamp that is filled when the quote is resubmitted."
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
    description: "Boolean field to determine if contract currency for early invoice is activated."
    group_label: "Payments and Invoices"
    sql: ${TABLE}."IS_EARLY_INVOICE_IN_CONTRACT_CURRENCY" ;;
  }
  dimension_group: org_first_eor_contract_onboarded_at {
    type: time
    description: "Timestamp when the contract's organization had its first EOR contract onboarding completed."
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
    description: "Flag indicating if the contract is its organization's first EOR contract that completed onboarding."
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
    description: "Flag indicating if the contract was created after any other contract was onboarded for the same client."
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
    description: "True if the contract is associated with a background check."
    group_label: "Contract Addons/Features"
    sql: ${TABLE}."HAS_BACKGROUND_CHECK" ;;
  }
  dimension: is_job_scope_and_title_from_template {
    hidden: yes
    type: yesno
    description: "Flag indicating if job scope was filled via a pre-existing template."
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
    description: "Timestamp when the invitation email is sent to the EOR worker."
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}."INVITATION_SENT_AT" ;;
    group_label: "Contract Milestones"
  }
  dimension: was_in_mass_upload {
    type: yesno
    description: "True if the contract was created using the mass upload tool from the add people page."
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
    sql: ${TABLE}."STEP_ADDITIONAL_DETAILS_COMPLETED_AT" ;;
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
    sql: ${TABLE}."STEP_BANK_DETAILS_COMPLETED_AT" ;;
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
    sql: ${TABLE}."STEP_COMPLIANCE_DOCS_COMPLETED_AT" ;;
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
    sql: ${TABLE}."STEP_SIGN_UP_COMPLETED_AT" ;;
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
    description: "Boolean field to mark whether the client validated the PTO amount during the termination process."
    group_label: "Termination Flags"
    sql: ${TABLE}."TERMINATION_IS_DEEL_PTO_CONFIRMED" ;;
  }

  dimension: is_quote_from_draft {
    type: yesno
    description: "Boolean field to mark whether the client created the quote from draft mode."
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
