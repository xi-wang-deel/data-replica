view: fact_eor_contracts {
  sql_table_name: "DBT_EOR"."FACT_EOR_CONTRACTS"
    ;;
  drill_fields: [eor_contract_id]

  dimension: eor_contract_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
  }

  dimension: accrual_months_left {
    type: number
    sql: ${TABLE}."ACCRUAL_MONTHS_LEFT" ;;
    description: "Months left to accrue on deposit if applicable."
  }

  dimension: accrual_status {
    type: string
    sql: ${TABLE}."ACCRUAL_STATUS" ;;
    description: "Active, cancelled, or pending deposit accrual."
  }

  dimension: accrual_total_months {
    type: number
    sql: ${TABLE}."ACCRUAL_TOTAL_MONTHS" ;;
  }

  dimension: step_additional_details {
    type: string
    sql: ${TABLE}."STEP_ADDITIONAL_DETAILS" ;;
    description: "Has reached 'additional_details' step."
  }

  dimension: step_bank_details {
    type: string
    sql: ${TABLE}."STEP_BANK_DETAILS" ;;
    description: "Has reached 'bank_details' step."
  }

  dimension: client_country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."CLIENT_COUNTRY" ;;
  }

  dimension: client_email {
    type: string
    sql: ${TABLE}."CLIENT_EMAIL" ;;
  }

  dimension: client_domain {
    type: string
    sql: split_part(split_part(${TABLE}."CLIENT_EMAIL", '@', 2), '.', 1);;
  }

  dimension: step_compliance_docs {
    type: string
    sql: ${TABLE}."STEP_COMPLIANCE_DOCS" ;;
    description: "Has reached 'compliance_docs' step."
  }

  # dimension_group: eor_contract_updated {
  #   type: time
  #   timeframes: [
  #     raw,
  #     time,
  #     date,
  #     week,
  #     month,
  #     quarter,
  #     year
  #   ]
  #   sql: CAST(${TABLE}."EOR_CONTRACT_UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  # }

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
    description: "Link to fact_contracts."
    hidden: yes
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: deposit_accrual_created {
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
    sql: CAST(${TABLE}."DEPOSIT_ACCRUAL_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  # dimension_group: deposit_created {
  #   type: time
  #   timeframes: [
  #     raw,
  #     time,
  #     date,
  #     week,
  #     month,
  #     quarter,
  #     year
  #   ]
  #   sql: CAST(${TABLE}."DEPOSIT_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  # }

  dimension_group: first_deposit_created_at {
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
    sql: CAST(${TABLE}."FIRST_DEPOSIT_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_deposit_due_at {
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
    sql: CAST(${TABLE}."FIRST_DEPOSIT_DUE_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_deposit_paid_at {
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
    sql: CAST(${TABLE}."FIRST_DEPOSIT_PAID_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: count_deposits {
    type: number
    sql: ${TABLE}."COUNT_DEPOSITS" ;;
  }

  dimension: deposit_months {
    type: number
    sql: ${TABLE}."DEPOSIT_MONTHS" ;;
    description: "How many months salary are required as deposit."
  }

  dimension_group: effective {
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
    sql: CAST(${TABLE}."EFFECTIVE_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: employee_address {
    type: string
    sql: ${TABLE}."EMPLOYEE_ADDRESS" ;;
  }

  dimension: employee_contract_id {
    type: number
    sql: ${TABLE}."EMPLOYEE_CONTRACT_ID" ;;
  }

  dimension: employee_email {
    type: string
    sql: ${TABLE}."EMPLOYEE_EMAIL" ;;
  }

  dimension: employee_legal_name {
    type: string
    sql: ${TABLE}."EMPLOYEE_LEGAL_NAME" ;;
  }

  dimension: employee_nationality {
    type: string
    sql: ${TABLE}."EMPLOYEE_NATIONALITY" ;;
  }

  dimension: employee_personal_id {
    type: string
    sql: ${TABLE}."EMPLOYEE_PERSONAL_ID" ;;
  }

  dimension: employee_profile_id {
    type: number
    sql: ${TABLE}."EMPLOYEE_PROFILE_ID" ;;
    hidden: yes
  }

  dimension: employee_qualification {
    type: string
    sql: ${TABLE}."EMPLOYEE_QUALIFICATION" ;;
  }

  dimension: employer_cost {
    type: number
    sql: ${TABLE}."EMPLOYER_COST" ;;
  }

  dimension: employment_country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."EMPLOYMENT_COUNTRY" ;;
  }

  dimension: employment_state {
    type: string
    sql: coalesce(${TABLE}."EMPLOYMENT_STATE", ${dim_contractor.residential_province}) ;;
  }

  dimension: employment_type {
    type: string
    sql: ${TABLE}."EMPLOYMENT_TYPE" ;;
    description: "Part or full time."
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
    sql: CAST(${TABLE}."END_DATE" AS TIMESTAMP_NTZ) ;;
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
    sql: CAST(${TABLE}."END_DATE_CONFIRMED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: ending_additional_info {
    type: string
    sql: ${TABLE}."ENDING_ADDITIONAL_INFO" ;;
  }

  dimension: ending_info_reason {
    type: string
    sql: ${TABLE}."ENDING_INFO_REASON" ;;
  }

  dimension: ending_approval_status {
    type: string
    sql: ${TABLE}."ENDING_APPROVAL_STATUS" ;;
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
    sql: CAST(${TABLE}."ENDING_APPROVED_AT" AS TIMESTAMP_NTZ) ;;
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
    sql: CAST(${TABLE}."ENDING_DOCUMENTS_CONFIRMED_AT" AS TIMESTAMP_NTZ) ;;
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
    sql: CAST(${TABLE}."ENDING_FINAL_PAYMENT_CONFIRMED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: ending_type {
    type: string
    sql: ${TABLE}."ENDING_TYPE" ;;
  }

  dimension: eor_country {
    type: string
    sql: ${TABLE}."EOR_COUNTRY" ;;
  }

  dimension: eor_email {
    type: string
    sql: ${TABLE}."EOR_EMAIL" ;;
  }

  dimension: eor_has_health_insurance {
    type: string
    sql: ${TABLE}."EOR_HAS_HEALTH_INSURANCE" ;;
  }

  dimension: eor_has_work_visa {
    type: yesno
    sql: ${TABLE}."EOR_HAS_WORK_VISA" ;;
  }

  dimension: eor_id {
    type: number
    sql: ${TABLE}."EOR_ID" ;;
  }

  dimension: eor_is_deposit_accrual_enabled {
    type: yesno
    sql: ${TABLE}."EOR_IS_DEPOSIT_ACCRUAL_ENABLED" ;;
  }

  dimension: eor_is_enabled {
    type: yesno
    sql: ${TABLE}."EOR_IS_ENABLED" ;;
  }

  dimension: eor_is_internal {
    type: yesno
    sql: ${TABLE}."EOR_IS_INTERNAL" ;;
  }

  dimension: eor_management_comission {
    type: number
    sql: ${TABLE}."EOR_MANAGEMENT_COMMISSION" ;;
    description: "Percentage taken as management commission"
  }

  dimension: eor_name {
    type: string
    sql: ${TABLE}."EOR_NAME" ;;
  }

  dimension: eor_payment_due_day {
    type: number
    sql: ${TABLE}."EOR_PAYMENT_DUE_DAY" ;;
  }

  dimension: eor_profile_id {
    type: number
    sql: ${TABLE}."EOR_PROFILE_ID" ;;
    description: "Link to dim_contractor."
  }

  dimension: eor_taxdata_id {
    type: number
    hidden: yes
    sql: ${TABLE}."EOR_TAXDATA_ID" ;;
  }

  dimension: eor_team_id {
    type: number
    hidden:  yes
    sql: ${TABLE}."EOR_TEAM_ID" ;;
  }

  dimension: eor_type {
    type: string
    sql: ${TABLE}."EOR_TYPE" ;;
    order_by_field: eor_type_order
    description: "Deel, partner or affiliate."
  }

  dimension: eor_type_order {
    type: number
    sql: CASE
            WHEN eor_type = 'deel' THEN 0
            WHEN eor_type = 'partner' THEN 1
            WHEN eor_type = 'affiliate' THEN 2
            WHEN eor_type = 'exclusivity' THEN 3
          END;;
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
    sql: CAST(${TABLE}."EXCLUSIVITY_END" AS TIMESTAMP_NTZ) ;;
    description: "Some clients have a free EOR contract in return for exclusively using Deel."
  }

  dimension: first_month_employer_cost {
    type: number
    sql: ${TABLE}."FIRST_MONTH_EMPLOYER_COST" ;;
  }

  dimension: first_month_salary {
    type: number
    sql: ${TABLE}."FIRST_MONTH_SALARY" ;;
  }

  dimension: has_work_visa {
    type: yesno
    sql: ${TABLE}."HAS_WORK_VISA" ;;
  }

  dimension: health_allowance {
    type: number
    sql: ${TABLE}."HEALTH_ALLOWANCE" ;;
  }

  dimension: health_benefit {
    type: number
    sql: ${TABLE}."HEALTH_BENEFIT" ;;
  }

  dimension: health_plan_id {
    type: number
    sql: ${TABLE}."HEALTH_PLAN_ID" ;;
    description: "Client selected health plan, use only this for healthcare enrolments."
  }

  dimension: health_insurance_plan_status {
    type: string
    sql: ${TABLE}."HEALTH_INSURANCE_PLAN_STATUS" ;;
  }

  dimension: health_insurance_amount_paid {
    type: number
    sql: ${TABLE}."HEALTH_INSURANCE_AMOUNT_PAID" ;;
  }

  dimension: number_of_dependents_on_plan {
    type: number
    sql: ${TABLE}."NUMBER_OF_DEPENDENTS_ON_PLAN" ;;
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
    sql: CAST(${TABLE}."HEALTH_INSURANCE_UPDATE_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: employee_selected_health_plan_id {
    type: number
    sql: ${TABLE}."EMPLOYEE_SELECTED_HEALTH_PLAN_ID" ;;
    description: "Populated by healthcare ingest, don't use for healthcare enrolments."
  }

  dimension: health_insurance_registration_number {
    type: string
    sql: ${TABLE}."HEALTH_INSURANCE_REGISTRATION_NUMBER" ;;
  }

  dimension: health_setting_cover_all {
    type: yesno
    sql: ${TABLE}."HEALTH_SETTING_COVER_ALL" ;;
  }

  dimension: health_setting_cover_dependents {
    type: yesno
    sql: ${TABLE}."HEALTH_SETTING_COVER_DEPENDENTS" ;;
  }

  dimension: health_insurance_offer_status {
    type: string
    sql: ${TABLE}."HEALTH_INSURANCE_OFFER_STATUS" ;;
  }

  dimension: health_allowance_realized {
    type: number
    sql: ${TABLE}."HEALTH_ALLOWANCE_REALIZED" ;;
  }

  dimension: health_insurance_amount_realized {
    type: number
    sql: ${TABLE}."HEALTH_INSURANCE_AMOUNT_REALIZED" ;;
  }

  dimension: holidays_type {
    type: string
    sql: ${TABLE}."HOLIDAYS_TYPE" ;;
    description: "Holidays per year."
  }

  dimension: is_deel {
    type: number
    sql: case
          when ${eor_type} = 'deel' then 1
          else 0
        end;;
    description: "Is a Deel EOR."
  }

  dimension: is_deel_covered_country {
    type: number
    sql: ${TABLE}."IS_DEEL_COVERED_COUNTRY" ;;
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}."JOB_TITLE" ;;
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
    sql: CAST(${TABLE}."LATE_START_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: management_fee {
    type: number
    sql: ${TABLE}."MANAGEMENT_FEE" ;;
  }

  dimension: management_fee_usd {
    type: number
    sql: ${TABLE}."MANAGEMENT_FEE_USD" ;;
  }

  dimension: salary_usd {
    type: number
    sql: ${TABLE}."SALARY_USD" ;;
  }

  dimension: signing_bonus_usd {
    type: number
    sql: ${TABLE}."SIGNING_BONUS_USD" ;;
  }

  # dimension: organisation_type {
  #   type: string
  #   sql: ${TABLE}."ORGANISATION_TYPE" ;;
  #   description: "Agreed work schedule."
  # }

  dimension: probation_period_type {
    type: string
    sql: ${TABLE}."PROBATION_PERIOD_TYPE" ;;
    description: "Length of probation."
  }

  dimension: quote {
    type: string
    sql: ${TABLE}."QUOTE" ;;
  }

  dimension: quote_currency {
    type: string
    sql: ${TABLE}."QUOTE_CURRENCY" ;;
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
    sql: CAST(${TABLE}."QUOTE_REQUESTED_AT" AS TIMESTAMP_NTZ) ;;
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
    sql: CAST(${TABLE}."QUOTE_RESPONDED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: ammendments_count {
    type: number
    sql: coalesce(${TABLE}."AMMENDMENTS_COUNT",0) ;;
  }

  dimension: ammendments_count_tier {
    type: tier
    tiers: [0,1,3,5,10]
    style: integer
    sql: ${TABLE}."AMMENDMENTS_COUNT" ;;
  }

  dimension: refund_client_method_id {
    type: number
    sql: ${TABLE}."REFUND_CLIENT_METHOD_ID" ;;
  }

  # dimension: refund_hourly_report_id {
  #   type: number
  #   sql: ${TABLE}."REFUND_HOURLY_REPORT_ID" ;;
  # }

  dimension: salary {
    type: number
    sql: ${TABLE}."SALARY" ;;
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
  }

  dimension: salary_number_2dp {
    type: number
    sql: replace(replace(round(${salary}, 2)::text, '.', ''), ',', '');;
  }

  dimension: scope {
    type: string
    sql: ${TABLE}."SCOPE" ;;
    description: "Contract scope."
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
  }

  dimension: step_sexual_harassment_training {
    type: string
    sql: ${TABLE}."STEP_SEXUAL_HARASSMENT_TRAINING" ;;
    description: "Has reached 'sexual_harassment_training' step."
  }

  dimension: step_sign_contract {
    type: string
    sql: ${TABLE}."STEP_SIGN_CONTRACT" ;;
    description: "Has reached 'sign_contract' step."
  }

  dimension: step_sign_up {
    type: string
    sql: ${TABLE}."STEP_SIGN_UP" ;;
    description: "Has reached 'sign_up' step."
  }

  dimension: step_signing_bonus {
    type: string
    sql: ${TABLE}."STEP_SIGNING_BONUS" ;;
    description: "Has reached 'signing_bonus' step."
  }

  dimension: signing_bonus {
    type: number
    sql: ${TABLE}."SIGNING_BONUS" ;;

  }

  dimension_group: sow_created {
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
    sql: CAST(${TABLE}."SOW_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: sow_status {
    type: string
    sql: ${TABLE}."SOW_STATUS" ;;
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
    sql: CAST(${TABLE}."START_DATE" AS TIMESTAMP_NTZ) ;;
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
    sql: CAST(${TABLE}."ACTUAL_START_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: start_end_updated {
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
    sql: CAST(${TABLE}."START_END_DATE_UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }


  dimension: total_acrrual_deposit_paid {
    type: number
    sql: ${TABLE}."TOTAL_ACRRUAL_DEPOSIT_PAID" ;;
  }

  dimension: total_accrual_deposit_paid_usd {
    type: number
    sql: ${TABLE}."TOTAL_ACRRUAL_DEPOSIT_PAID_USD" ;;
  }

  dimension: total_deposit_paid {
    type: number
    sql: ${TABLE}."TOTAL_DEPOSIT_PAID" ;;
  }

  dimension: total_deposit_paid_usd {
    type: number
    sql: ${TABLE}."TOTAL_DEPOSIT_PAID_USD" ;;
  }

  # dimension: total_requirements {
  #   type: number
  #   sql: ${TABLE}."TOTAL_REQIUREMENTS" ;;
  #   description: "Total documents required."
  # }

  dimension: total_non_optional_requirements {
    type: number
    sql: ${TABLE}."TOTAL_NON_OPTIONAL_REQUIREMENTS" ;;
    description: "Total non-optional documents required."
  }

  dimension: total_uploaded_files {
    type: number
    sql: ${TABLE}."TOTAL_UPLOADED_FILES" ;;
  }

  dimension: total_non_optional_uploaded_files {
    type: number
    sql: ${TABLE}."TOTAL_NON_OPTIONAL_UPLOADED_FILES" ;;
  }

  dimension: total_missing_files {
    type: number
    sql: ${TABLE}."TOTAL_MISSING_FILES" ;;
  }

  dimension: total_non_optional_missing_files {
    type: number
    sql: ${TABLE}."TOTAL_NON_OPTIONAL_MISSING_FILES" ;;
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
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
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
    sql: CAST(${TABLE}."BANK_INFO_UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: bank_info_payload {
    sql: ${TABLE}."BANK_INFO_PAYLOAD" ;;
  }

  dimension: variable {
    type: string
    sql: ${TABLE}."VARIABLE" ;;
    description: "Any varaible costs in the contract currency."
  }

  dimension: invoice_updated_after_15th {
    type: number
    sql: ${TABLE}."INVOICE_UPDATED_AFTER_15TH" ;;
  }

  dimension: invoice_updated_after_25th {
    type: number
    sql: ${TABLE}."INVOICE_UPDATED_AFTER_25TH" ;;
  }

  dimension: is_active_payroll {
    type: number
    sql: ${TABLE}."IS_ACTIVE_PAYROLL" ;;
  }

  dimension: total_active_payslips {
    type: number
    sql: ${TABLE}."TOTAL_ACTIVE_PAYSLIPS" ;;
  }

  dimension: total_active_payslips_pending_approval {
    type: number
    sql: ${TABLE}."TOTAL_ACTIVE_PAYSLIPS_PENDING_APPROVAL" ;;
  }

  dimension: total_active_payslips_approved {
    type: number
    sql: ${TABLE}."TOTAL_ACTIVE_PAYSLIPS_APPROVED" ;;
  }

  dimension: is_termination_in_progress {
    type: number
    sql: ${TABLE}."IS_TERMINATION_IN_PROGRESS" ;;
  }

  dimension: first_payroll_lock {
    type: number
    sql: ${TABLE}."FIRST_PAYROLL_LOCK" ;;
  }

  dimension: second_payroll_lock {
    type: number
    sql: ${TABLE}."SECOND_PAYROLL_LOCK" ;;
  }

  dimension: first_payroll_end {
    type: number
    sql: ${TABLE}."FIRST_PAYROLL_END" ;;
  }

  dimension: payroll_cycle_type {
    type: string
    sql: ${TABLE}."PAYROLL_CYCLE_TYPE" ;;
  }

  dimension: is_invoice_breakdown_enabled {
    type: string
    sql: ${TABLE}."IS_INVOICE_BREAKDOWN_ENABLED" ;;
  }

  dimension: pay_day_type {
    type: string
    sql: ${TABLE}."PAY_DAY_TYPE" ;;
  }

  dimension: pay_day {
    type: number
    sql: ${TABLE}."PAY_DAY" ;;
  }

  dimension_group: client_signed_at {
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
    sql: ${contract.client_signed_raw};;
  }

  dimension_group: employee_signed_at {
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
    sql: ${contract.contractor_signed_raw};;
  }

  dimension: created_date_category {
    type: string
    sql: ${TABLE}."CREATED_DATE_CATEGORY" ;;
  }

  dimension_group: termination_requested_at {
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
  }

  dimension_group: health_plan_enrolled_at {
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
    sql: CAST(${TABLE}."HEALTH_PLAN_ENROLLED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: employee_health_plan_enrolled_at {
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
    sql: CAST(${TABLE}."EMPLOYEE_HEALTH_PLAN_ENROLLED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: health_plan_updated_at {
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
    sql: CAST(${TABLE}."HEALTH_PLAN_UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: last_onhold_note_created_at {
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
    sql: CAST(${TABLE}."LAST_ONHOLD_NOTE_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: is_ex_onhold {
    type: yesno
    sql: ${TABLE}."IS_EX_ONHOLD" ;;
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
    sql: CAST(${TABLE}."LAST_PROFILE_NOTE_CREATED_AT" AS TIMESTAMP_NTZ) ;;
    description: "Date of the last profile note created or modified on the employee's profile."
  }

  dimension: proof_of_work_status {
    type: string
    sql: case when ${TABLE}."PROOF_OF_WORK_STATUS" is null then 'not_reviewed' else ${TABLE}."PROOF_OF_WORK_STATUS" end   ;;
  }

  dimension_group: proof_of_work_expiration_date {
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
    sql: CAST(${TABLE}."PROOF_OF_WORK_EXPIRATION_DATE" AS TIMESTAMP_NTZ) ;;
  }


########################
# CUSTOM DIMENSIONS
########################

  dimension: employment_state_name {
    type: string
    sql: case
          when ${employment_state} = 'ON' then 'Ontario'
          when ${employment_state} = 'QC' then 'Quebec'
          when ${employment_state} = 'NS' then 'Nova Scotia'
          when ${employment_state} = 'NB' then 'New Brunswick'
          when ${employment_state} = 'MB' then 'Manitoba'
          when ${employment_state} = 'BC' then 'British Columbia'
          when ${employment_state} = 'PE' then 'Prince Edward Island'
          when ${employment_state} = 'SK' then 'Saskatchewan'
          when ${employment_state} = 'AB' then 'Alberta'
          when ${employment_state} = 'NL' then 'Newfoundland and Labrador'
          else ${employment_state}
        end
          ;;
  }

  dimension: is_deposit_paid {
    type:  yesno
    sql: ${total_deposit_paid} > 0 ;;
  }

  dimension: is_active_payslip {
    type:  yesno
    sql: ${total_active_payslips} > 0;;
  }

  dimension: hours_from_sent_to_sign_by_client {
    type:  string
    sql:  case
            when ${sent_to_client_time} is not null
            and ${contract.client_signed_time} is not null
            and datediff(second, ${sent_to_client_time}, ${contract.client_signed_time}) <= 0 then 'Diff <= 0'
            when ${sent_to_client_time} is not null
            and ${contract.client_signed_time} is not null
            and datediff(second, ${sent_to_client_time}, ${contract.client_signed_time}) > 0 then 'Diff > 0'
            else 'no data'
            end ;;
  }

  dimension: hours_from_sent_to_sign_by_employee {
    type:  string
    sql:  case when datediff(hour, ${sent_to_employee_time}, ${contract.contractor_signed_time})  <= 0 then 'Diff <= 0' else 'Diff > 0' end ;;
  }

  dimension_group: start_timezone {
    type: time
    timeframes: [
      date,
      time,
    ]
    sql: to_timestamp_ntz(convert_timezone(${contract.timezone}, COALESCE(${TABLE}."LATE_START_DATE", ${TABLE}."START_DATE"))) ;;
  }

  dimension_group: time_off_start_timezone {
    type: time
    timeframes: [
      date,
      time,
      raw,
    ]
    sql: to_timestamp_ntz(convert_timezone(${contract.timezone}, ${eor_time_offs.start_raw})) ;;
  }

  dimension_group: time_off_end_timezone {
    type: time
    timeframes: [
      date,
      time,
      raw,
    ]
    sql: to_timestamp_ntz(convert_timezone(${contract.timezone}, ${eor_time_offs.end_raw})) ;;
  }

  dimension_group: time_off_start_end_timezone {
    type: time
    timeframes: [
      date,
      time,
    ]
    sql: coalesce(${time_off_start_timezone_raw}, ${time_off_end_timezone_raw}) ;;
  }

  dimension_group: requested_termination_timezone {
    type: time
    timeframes: [
      time,
      date,
    ]
    sql: convert_timezone(${contract.timezone}, ${requested_termination_date_raw}) ;;
  }

  dimension_group: sow_effective_timezone {
    type: time
    timeframes: [
      time,
      date,
    ]
    sql: convert_timezone(${contract.timezone}, ${fact_eor_sow.effective_raw}) ;;
  }

  dimension_group: amended_start_timezone {
    type: time
    timeframes: [
      time,
      date,
    ]
    sql: case when ${fact_eor_sow.amended_items}::text ilike '%startdate%' then convert_timezone(${contract.timezone}, ${fact_eor_sow.start_raw}) end;;
  }

  dimension: proof_of_work_expiration_category {
    type: string
    sql: case
            when datediff(day, current_date(), ${proof_of_work_expiration_date_date}) <= 0 then 'C) PoW Expired'
            when datediff(day, current_date(), ${proof_of_work_expiration_date_date}) <= 90 then 'B) PoW expiring in the next 3 months'
            when datediff(day, current_date(), ${proof_of_work_expiration_date_date}) > 90 then 'A) PoW expiring in more than 3 months'
         end
            ;;
    html: {% if value == 'A) PoW expiring in more than 3 months' %}
      <div style="color: #58933f; font-size:100%; text-align:center">{{ rendered_value }}</div>
      {% elsif value == 'B) PoW expiring in the next 3 months' %}
      <div style="color: #e1ae14; font-size:100%; text-align:center">{{ rendered_value }}</div>
      {% elsif value == 'C) PoW Expired' %}
      <div style="color: #cc0000; font-size:100%; text-align:center">{{ rendered_value }}</div>
      {% else %}
      <div style="color: black; font-size:100%; text-align:center">{{ rendered_value }}</div>
      {% endif %}
    ;;
  }

  # If natural end date has passed on active sow then use that if not termination date
  # Else termination date only
  dimension_group: eor_end_date {
    type: time
    timeframes: [
      time,
      date,
    ]
    sql: case
          when ${fact_eor_terminations.status} = 'CANCELLED' then null
          when ${end_raw} < current_date() then coalesce(${fact_eor_terminations.end_date_raw}, ${end_raw})
          else ${fact_eor_terminations.end_date_raw}
          end
        ;;
  }

# Fields for insurer values

  dimension: residential_country {
    type: string
    group_label: "EOR Insurer fields"
    map_layer_name: countries
    sql: ${employment_country} ;;
  }

  dimension: residential_state_name {
    type: string
    group_label: "EOR Insurer fields"
    sql: ${employment_state_name} ;;
  }

  dimension: payroll_file_number {
    type:  string
    group_label: "EOR Insurer fields"
    sql:  null ;;
  }

  dimension: position_id {
    type:  string
    group_label: "EOR Insurer fields"
    sql:  null ;;
  }

  dimension: middle_name {
    type:  string
    group_label: "EOR Insurer fields"
    sql:  null ;;
  }

  dimension: known_as {
    type:  string
    group_label: "EOR Insurer fields"
    sql:  null ;;
  }

  dimension: residential_address2 {
    type:  string
    group_label: "EOR Insurer fields"
    sql:  null ;;
  }

  dimension: mobile_phone_number {
    type:  string
    group_label: "EOR Insurer fields"
    sql:  null ;;
  }

  dimension: payroll_group {
    type:  string
    group_label: "EOR Insurer fields"
    sql:  null ;;
  }

  dimension: hire_date {
    type:  string
    group_label: "EOR Insurer fields"
    sql: coalesce(${actual_start_date}, ${contract.effective_date_date}) ;;
  }

  dimension: benefit_class {
    type:  string
    group_label: "EOR Insurer fields"
    sql: concat(coalesce(${dim_organization.legal_company_name_clean}, ''), ' - ', coalesce(split_part(${health_plan.name}, ' ', 1), '')) ;;
  }

  dimension: benefit_effective_date {
    type:  string
    group_label: "EOR Insurer fields"
   sql: coalesce(${actual_start_date}, ${contract.effective_date_date}) ;;
  }

  dimension: benefit_end_date {
    type:  string
    group_label: "EOR Insurer fields"
    sql: ${eor_end_date_date} ;;
  }

  dimension: salary_end_date {
    type:  string
    group_label: "EOR Insurer fields"
    sql: ${eor_end_date_date} ;;
  }

  dimension: inactive_date {
    type:  string
    group_label: "EOR Insurer fields"
    sql: null ;;
  }

  dimension: rehire_date {
    type:  string
    group_label: "EOR Insurer fields"
    sql: null ;;
  }

  dimension: smoker {
    type:  string
    group_label: "EOR Insurer fields"
    sql: null ;;
  }

  dimension: disabled {
    type:  string
    group_label: "EOR Insurer fields"
    sql: null ;;
  }

  dimension: tax_exempt {
    type:  string
    group_label: "EOR Insurer fields"
    sql: null ;;
  }

  dimension: division_code {
    type:  string
    group_label: "EOR Insurer fields"
    sql: null ;;
  }

  dimension: fully_working {
    type:  string
    group_label: "EOR Insurer fields"
    sql: 'Yes' ;;
  }

  dimension: deel_se_configured_health {
    type:  string
    group_label: "EOR Insurer fields"
    sql: case when ${health_provider.name} ilike '%Soderberg & Partners%' then 'Yes' end ;;
  }

  dimension: insurer_contract_status {
    type: string
    group_label: "EOR Insurer fields"
    sql: case
      when ${contract.status} in ('in_progress', 'processing_payment') then 'Active'
      when (${contract.status} in ('completed', 'cancelled', 'user_cancelled')
        or ${eor_end_date_date} <= current_date()) then 'Terminated'
      else 'Inactive'
      end;;
  }

  dimension: is_insurer_list {
    type: yesno
    group_label: "EOR Insurer fields"
    sql:  (${contract.status} in ('in_progress', 'processing_payment'))
          or (${contract.status} in ('completed', 'cancelled', 'user_cancelled')
            and ${eor_end_date_date} >= current_date() - interval '2 week'
            and ${eor_end_date_date} <= current_date())
          and ${contract.client_signed_raw} is not null
          and ${contract.contractor_signed_raw} is not null
          and ${employee_contract.client_signed_raw} is not null
          and ${employee_contract.contractor_signed_raw} is not null
      ;;
  }

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  dimension: dynamic_timeframe_quote_requested {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${quote_requested_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${quote_requested_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${quote_requested_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${quote_requested_quarter}
    END ;;
  }

  # dd-mm-yyyy for MX providers

  dimension: health_plan_enrolled_date_dd_mm_yyyy {
    group_label: "dd-mm-yyyy"
    type: string
    sql: concat(split_part(${health_plan_enrolled_at_date}, '-', 3), '-', split_part(${health_plan_enrolled_at_date}, '-', 2), '-', split_part(${health_plan_enrolled_at_date}, '-', 1));;
  }

  dimension: actual_start_date_dd_mm_yyyy {
    group_label: "dd-mm-yyyy"
    type: string
    sql: concat(split_part(${actual_start_date}, '-', 3), '-', split_part(${actual_start_date}, '-', 2), '-', split_part(${actual_start_date}, '-', 1));;
  }

  dimension: start_end_updated_date_dd_mm_yyyy {
    group_label: "dd-mm-yyyy"
    type: string
    sql: concat(split_part(${start_end_updated_date}, '-', 3), '-', split_part(${start_end_updated_date}, '-', 2), '-', split_part(${start_end_updated_date}, '-', 1));;
  }

# Payroll filter fields

  parameter: date_selector {
    type: date_time
    description: "Use this field to select a date to filter results by."
  }

  dimension_group: eor_mid_month {
    type: time
    timeframes: [
      time,
      date,
    ]
    label: "Mid-month date"
    group_label: "Payroll report filters"
    sql: case
          when ${employment_country} in ('US', 'CA', 'MX', 'RU', 'PR', 'BY', 'UA')
            then to_timestamp_ntz(convert_timezone(${contract.timezone}, coalesce(${contract_hourly_report.reviewed_raw}, ${contract_hourly_report.created_raw})))
          else null
        end;;
  }

  dimension_group: eor_mid_month_timezone {
    type: time
    timeframes: [
      time,
      date,
    ]
    label: "Created/approved date"
    group_label: "Payroll report filters"
    sql: to_timestamp_ntz(convert_timezone(${contract.timezone}, coalesce(${contract_hourly_report.reviewed_raw}, ${contract_hourly_report.created_raw})));;
  }

  # If monthly then lock between 14th and 18th of month
  # If not monthly (bimonthly) and after 14th, then lock between 14th and 18th of month
  # If not monthly (bimonthly). and 14th or earlier then lock between 1st and 4th of month
  dimension: payroll_lock_date_filter{
    type: yesno
    group_label: "Payroll report filters"
    sql: case
          when ${payroll_cycle_type} = 'MONTHLY'
            and ${payrolls.lock_time} between date_trunc('month', {% parameter date_selector %}) + interval '13 day'
            and date_trunc('month', {% parameter date_selector %}) + interval '17 day' then 'true'
          when ${payroll_cycle_type} != 'MONTHLY'
            and day({% parameter date_selector %}) > 14
            and ${payrolls.lock_time} between date_trunc('month', {% parameter date_selector %}) + interval '13 day'
            and date_trunc('month', {% parameter date_selector %}) + interval '17 day' then 'true'
          when ${payroll_cycle_type} != 'MONTHLY'
            and day({% parameter date_selector %}) <= 14
            and ${payrolls.lock_time} between date_trunc('month', {% parameter date_selector %})
            and date_trunc('month', {% parameter date_selector %}) + interval '3 day' then 'true'
          else 'false'
        end
        ;;
  }

  dimension: bimonthly_before_10th {
    type: yesno
    group_label: "Payroll report filters"
    sql: case
          when day({% parameter date_selector %}) < 10 and ${payroll_cycle_type} != 'BIMONTHLY' then 'false'
          else 'true'
        end;;
  }

  dimension: created_approved_in_payroll {
    type: yesno
    group_label: "Payroll report filters"
    sql:  case
            when ${payroll_cycle_type} = 'BIMONTHLY' and convert_timezone(${contract.timezone}, 'UTC', COALESCE(${contract_hourly_report.reviewed_raw}, ${contract_hourly_report.created_raw})) <= ${payrolls.lock_raw}
              and convert_timezone(${contract.timezone}, 'UTC', COALESCE(${contract_hourly_report.reviewed_raw}, ${contract_hourly_report.created_raw})) > (${payrolls.lock_raw} - INTERVAL '15 day') then 'true'
            when ${payroll_cycle_type} != 'BIMONTHLY' and convert_timezone(${contract.timezone}, 'UTC', COALESCE(${contract_hourly_report.reviewed_raw}, ${contract_hourly_report.created_raw})) <= ${payrolls.lock_raw}
              and convert_timezone(${contract.timezone}, 'UTC', COALESCE(${contract_hourly_report.reviewed_raw}, ${contract_hourly_report.created_raw})) > (${payrolls.lock_raw} - INTERVAL '1 month') then 'true'
            when convert_timezone(${contract.timezone}, 'UTC', COALESCE(${contract_hourly_report.reviewed_raw}, ${contract_hourly_report.created_raw})) <= ${payrolls.lock_raw}
              and ${payroll_hourly_report.payroll_id} = ${payrolls.payroll_id} then 'true'
            else 'false'
          end
    ;;
  }

  dimension: eor_internal_in_payroll {
    type: yesno
    group_label: "Payroll report filters"
    sql:  case
            when ${eor_is_internal} is null or ${eor_is_internal} = 'false' or
              (${eor_is_internal} = 'true' and ${eor_country} not in ('IL', 'US', 'DE', 'GB'))
              then 'true'
            else 'false'
          end
      ;;
  }

  ################
  #---MEASURES---#
  ################

  measure: count {
    type: count
    drill_fields: [contract.admin_dash_link,employee_legal_name, eor_name, employment_country, organization.company_name]
  }

  measure: avg_quote_ammendments {
    type: average
    precision: 2
    value_format: "0.00"
    sql: ${ammendments_count} ;;
    drill_fields: [contract.admin_dash_link,employee_legal_name, eor_name, employment_country]
  }

  measure: sum_quote_ammendments {
    type: sum
    precision: 2
    value_format: "0.00"
    sql: ${ammendments_count} ;;
    drill_fields: [contract.admin_dash_link,employee_legal_name, eor_name, employment_country]
  }


  measure: count_percent {
    type: percent_of_total
    hidden: yes
    sql: ${count} ;;
  }

  measure: count_and_percentage_hovering {
    type: count
    drill_fields: [contract.admin_dash_link,employee_legal_name, eor_name, employment_country]
    html: {{ rendered_value }} ({{ count_percent._rendered_value }});;
  }

  measure: count_deel {
    type: sum
    sql: CASE
            WHEN eor_type ='deel' THEN 1
            ELSE 0
         END;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: count_non_deel {
    type: sum
    sql: CASE
            WHEN eor_type <> 'deel' THEN 1
            ELSE 0
         END;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  dimension: has_uptodate_bank_info{
    type:  yesno
    sql:  ${bank_info_payload} is not null;;
    hidden: yes
  }

  measure: count_missing_bank_details {
    type: count
    filters: {
      field: has_uptodate_bank_info
      value: "no"
    }
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  dimension: has_nonoptional_missing_contract_requirements{
    type:  yesno
    sql:  ${total_non_optional_missing_files} > 0;;
    hidden: yes
  }

  measure: sum_nonoptional_missing_contract_requirements {
    type: sum
    sql: ${total_non_optional_missing_files};;
    filters: {
      field: has_nonoptional_missing_contract_requirements
      value: "yes"
    }
    drill_fields: [employee_legal_name, eor_name, employment_country, total_non_optional_missing_files, total_non_optional_requirements]
  }

  measure: sum_nonoptional_contract_requirements {
    type: sum
    sql: ${total_non_optional_requirements};;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: sum_total_active_payslips {
    type: sum
    sql: ${total_active_payslips};;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: sum_total_active_payslips_pending_approval {
    type: sum
    sql: ${total_active_payslips_pending_approval};;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: sum_total_active_payslips_approved {
    type: sum
    sql: ${total_active_payslips_approved};;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: deposit_total {
    type: sum
    precision: 2
    sql: ${total_deposit_paid} ;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: deposit_total_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${total_deposit_paid_usd} ;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: total_invoices_after_15th {
    type: sum
    sql: CASE
            WHEN ${invoice_updated_after_15th} = 1 THEN 1
            ELSE 0
         END;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: total_invoices_before_15th {
    type: sum
    sql: CASE
            WHEN ${invoice_updated_after_15th} = 0 THEN 1
            ELSE 0
         END;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: min_salary {
    type: min
    sql: ${salary} ;;
  }

  measure: max_salary {
    type: max
    sql: ${salary} ;;
  }

  measure: median_salary {
    type: median
    sql: ${salary} ;;
  }

  measure: avg_health_allowance {
    type: average
    sql: ${health_allowance} ;;
  }

# EOR EX DASHBOARD: TIME FROM QUOTE REQUESTED TO QUOTE RESPONDED [MINUTES]
  measure: quote_responded_time_p10 {
    type: percentile
    percentile: 10
    label: "p10"
    group_label: "Time to quote responded [minutes]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), coalesce(${quote_responded_time},${contract.contractor_signed_time})) > 0 then
                   datediff(minute, coalesce(${quote_requested_time},${contract.created_at_time}), coalesce(${quote_responded_time},${contract.contractor_signed_time}))
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: quote_responded_time_p25 {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "Time to quote responded [minutes]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), coalesce(${quote_responded_time},${contract.contractor_signed_time})) > 0 then
                   datediff(minute, coalesce(${quote_requested_time},${contract.created_at_time}), coalesce(${quote_responded_time},${contract.contractor_signed_time}))
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: quote_responded_time_median {
    type: median
    label: "p50 (median)"
    group_label: "Time to quote responded [minutes]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), coalesce(${quote_responded_time},${contract.contractor_signed_time})) > 0
              then datediff(minute, coalesce(${quote_requested_time},${contract.created_at_time}), coalesce(${quote_responded_time},${contract.contractor_signed_time}))
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: quote_responded_time_p75 {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "Time to quote responded [minutes]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), coalesce(${quote_responded_time},${contract.contractor_signed_time})) > 0 then
                   datediff(minute, coalesce(${quote_requested_time},${contract.created_at_time}), coalesce(${quote_responded_time},${contract.contractor_signed_time}))
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: quote_responded_time_p90 {
    type: percentile
    percentile: 90
    label: "p90"
    group_label: "Time to quote responded [minutes]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), coalesce(${quote_responded_time},${contract.contractor_signed_time})) > 0 then
                   datediff(minute, coalesce(${quote_requested_time},${contract.created_at_time}), coalesce(${quote_responded_time},${contract.contractor_signed_time}))
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: quote_responded_time_AVG {
    type: average
    label: "AVG"
    value_format_name: decimal_2
    group_label: "Time to quote responded [minutes]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), coalesce(${quote_responded_time},${contract.contractor_signed_time})) > 0 then
                   datediff(minute, coalesce(${quote_requested_time},${contract.created_at_time}), coalesce(${quote_responded_time},${contract.contractor_signed_time}))
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

# EOR EX DASHBOARD: TIME FROM QUOTE RESPONDED TO MSA SIGNED BY CLIENT [HOURS]
  measure: time_to_onboard_employee_median {
    type: median
    label: "p50 (median)"
    group_label: "Time to onboard employee [hours]"
    sql: datediff(hours, ${client_signed_at_time},${employee_contract.contractor_signed_time});;
  }

  measure: time_to_onboard_employee_average {
    type: average
    label: "AVG"
    group_label: "Time to onboard employee [hours]"
    sql: datediff(hours, ${client_signed_at_time},${employee_contract.contractor_signed_time});;
  }

  measure: time_quote_responded_to_client_signs_msa_median {
    type: median
    label: "p50 (median)"
    group_label: "Time from quote responded to client signs MSA [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_responded_time},${contract.contractor_signed_time}), ${contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_responded_time},${contract.contractor_signed_time}), ${contract.client_signed_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: time_quote_responded_to_client_signs_msa_avg {
    type: average
    label: "AVG"
    group_label: "Time from quote responded to client signs MSA [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_responded_time},${contract.contractor_signed_time}), ${contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_responded_time},${contract.contractor_signed_time}), ${contract.client_signed_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: time_quote_responded_to_client_signs_msa_p10 {
    type: percentile
    percentile: 10
    label: "p10"
    group_label: "Time from quote responded to client signs MSA [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_responded_time},${contract.contractor_signed_time}), ${contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_responded_time},${contract.contractor_signed_time}), ${contract.client_signed_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: time_quote_responded_to_client_signs_msa_p25 {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "Time from quote responded to client signs MSA [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_responded_time},${contract.contractor_signed_time}), ${contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_responded_time},${contract.contractor_signed_time}), ${contract.client_signed_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: time_quote_responded_to_client_signs_msa_p75 {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "Time from quote responded to client signs MSA [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_responded_time},${contract.contractor_signed_time}), ${contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_responded_time},${contract.contractor_signed_time}), ${contract.client_signed_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: time_quote_responded_to_client_signs_msa_p90 {
    type: percentile
    percentile: 90
    label: "p90"
    group_label: "Time from quote responded to client signs MSA [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_responded_time},${contract.contractor_signed_time}), ${contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_responded_time},${contract.contractor_signed_time}), ${contract.client_signed_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }


# EOR EX DASHBOARD: TIME FROM MSA SIGNED BY CLIENT TO DEPOSIT PAID [HOURS]

  measure: time_client_signs_msa_to_deposit_paid_median {
    type: median
    label: "p50 (median)"
    group_label: "Time from client signs MSA to deposit paid [minutes]"
    sql: case when datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_at_time}) >= 0 then
                   datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_at_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: time_client_signs_msa_to_deposit_paid_avg {
    type: average
    label: "AVG"
    group_label: "Time from client signs MSA to deposit paid [minutes]"
    sql: case when datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_at_time}) >= 0 then
                   datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_at_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: time_client_signs_msa_to_deposit_paid_p10 {
    type: percentile
    percentile: 10
    label: "p10"
    group_label: "Time from client signs MSA to deposit paid [minutes]"
    sql: case when datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_at_time}) >= 0 then
                   datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_at_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: time_client_signs_msa_to_deposit_paid_p25 {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "Time from client signs MSA to deposit paid [minutes]"
    sql: case when datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_at_time}) >= 0 then
                   datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_at_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: time_client_signs_msa_to_deposit_paid_p75 {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "Time from client signs MSA to deposit paid [minutes]"
    sql: case when datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_at_time}) >= 0 then
                   datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_at_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: time_client_signs_msa_to_deposit_paid_p90 {
    type: percentile
    percentile: 90
    label: "p90"
    group_label: "Time from client signs MSA to deposit paid [minutes]"
    sql: case when datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_at_time}) >= 0 then
                   datediff(minute, ${contract.client_signed_time}, ${first_deposit_paid_at_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

# EOR EX DASHBOARD: TIME FROM EA SIGNED BY EMPLOYEE TO DEEL COUNTERSIGN [HOURS]

  measure: time_employee_signs_ea_to_client_signs_ea_median {
    type: median
    label: "p50 (median)"
    group_label: "Time from employee signs EA to Deel signs EA [hours]"
    sql: case when datediff(millisecond, ${employee_contract.contractor_signed_time}, ${employee_contract.client_signed_time}) >= 0 then
                   datediff(minute, ${employee_contract.contractor_signed_time}, ${employee_contract.client_signed_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: time_employee_signs_ea_to_client_signs_ea_avg {
    type: average
    label: "AVG"
    group_label: "Time from employee signs EA to Deel signs EA [minutes]"
    sql: case when datediff(millisecond, ${employee_contract.contractor_signed_time}, ${employee_contract.client_signed_time}) >= 0 then
                   datediff(minute, ${employee_contract.contractor_signed_time}, ${employee_contract.client_signed_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: time_employee_signs_ea_to_client_signs_ea_p10 {
    type: percentile
    percentile: 10
    label: "p10"
    group_label: "Time from employee signs EA to Deel signs EA [minutes]"
    sql: case when datediff(millisecond, ${employee_contract.contractor_signed_time}, ${employee_contract.client_signed_time}) >= 0 then
                   datediff(minute, ${employee_contract.contractor_signed_time}, ${employee_contract.client_signed_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: time_employee_signs_ea_to_client_signs_ea_p25 {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "Time from employee signs EA to Deel signs EA [minutes]"
    sql: case when datediff(millisecond, ${employee_contract.contractor_signed_time}, ${employee_contract.client_signed_time}) >= 0 then
                   datediff(minute, ${employee_contract.contractor_signed_time}, ${employee_contract.client_signed_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: time_employee_signs_ea_to_client_signs_ea_p75 {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "Time from employee signs EA to Deel signs EA [minutes]"
    sql: case when datediff(millisecond, ${employee_contract.contractor_signed_time}, ${employee_contract.client_signed_time}) >= 0 then
                   datediff(minute, ${employee_contract.contractor_signed_time}, ${employee_contract.client_signed_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: time_employee_signs_ea_to_client_signs_ea_p90 {
    type: percentile
    percentile: 90
    label: "p90"
    group_label: "Time from employee signs EA to Deel signs EA [minutes]"
    sql: case when datediff(millisecond, ${employee_contract.contractor_signed_time}, ${employee_contract.client_signed_time}) >= 0 then
                   datediff(minute, ${employee_contract.contractor_signed_time}, ${employee_contract.client_signed_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

# EOR EX DASHBOARD: TIME FROM QUOTE REQUESTED TO EA SIGNED BY BOTH PARTIES [HOURS]

  measure: time_quote_requested_to_ea_sign_by_both_parties_median {
    type: median
    label: "p50 (median)"
    group_label: "Time from quote requested to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_requested_time},${contract.created_at_time}), ${employee_contract.client_signed_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: time_quote_requested_to_ea_sign_by_both_parties_avg {
    type: average
    label: "AVG"
    group_label: "Time from quote requested to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_requested_time},${contract.created_at_time}), ${employee_contract.client_signed_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: time_quote_requested_to_ea_sign_by_both_parties_p10 {
    type: percentile
    percentile: 10
    label: "p10"
    group_label: "Time from quote requested to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_requested_time},${contract.created_at_time}), ${employee_contract.client_signed_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: time_quote_requested_to_ea_sign_by_both_parties_p25 {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "Time from quote requested to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_requested_time},${contract.created_at_time}), ${employee_contract.client_signed_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: time_quote_requested_to_ea_sign_by_both_parties_p75 {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "Time from quote requested to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_requested_time},${contract.created_at_time}), ${employee_contract.client_signed_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: time_quote_requested_to_ea_sign_by_both_parties_p90 {
    type: percentile
    percentile: 90
    label: "p90"
    group_label: "Time from quote requested to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, coalesce(${quote_requested_time},${contract.created_at_time}), ${employee_contract.client_signed_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }


# EOR EX DASHBOARD: TIME FROM FIRST DEPOSIT PAID TO EA SIGNED BY BOTH PARTIES [HOURS]

  measure: time_deposit_paid_to_ea_sign_by_both_parties_median {
    type: median
    label: "p50 (median)"
    group_label: "Time from deposit_paid to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, ${first_deposit_paid_at_time}, ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, ${first_deposit_paid_at_time}, ${employee_contract.client_signed_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: time_deposit_paid_to_ea_sign_by_both_parties_avg {
    type: average
    label: "AVG"
    group_label: "Time from deposit_paid to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, ${first_deposit_paid_at_time}, ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, ${first_deposit_paid_at_time}, ${employee_contract.client_signed_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: time_deposit_paid_to_ea_sign_by_both_parties_p10 {
    type: percentile
    percentile: 10
    label: "p10"
    group_label: "Time from deposit_paid to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, ${first_deposit_paid_at_time}, ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, ${first_deposit_paid_at_time}, ${employee_contract.client_signed_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: time_deposit_paid_to_ea_sign_by_both_parties_p25 {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "Time from deposit_paid to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, ${first_deposit_paid_at_time}, ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, ${first_deposit_paid_at_time}, ${employee_contract.client_signed_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: time_deposit_paid_to_ea_sign_by_both_parties_p75 {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "Time from deposit_paid to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, ${first_deposit_paid_at_time}, ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, ${first_deposit_paid_at_time}, ${employee_contract.client_signed_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: time_deposit_paid_to_ea_sign_by_both_parties_p90 {
    type: percentile
    percentile: 90
    label: "p90"
    group_label: "Time from deposit_paid to EA signed by both parties [hours]"
    sql: case when datediff(millisecond, ${first_deposit_paid_at_time}, ${employee_contract.client_signed_time}) > 0 then
                   datediff(hour, ${first_deposit_paid_at_time}, ${employee_contract.client_signed_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  # EOR EX DASHBOARD: TIME FROM QUOTE REQUESTED TO FIRST DEPOSIT CREATED [hours]

  measure: time_quote_requested_to_deposit_created_median {
    type: median
    label: "p50 (median)"
    group_label: "Time from quote requested to deposit created [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), ${first_deposit_created_at_time}) >= 0 then
                   datediff(hour, coalesce(${quote_requested_time},${contract.created_at_time}), ${first_deposit_created_at_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: time_quote_requested_to_deposit_created_avg {
    type: average
    label: "AVG"
    group_label: "Time from quote requested to deposit created [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), ${first_deposit_created_at_time}) >= 0 then
                   datediff(hour, coalesce(${quote_requested_time},${contract.created_at_time}), ${first_deposit_created_at_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: time_quote_requested_to_deposit_created_p10 {
    type: percentile
    percentile: 10
    label: "p10"
    group_label: "Time from quote requested to deposit created [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), ${first_deposit_created_at_time}) >= 0 then
                   datediff(hour, coalesce(${quote_requested_time},${contract.created_at_time}), ${first_deposit_created_at_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: time_quote_requested_to_deposit_created_p25 {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "Time from quote requested to deposit created [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), ${first_deposit_created_at_time}) >= 0 then
                   datediff(hour, coalesce(${quote_requested_time},${contract.created_at_time}), ${first_deposit_created_at_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: time_quote_requested_to_deposit_created_p75 {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "Time from quote requested to deposit created [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), ${first_deposit_created_at_time}) >= 0 then
                   datediff(hour, coalesce(${quote_requested_time},${contract.created_at_time}), ${first_deposit_created_at_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: time_quote_requested_to_deposit_created_p90 {
    type: percentile
    percentile: 90
    label: "p90"
    group_label: "Time from quote requested to deposit created [hours]"
    sql: case when datediff(millisecond, coalesce(${quote_requested_time},${contract.created_at_time}), ${first_deposit_created_at_time}) >= 0 then
                   datediff(hour, coalesce(${quote_requested_time},${contract.created_at_time}), ${first_deposit_created_at_time})
              end;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: count_distinct_employee_email {
    type: count_distinct
    sql: ${employee_email};;
    drill_fields: [
      contract.contract_id,
      contract.admin_dash_link,
      contract.contractor_profile_id,
      contract.status,
      employee_legal_name,
      employee_address,
      dim_contractor.birth_date,
      employee_email,
      dim_organization.company_name
    ]
  }

  dimension: is_onboarding_solved {
    type: yesno
    label: "Is Onboarded"
    sql:  case when ${employee_contract.contractor_signed_raw}  is null then false else true end;;
  }


  measure: count_onboarded {
    type: count_distinct
    filters: {
    field: is_onboarding_solved
    value: "Yes"
  }
    sql: ${contract_id};;
    drill_fields: [
      contract.contract_id,
      contract.admin_dash_link,
      contract.contractor_profile_id,
      contract.status,
      employee_legal_name,
      employee_address,
      dim_contractor.birth_date,
      employee_email,
      dim_organization.company_name
    ]
  }

  measure: onboarded_rate {
    type: number
    value_format: "0.0%"
    sql: ${count_onboarded}* 1.0 /NULLIF(${count},0) ;;

  }


  dimension: is_termination_solved {
    type: yesno
    label: "Is Terminated"
    sql:  case when ${fact_eor_terminations.status} = 'COMPLETED'
          then true else false  end;;
  }


  measure: count_terminated {
    type: count_distinct
    filters: {
      field: is_termination_solved
      value: "Yes"
    }
    sql: ${contract_id};;
    drill_fields: [
      contract.contract_id,
      contract.admin_dash_link,
      contract.contractor_profile_id,
      contract.status,
      employee_legal_name,
      employee_address,
      dim_contractor.birth_date,
      employee_email,
      dim_organization.company_name
    ]
  }

  measure: termination_rate {
    type: number
    value_format: "0.0%"
    sql: ${count_terminated}* 1.0 /NULLIF(${count},0) ;;

  }

}

view: derived_active_nondeel_country_count {

  derived_table: {
    sql:
        select
          ecs.employment_country,
          count(*) as total_count,
          rank() over (order by count(*) desc) AS rnk
        from "DBT_EOR"."FACT_EOR_CONTRACTS" ecs
          left join "DBT_POSTGRES_RDS"."FACT_CONTRACTS" c
          on ecs.contract_id = c.contract_id
        where
          c.status in ('in_progress', 'processing_payment', 'waiting_for_client_payment')
          and ecs.eor_type <> 'deel'
        group by 1
        order by 2 desc
        ;;
  }

  measure: count {
    type: count
  }

  dimension: employment_country {
    type: string
    sql: ${TABLE}.employment_country ;;
  }

  dimension: total_count {
    type: number
    sql: ${TABLE}.total_count ;;
  }

  dimension: rnk {
    type: number
    sql: ${TABLE}.rnk ;;
  }

  dimension: ranked_country {
    type: string
    sql:
        case
          when ${rnk} < 10 THEN '0'|| ${rnk} || ') ' || ${employment_country}
          else ${rnk} || ') ' || ${employment_country}
        end ;;
  }

}
