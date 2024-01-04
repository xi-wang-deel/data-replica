view: fact_eor_contracts_base {
  sql_table_name: "DBT_EOR"."FACT_EOR_CONTRACTS"
    ;;

  dimension: active_eor_sow_id {
    type: number
    sql: ${TABLE}."ACTIVE_EOR_SOW_ID" ;;
    group_label: "Foreign keys"
  }

  dimension_group: actual_start {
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
    sql: CAST(${TABLE}."ACTUAL_START_DATE" AS TIMESTAMP_NTZ);;
  }

  dimension: ammendments_count {
    type: number
    sql: ${TABLE}."AMMENDMENTS_COUNT" ;;
  }

  dimension: bank_info_payload {
    type: string
    sql: ${TABLE}."BANK_INFO_PAYLOAD" ;;
  }

  dimension_group: bank_info_updated {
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
    sql: ${TABLE}."BANK_INFO_UPDATED_AT" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
    group_label: "Foreign keys"
  }

  dimension: count_deposits {
    type: number
    sql: ${TABLE}."COUNT_DEPOSITS" ;;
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

  dimension: created_date_category {
    type: string
    sql: ${TABLE}."CREATED_DATE_CATEGORY" ;;
  }

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
    group_label: "Contract details"
  }

  dimension: deposit_months {
    type: number
    sql: ${TABLE}."DEPOSIT_MONTHS" ;;
    group_label: "Deposit details"
  }

  dimension: employee_address {
    type: string
    sql: ${TABLE}."EMPLOYEE_ADDRESS" ;;
    group_label: "Employee details"
  }

  dimension: employee_contract_id {
    type: number
    sql: ${TABLE}."EMPLOYEE_CONTRACT_ID" ;;
    group_label: "Foreign keys"
  }

  dimension: employee_email {
    type: string
    sql: ${TABLE}."EMPLOYEE_EMAIL" ;;
    group_label: "Employee details"
  }

  dimension: employee_legal_name {
    type: string
    sql: ${TABLE}."EMPLOYEE_LEGAL_NAME" ;;
    group_label: "Employee details"
  }

  dimension: employee_nationality {
    type: string
    sql: ${TABLE}."EMPLOYEE_NATIONALITY" ;;
    group_label: "Employee details"
  }

  dimension: employee_personal_id {
    type: string
    sql: ${TABLE}."EMPLOYEE_PERSONAL_ID" ;;
    group_label: "Employee details"
  }

  dimension: employee_profile_id {
    type: number
    sql: ${TABLE}."EMPLOYEE_PROFILE_ID" ;;
    group_label: "Foreign keys"
  }

  dimension: employee_qualification {
    type: string
    sql: ${TABLE}."EMPLOYEE_QUALIFICATION" ;;
    group_label: "Employee details"
  }

  dimension_group: employee_selected_health_plan_enrolled {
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
    sql: ${TABLE}."EMPLOYEE_SELECTED_HEALTH_PLAN_ENROLLED_AT" ;;
    group_label: "Healthcare - enrollment details"
  }

  dimension: employee_selected_health_plan_id {
    type: number
    sql: ${TABLE}."EMPLOYEE_SELECTED_HEALTH_PLAN_ID" ;;
    group_label: "Foreign keys"
    description: "Health plan ID selected by an employee."
  }

  dimension_group: employee_selected_health_plan_updated {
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
    sql: ${TABLE}."EMPLOYEE_SELECTED_HEALTH_PLAN_UPDATED_AT" ;;
    group_label: "Healthcare - enrollment details"
  }

  dimension: employer_cost {
    type: number
    sql: ${TABLE}."EMPLOYER_COST" ;;
    group_label: "Cost details"
  }

  dimension: employment_country {
    type: string
    sql: ${TABLE}."EMPLOYMENT_COUNTRY" ;;
    map_layer_name: countries
    group_label: "Contract details"
  }

  dimension: employment_state {
    type: string
    sql: ${TABLE}."EMPLOYMENT_STATE" ;;
    group_label: "Contract details"
  }

  dimension: employment_type {
    type: string
    sql: ${TABLE}."EMPLOYMENT_TYPE" ;;
    group_label: "Contract details"
  }

  dimension_group: end {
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
    sql: ${TABLE}."END_DATE" ;;
    group_label: "Ending details"
  }

  dimension_group: end_date_confirmed {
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
    sql: ${TABLE}."END_DATE_CONFIRMED_AT" ;;
    group_label: "Ending details"
  }

  dimension: ending_additional_info {
    type: string
    sql: ${TABLE}."ENDING_ADDITIONAL_INFO" ;;
    group_label: "Ending details"
  }

  dimension: ending_approval_status {
    type: string
    sql: ${TABLE}."ENDING_APPROVAL_STATUS" ;;
    group_label: "Ending details"
  }

  dimension_group: ending_approved {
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
    sql: ${TABLE}."ENDING_APPROVED_AT" ;;
    group_label: "Ending details"
  }

  dimension_group: ending_documents_confirmed {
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
    sql: ${TABLE}."ENDING_DOCUMENTS_CONFIRMED_AT" ;;
    group_label: "Ending details"
  }

  dimension_group: ending_final_payment_confirmed {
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
    sql: ${TABLE}."ENDING_FINAL_PAYMENT_CONFIRMED_AT" ;;
    group_label: "Ending details"
  }

  dimension: ending_info_reason {
    type: string
    sql: ${TABLE}."ENDING_INFO_REASON" ;;
    group_label: "Ending details"
  }

  dimension: ending_type {
    type: string
    sql: ${TABLE}."ENDING_TYPE" ;;
    group_label: "Ending details"
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
    primary_key: yes
  }

  dimension_group: eor_contract_updated {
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
    sql: ${TABLE}."EOR_CONTRACT_UPDATED_AT" ;;
  }

  dimension_group: registered_by_icp_at {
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
    sql: ${TABLE}."REGISTERED_BY_ICP_AT" ;;
  }

  dimension: eor_id {
    type: number
    sql: ${TABLE}."EOR_ID" ;;
    group_label: "Foreign keys"
  }

  dimension: eor_management_commission {
    type: number
    sql: ${TABLE}."EOR_MANAGEMENT_COMMISSION" ;;
    group_label: "Cost details"
  }

  dimension: severance_accrual_total_amount {
    type: number
    sql: ${TABLE}."SEVERANCE_ACCRUAL_TOTAL_AMOUNT" ;;
    group_label: "Severance accrual details"
  }

  dimension: severance_accrual_amount_paid {
    type: number
    sql: ${TABLE}."SEVERANCE_ACCRUAL_AMOUNT_PAID" ;;
    group_label: "Severance accrual details"
  }

  dimension: severance_accrual_paid_months {
    type: number
    sql: ${TABLE}."SEVERANCE_ACCRUAL_PAID_MONTHS" ;;
    group_label: "Severance accrual details"
  }

  dimension: severance_accrual_total_months {
    type: number
    sql: ${TABLE}."SEVERANCE_ACCRUAL_TOTAL_MONTHS" ;;
    group_label: "Severance accrual details"
  }

  dimension: severance_accrual_status {
    type: number
    sql: ${TABLE}."SEVERANCE_ACCRUAL_STATUS" ;;
    group_label: "Severance accrual details"
  }

  dimension_group: exclusivity_end {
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
    sql: ${TABLE}."EXCLUSIVITY_END" ;;
    group_label: "Cost details"
  }

  dimension_group: first_deposit_created {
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
    sql: ${TABLE}."FIRST_DEPOSIT_CREATED_AT" ;;
    group_label: "Deposit details"
  }

  dimension_group: first_deposit_due {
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
    sql: ${TABLE}."FIRST_DEPOSIT_DUE_AT" ;;
    group_label: "Deposit details"
  }

  dimension_group: first_deposit_paid {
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
    sql: ${TABLE}."FIRST_DEPOSIT_PAID_AT" ;;
    group_label: "Deposit details"
  }

  dimension: first_month_employer_cost {
    type: number
    sql: ${TABLE}."FIRST_MONTH_EMPLOYER_COST" ;;
    group_label: "Cost details"
  }

  dimension: first_month_salary {
    type: number
    sql:
      case
        when ${eor.is_internal} = false then ${TABLE}."FIRST_MONTH_SALARY"
        else
          {% if _user_attributes['can_view_internal_eor_salaries']  == 'yes' %}
            ${TABLE}."FIRST_MONTH_SALARY"
          {% else %}
            -1
          {% endif %}
        end;;
    group_label: "Cost details"
  }

  dimension: has_work_visa {
    type: yesno
    sql: ${TABLE}."HAS_WORK_VISA" ;;
    group_label: "Contract details"
  }

  dimension: health_allowance {
    type: number
    sql: ${TABLE}."HEALTH_ALLOWANCE" ;;
    group_label: "Healthcare - enrollment details"
  }

  dimension: health_allowance_realized {
    type: number
    sql: ${TABLE}."HEALTH_ALLOWANCE_REALIZED" ;;
    group_label: "Healthcare - enrollment details"
  }

  dimension: health_benefit {
    type: number
    sql: ${TABLE}."HEALTH_BENEFIT" ;;
    group_label: "Healthcare - client selection"
  }

  dimension: health_insurance_amount_paid {
    type: number
    value_format_name: id
    sql: ${TABLE}."HEALTH_INSURANCE_AMOUNT_PAID" ;;
    group_label: "Healthcare - enrollment details"
  }

  dimension: health_insurance_amount_realized {
    type: number
    sql: ${TABLE}."HEALTH_INSURANCE_AMOUNT_REALIZED" ;;
    group_label: "Healthcare - enrollment details"
  }

  dimension: health_insurance_offer_status {
    type: string
    sql: ${TABLE}."HEALTH_INSURANCE_OFFER_STATUS" ;;
    group_label: "Healthcare - client selection"
  }

  dimension: health_insurance_plan_status {
    type: string
    sql: ${TABLE}."HEALTH_INSURANCE_PLAN_STATUS" ;;
    group_label: "Healthcare - enrollment details"
  }

  dimension: health_insurance_registration_number {
    type: string
    sql: ${TABLE}."HEALTH_INSURANCE_REGISTRATION_NUMBER" ;;
    group_label: "Healthcare - enrollment details"
  }

  dimension_group: health_insurance_update {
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
    sql: ${TABLE}."HEALTH_INSURANCE_UPDATE_AT" ;;
    group_label: "Healthcare - enrollment details"
  }

  dimension_group: health_plan_enrolled {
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
    sql: ${TABLE}."HEALTH_PLAN_ENROLLED_AT" ;;
    group_label: "Healthcare - client selection"
  }

  dimension: health_plan_id {
    type: number
    sql: ${TABLE}."HEALTH_PLAN_ID" ;;
    group_label: "Foreign keys"
    description: "Health plan ID selected and offered by the client."

  }

  dimension_group: health_plan_updated {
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
    sql: ${TABLE}."HEALTH_PLAN_UPDATED_AT" ;;
    group_label: "Healthcare - client selection"
  }

  dimension_group: benefit_reporting_contract_end {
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
    sql: ${TABLE}."BENEFIT_REPORTING_END_DATE" ;;
    description: "If a termination date is not cancelled then the end date of termination or end date of fixed eor contract"
  }

  dimension: health_setting_cover_all {
    type: yesno
    sql: ${TABLE}."HEALTH_SETTING_COVER_ALL" ;;
    group_label: "Healthcare - client selection"
  }

  dimension: health_setting_cover_dependents {
    type: yesno
    sql: ${TABLE}."HEALTH_SETTING_COVER_DEPENDENTS" ;;
    group_label: "Healthcare - client selection"
  }

  dimension: health_settings {
    type: string
    sql: ${TABLE}."HEALTH_SETTINGS" ;;
    group_label: "Healthcare - client selection"
  }

  dimension: holidays_type {
    type: string
    sql: ${TABLE}."HOLIDAYS_TYPE" ;;
    group_label: "Contract details"
  }

  dimension: invoice_updated_after_15th {
    type: yesno
    sql: ${TABLE}."INVOICE_UPDATED_AFTER_15TH" ;;
    group_label: "True/false flags"
  }

  dimension: invoice_updated_after_25th {
    type: yesno
    sql: ${TABLE}."INVOICE_UPDATED_AFTER_25TH" ;;
    group_label: "True/false flags"
  }

  dimension: is_active_payroll {
    type: number
    sql: ${TABLE}."IS_ACTIVE_PAYROLL" ;;
    group_label: "True/false flags"
  }

  dimension: is_deel_covered_country {
    type: number
    sql: ${TABLE}."IS_DEEL_COVERED_COUNTRY" ;;
    group_label: "True/false flags"
  }

  dimension: is_early_invoice_enabled {
    type: yesno
    sql: ${TABLE}."IS_EARLY_INVOICE_ENABLED" ;;
    group_label: "True/false flags"
  }

  dimension: is_ex_onhold {
    type: yesno
    sql: ${TABLE}."IS_EX_ONHOLD" ;;
    group_label: "True/false flags"
  }

  dimension: is_fully_countersigned {
    type: yesno
    sql: ${TABLE}."IS_FULLY_COUNTERSIGNED" ;;
    group_label: "True/false flags"
  }

  dimension: is_termination_in_progress {
    type: number
    sql: ${TABLE}."IS_TERMINATION_IN_PROGRESS" ;;
    group_label: "True/false flags"
  }

  dimension: is_termination_completed {
    type: yesno
    sql: ${TABLE}."IS_TERMINATION_COMPLETED" ;;
    group_label: "True/false flags"
  }

  dimension: has_termination_requested_during_probation_period {
    type: yesno
    sql: ${TABLE}."HAS_TERMINATION_REQUESTED_DURING_PROBATION_PERIOD" ;;
    group_label: "True/false flags"
  }

  dimension: termination_type {
    type: string
    sql: ${TABLE}."TERMINATION_TYPE" ;;
    group_label: "Contract details"
  }

  dimension: termination_status {
    type: string
    sql: ${TABLE}."TERMINATION_STATUS" ;;
    group_label: "Contract details"
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}."JOB_TITLE" ;;
    group_label: "Contract details"
  }

  dimension_group: last_onhold_note_created {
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
    sql: ${TABLE}."LAST_ONHOLD_NOTE_CREATED_AT" ;;
  }

  dimension_group: last_profile_note_created {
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
    sql: ${TABLE}."LAST_PROFILE_NOTE_CREATED_AT" ;;
  }

  dimension_group: late_start {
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
    sql: ${TABLE}."LATE_START_DATE" ;;
  }

  dimension: management_fee {
    type: number
    sql: ${TABLE}."MANAGEMENT_FEE" ;;
    group_label: "Cost details"
  }

  dimension: management_fee_usd {
    type: number
    sql: ${TABLE}."MANAGEMENT_FEE_USD" ;;
    group_label: "Cost details"
  }

  dimension: number_of_dependents_on_plan {
    type: number
    sql: ${TABLE}."NUMBER_OF_DEPENDENTS_ON_PLAN" ;;
    group_label: "Healthcare - enrollment details"
  }

  dimension: organization_type {
    type: string
    sql: ${TABLE}."ORGANIZATION_TYPE" ;;
    group_label: "Contract details"
  }

  dimension: probation_period_type {
    type: string
    sql: ${TABLE}."PROBATION_PERIOD_TYPE" ;;
    group_label: "Contract details"
  }

  dimension: probation_period {
    type: number
    sql: ${TABLE}."PROBATION_PERIOD" ;;
    group_label: "Contract details"
  }

   dimension: end_of_probation_period {
    type: date
    sql: ${TABLE}."END_OF_PROBATION_PERIOD" ;;
    group_label: "Contract details"
  }

  dimension_group: proof_of_work_expiration {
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
    sql: ${TABLE}."PROOF_OF_WORK_EXPIRATION_DATE" ;;
    group_label: "Contract details"
  }

  dimension: proof_of_work_status {
    type: string
    sql: ${TABLE}."PROOF_OF_WORK_STATUS" ;;
    group_label: "Contract details"
  }

  dimension: quote {
    type: string
    sql: ${TABLE}."QUOTE" ;;
    group_label: "Cost details"
  }

  dimension_group: quote_requested {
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
    sql: ${TABLE}."QUOTE_REQUESTED_AT" ;;
    group_label: "Cost details"
  }

  dimension_group: quote_responded {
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
    sql: ${TABLE}."QUOTE_RESPONDED_AT" ;;
    group_label: "Cost details"
  }

  dimension_group: quote_sent_to_client {
    type: time
    description: "The time we send the quote to the client for them to approve/sign"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."QUOTE_SENT_TO_CLIENT_AT" ;;
  }


  dimension: refund_client_method_id {
    type: number
    sql: ${TABLE}."REFUND_CLIENT_METHOD_ID" ;;
    group_label: "Foreign keys"
  }

  dimension_group: requested_termination_date {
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
    sql: ${TABLE}."REQUESTED_TERMINATION_DATE" ;;
    group_label: "Ending details"
  }

  dimension: salary {
    type: number
    sql:
      case
        when ${eor.is_internal} = false then ${TABLE}."SALARY"
        else
          {% if _user_attributes['can_view_internal_eor_salaries']  == 'yes' %}
            ${TABLE}."SALARY"
          {% else %}
            -1
          {% endif %}
        end;;
    group_label: "Contract details"
  }

  dimension_group: salary_effective {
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
    sql: ${TABLE}."SALARY_EFFECTIVE_AT" ;;
    group_label: "Contract details"
  }

  dimension_group: salary_effective_timezone {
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
    sql: ${TABLE}."SALARY_EFFECTIVE_TIMEZONE" ;;
    group_label: "Contract details"
  }

  dimension: salary_usd {
    type: number
    sql:
      case
        when ${eor.is_internal} = false then ${TABLE}."SALARY_USD"
        else
          {% if _user_attributes['can_view_internal_eor_salaries']  == 'yes' %}
            ${TABLE}."SALARY_USD"
          {% else %}
            -1
          {% endif %}
        end;;
    group_label: "Contract details"
  }

  dimension: scope {
    type: string
    sql: ${TABLE}."SCOPE" ;;
    group_label: "Contract details"
  }

  dimension_group: sent_to_client {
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
    sql: CAST(${TABLE}."SENT_TO_CLIENT_AT" AS TIMESTAMP_NTZ) ;;
    group_label: "Contract details"
  }

  dimension_group: sent_to_employee {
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
    sql: CAST(${TABLE}."SENT_TO_EMPLOYEE_AT" AS TIMESTAMP_NTZ) ;;
    group_label: "Contract details"
  }

  dimension: signing_bonus {
    type: number
    sql: ${TABLE}."SIGNING_BONUS" ;;
    group_label: "Contract details"
  }

  dimension: signing_bonus_usd {
    type: number
    sql: ${TABLE}."SIGNING_BONUS_USD" ;;
    group_label: "Contract details"
  }

  dimension_group: sow_effective {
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
    sql: ${TABLE}."SOW_EFFECTIVE_DATE" ;;
    group_label: "Contract details"
  }

  dimension: sow_status {
    type: string
    sql: ${TABLE}."SOW_STATUS" ;;
    group_label: "Contract details"
  }

  dimension: supports_automatic_quote_generation {
    type: yesno
    description: "Whether the employment country supports automatic quote generation or not"
    sql: ${TABLE}."SUPPORTS_AUTOMATIC_QUOTE_GENERATION" ;;
  }

  dimension_group: start {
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
    sql: ${TABLE}."START_DATE" ;;
  }

  dimension_group: start_end_date_updated {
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
    sql: ${TABLE}."START_END_DATE_UPDATED_AT" ;;
  }

  dimension: step_additional_details {
    type: string
    sql: ${TABLE}."STEP_ADDITIONAL_DETAILS" ;;
    group_label: "Contract step details"
  }

  dimension: step_bank_details {
    type: string
    sql: ${TABLE}."STEP_BANK_DETAILS" ;;
    group_label: "Contract step details"
  }

  dimension: step_compliance_docs {
    type: string
    sql: ${TABLE}."STEP_COMPLIANCE_DOCS" ;;
    group_label: "Contract step details"
  }

  dimension: step_deposit {
    type: string
    sql: ${TABLE}."STEP_DEPOSIT" ;;
    group_label: "Contract step details"
  }

  dimension: step_sexual_harassment_training {
    type: string
    sql: ${TABLE}."STEP_SEXUAL_HARASSMENT_TRAINING" ;;
    group_label: "Contract step details"
  }

  dimension: step_sign_contract {
    type: string
    sql: ${TABLE}."STEP_SIGN_CONTRACT" ;;
    group_label: "Contract step details"
  }

  dimension: step_sign_up {
    type: string
    sql: ${TABLE}."STEP_SIGN_UP" ;;
    group_label: "Contract step details"
  }

  dimension: step_signing_bonus {
    type: string
    sql: ${TABLE}."STEP_SIGNING_BONUS" ;;
    group_label: "Contract step details"
  }

  dimension_group: termination_requested {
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
    sql: ${TABLE}."TERMINATION_REQUESTED_AT" ;;
    group_label: "Ending details"
  }

  dimension: total_active_payslips {
    type: number
    sql: ${TABLE}."TOTAL_ACTIVE_PAYSLIPS" ;;
    group_label: "Contract activity"
  }

  dimension: total_active_payslips_approved {
    type: number
    sql: ${TABLE}."TOTAL_ACTIVE_PAYSLIPS_APPROVED" ;;
    group_label: "Contract activity"
  }

  dimension: total_active_payslips_pending_approval {
    type: number
    sql: ${TABLE}."TOTAL_ACTIVE_PAYSLIPS_PENDING_APPROVAL" ;;
    group_label: "Contract activity"
  }

  dimension: total_missing_files {
    type: number
    sql: ${TABLE}."TOTAL_MISSING_FILES" ;;
    group_label: "Contract activity"
  }

  dimension: total_non_optional_missing_files {
    type: number
    sql: ${TABLE}."TOTAL_NON_OPTIONAL_MISSING_FILES" ;;
    group_label: "Contract activity"
  }

  dimension: total_non_optional_requirements {
    type: number
    sql: ${TABLE}."TOTAL_NON_OPTIONAL_REQUIREMENTS" ;;
    group_label: "Contract activity"
  }

  dimension: total_non_optional_uploaded_files {
    type: number
    sql: ${TABLE}."TOTAL_NON_OPTIONAL_UPLOADED_FILES" ;;
    group_label: "Contract activity"
  }

  dimension: total_requirements {
    type: number
    sql: ${TABLE}."TOTAL_REQUIREMENTS" ;;
    group_label: "Contract activity"
  }

  dimension: total_uploaded_files {
    type: number
    sql: ${TABLE}."TOTAL_UPLOADED_FILES" ;;
    group_label: "Contract activity"
  }

  dimension_group: updated_at {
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

  dimension: variable {
    type: string
    sql: ${TABLE}."VARIABLE" ;;
    group_label: "Contract details"
  }

  dimension: annual_variable_compensation {
    type: number
    sql: ${TABLE}."ANNUAL_VARIABLE_COMPENSATION" ;;
    group_label: "Contract details"
  }

  dimension: was_healthcare_ever_offered {
    type: string
    sql: ${TABLE}."WAS_HEALTHCARE_EVER_OFFERED" ;;
    description: ""
    group_label: "Healthcare - client selection"
  }

  dimension: was_healthcare_ever_enrolled {
    type: string
    sql: ${TABLE}."WAS_HEALTHCARE_EVER_ENROLLED" ;;
    group_label: "Healthcare - enrollment details"
  }

  dimension_group: health_insurance_last_ingest_at {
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
    sql: ${TABLE}."HEALTH_INSURANCE_LAST_INGEST_AT" ;;
    group_label: "Healthcare - enrollment details"
  }

  dimension: country_data_version_id {
    type: number
    sql: ${TABLE}."COUNTRY_DATA_VERSION_ID" ;;
    group_label: "Foreign keys"
  }

  dimension: is_final_invoice_paid {
    type:  yesno
    sql: ${TABLE}."IS_FINAL_INVOICE_PAID" ;;
    group_label: "True/false flags"
  }

  dimension: is_payroll_eligible {
    type:  yesno
    sql: ${TABLE}."IS_PAYROLL_ELIGIBLE" ;;
    group_label: "True/false flags"
  }

  dimension: is_registered_by_icp {
    type:  yesno
    sql: ${TABLE}."REGISTERED_BY_ICP" ;;
    group_label: "True/false flags"
  }

  dimension: was_migrated_to_gp {
    type:  yesno
    sql: ${TABLE}."WAS_MIGRATED_TO_GP" ;;
    group_label: "True/false flags"
  }

  dimension: msa_has_attachment {
    type:  yesno
    sql: ${TABLE}."MSA_HAS_ATTACHMENT" ;;
    group_label: "MSA details"
  }

  dimension: is_offboarding_fee_required {
    type:  yesno
    sql: ${TABLE}."IS_OFFBOARDING_FEE_REQUIRED" ;;
    group_label: "MSA details"
  }

  dimension: msa_template_name {
    type:  string
    sql: ${TABLE}."MSA_TEMPLATE_NAME" ;;
    group_label: "MSA details"
  }

  dimension_group: msa_effective_date {
    type: time
    timeframes: [
      time,
      date
    ]
    sql: ${TABLE}."MSA_EFFECTIVE_DATE" ;;
    group_label: "MSA details"
  }

  dimension_group: msa_deel_signed_at {
    type: time
    timeframes: [
      time,
      date
    ]
    sql: ${TABLE}."MSA_DEEL_SIGNED_AT" ;;
    group_label: "MSA details"
  }

  dimension_group: msa_client_signed_at {
    type: time
    timeframes: [
      time,
      date
    ]
    sql: ${TABLE}."MSA_CLIENT_SIGNED_AT" ;;
    group_label: "MSA details"
  }

########################
# CUSTOM DIMENSIONS
########################

  dimension: eor_type_order {
    type: number
    sql: CASE
            WHEN eor_type = 'deel' THEN 0
            WHEN eor_type = 'partner' THEN 1
            WHEN eor_type = 'affiliate' THEN 2
            WHEN eor_type = 'exclusivity' THEN 3
          END;;
    hidden: yes
  }

  dimension: ammendments_count_tier {
    type: tier
    tiers: [0,1,3,5,10]
    style: integer
    sql: ${TABLE}."AMMENDMENTS_COUNT" ;;
    hidden: yes
  }

  dimension: salary_number_2dp {
    type: number
    sql: replace(replace(round(${salary}, 2)::text, '.', ''), ',', '');;
    group_label: "Contract details"
  }

  dimension: is_active_payslip {
    type:  yesno
    sql: ${total_active_payslips} > 0;;
    group_label: "True/false flags"
  }

  # Timezones

  dimension_group: time_off_start_timezone {
    type: time
    timeframes: [
      date,
      time,
      raw,
    ]
    sql: to_timestamp_ntz(convert_timezone(${contract.timezone}, ${time_off_requests.start_date_raw})) ;;
    group_label: "Timezones"
  }

  dimension_group: time_off_end_timezone {
    type: time
    timeframes: [
      date,
      time,
      raw,
    ]
    sql: to_timestamp_ntz(convert_timezone(${contract.timezone}, ${time_off_requests.end_date_raw})) ;;
    group_label: "Timezones"
  }

  dimension_group: time_off_start_end_timezone {
    type: time
    timeframes: [
      date,
      time,
    ]
    sql: coalesce(${time_off_start_timezone_raw}, ${time_off_end_timezone_raw}) ;;
    group_label: "Timezones"
  }

  dimension_group: requested_termination_timezone {
    type: time
    timeframes: [
      time,
      date,
    ]
    sql: convert_timezone(${contract.timezone}, ${requested_termination_date_raw}) ;;
    group_label: "Timezones"
  }

  dimension_group: sow_effective_timezone {
    type: time
    timeframes: [
      time,
      date,
    ]
    sql: convert_timezone(${contract.timezone}, ${eor_sow.effective_raw}) ;;
    group_label: "Timezones"
  }

  dimension_group: amended_start_timezone {
    type: time
    timeframes: [
      time,
      date,
    ]
    sql: case when ${eor_sow.amended_items}::text ilike '%startdate%' then convert_timezone(${contract.timezone}, ${eor_sow.start_raw}) end;;
    group_label: "Timezones"
  }

}
