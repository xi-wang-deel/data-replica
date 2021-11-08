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

  dimension: amount_refunded {
    type: number
    sql: ${TABLE}."AMOUNT_REFUNDED" ;;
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
    sql: CAST(${TABLE}."EOR_CONTRACT_UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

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

  dimension_group: deposit_created {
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
    sql: CAST(${TABLE}."DEPOSIT_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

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
    sql: ${TABLE}."EMPLOYMENT_STATE" ;;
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
    sql: ${TABLE}."EOR_MANAGEMENT_COMISSION" ;;
    description: "Percentage taken as management commission (100% for Deel EORs)."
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
    description: "Deel, partner, or affiliate."
  }

  dimension: eor_type_order {
    type: number
    sql: CASE
            WHEN eor_type = 'deel' THEN 0
            WHEN eor_type = 'partner' THEN 1
            WHEN eor_type = 'affiliate' THEN 2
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

  dimension: health_benefit {
    type: number
    sql: ${TABLE}."HEALTH_BENEFIT" ;;
  }

  dimension: health_plan_id {
    type: number
    sql: ${TABLE}."HEALTH_PLAN_ID" ;;
  }

  dimension: health_provider {
    type: string
    sql: ${TABLE}."HEALTH_PROVIDER" ;;
  }

  dimension_group: health_provider_created {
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
    sql: CAST(${TABLE}."HEALTH_PROVIDER_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: health_provider_url {
    type: string
    sql: ${TABLE}."HEALTH_PROVIDER_URL" ;;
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

  dimension: months_accrued {
    type: number
    sql: ${TABLE}."MONTHS_ACCRUED" ;;
    description: "Months accrued as deposit."
  }

  dimension: months_refunded {
    type: number
    sql: ${TABLE}."MONTHS_REFUNDED" ;;
    description: "Months refuneded for a deposit refund."
  }

  dimension: organisation_type {
    type: string
    sql: ${TABLE}."ORGANISATION_TYPE" ;;
    description: "Agreed work schedule."
  }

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

  dimension_group: refund_created {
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
    sql: CAST(${TABLE}."REFUND_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: refund_hourly_report_id {
    type: number
    sql: ${TABLE}."REFUND_HOURLY_REPORT_ID" ;;
  }

  dimension_group: refunded {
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
    sql: CAST(${TABLE}."REFUNDED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: salary {
    type: number
    sql: ${TABLE}."SALARY" ;;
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

  dimension: total_requirements {
    type: number
    sql: ${TABLE}."TOTAL_REQIUREMENTS" ;;
    description: "Total documents required."
  }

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

  measure: count {
    type: count
    drill_fields: [employee_legal_name, eor_name, employment_country]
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

  measure: median_quote_responded_time_minutes {
    type: median
    label: "In minutes"
    group_label: "Median time to quote responded"
    sql: case
            when ${quote_requested_time} is not null
            and ${quote_responded_time} is not null then datediff(minute, ${quote_requested_time}, ${quote_responded_time})
         END;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: median_quote_responded_time_hours {
    type: median
    label: "In hours"
    group_label: "Median time to quote responded"
    sql: case
            when ${quote_requested_time} is not null
            and ${quote_responded_time} is not null then datediff(hour, ${quote_requested_time}, ${quote_responded_time})
         END;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: median_time_quote_responded_to_deposit_paid_hours {
    type: median
    label: "In hours"
    group_label: "Median time from quote responded to deposit paid"
    sql: case
            when ${first_deposit_paid_at_time} is not null
            and ${quote_responded_time} is not null then datediff(hour, ${quote_responded_time}, ${first_deposit_paid_at_time})
         END;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: median_time_quote_responded_to_deposit_paid_days {
    type: median
    label: "In days"
    group_label: "Median time from quote responded to deposit paid"
    sql: case
            when ${first_deposit_paid_at_time} is not null
            and ${quote_responded_time} is not null then datediff(day, ${quote_responded_time}, ${first_deposit_paid_at_time})
         END;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: median_time_contract_sent_to_signed_by_employee_minute {
    type: median
    label: "In minutes"
    group_label: "Median time between contract sent and signed by employee"
    sql: case
            when ${sent_to_employee_time} is not null
            and ${contract.contractor_signed_time} is not null
            and ${sent_to_employee_time} <= ${contract.contractor_signed_time} then datediff(minute, ${sent_to_employee_time}, ${contract.contractor_signed_time})
        END;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: median_time_contract_sent_to_signed_by_employee_hour {
    type: median
    label: "In hours"
    group_label: "Median time between contract sent and signed by employee"
    sql: case
            when ${sent_to_employee_time} is not null
            and ${contract.contractor_signed_time} is not null
            and ${sent_to_employee_time} <= ${contract.contractor_signed_time} then datediff(hour, ${sent_to_employee_time}, ${contract.contractor_signed_time})
        END;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: median_time_contract_sent_to_signed_by_client_minute {
    type: median
    label: "In minutes"
    group_label: "Median time between contract sent and signed by client"
    sql: case
            when ${sent_to_client_time} is not null
            and ${contract.client_signed_time} is not null
            and ${sent_to_client_time} <= ${contract.client_signed_time} then datediff(minute, ${sent_to_client_time}, ${contract.client_signed_time})
        END;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
  }

  measure: median_time_contract_sent_to_signed_by_client_hour {
    type: median
    label: "In hours"
    group_label: "Median time between contract sent and signed by client"
    sql: case
            when ${sent_to_client_time} is not null
            and ${contract.client_signed_time} is not null
            and ${sent_to_client_time} <= ${contract.client_signed_time} then datediff(hour, ${sent_to_client_time}, ${contract.client_signed_time})
        END;;
    drill_fields: [employee_legal_name, eor_name, employment_country]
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

# select
#           ec."EOR_CONTRACT_ID" AS "Employee ID",
#           ec."EMPLOYEE_EMAIL" AS "Email",
#           split_part(ec."EMPLOYEE_LEGAL_NAME", ' ', 1)  AS "First Name",
#           reverse(split_part(reverse(ec."EMPLOYEE_LEGAL_NAME"), ' ', 1)) AS "Last Name",
#           '' as "Gender",
#           '' as "Birth Date",
#           '' as "Working Province",
#           wcoun."NAME" as "Working Country",
#           '' as "Residential Country",
#           '' as "Residential Province",
#           '' as "Residential City",
#           ec."EMPLOYEE_ADDRESS" as "Residential Address 1",
#           '' as "Residential Postal Code",
#           (TO_CHAR(TO_DATE(CAST(ec."CONTRACT_EFFECTIVE_AT" AS TIMESTAMP_NTZ) ), 'YYYY-MM-DD')) as "First Hire Date",
#           case
#               when ec."CONTRACT_STATUS" in ('in_progress', 'processing_payment') then 'Active'
#               when ec."CONTRACT_STATUS" in ('completed', 'cancelled', 'user_cancelled') then 'Terminated'
#               else 'Inactive'
#             end as "Status",
#           ec."CONTRACT_COMPLETED_AT" as "Termination Date",
#           ec."SALARY" as "Base Remuneration (salary)",
#           hp."NAME" as "Benefit Class",
#           (TO_CHAR(TO_DATE(CAST(ec."CONTRACT_EFFECTIVE_AT" AS TIMESTAMP_NTZ) ), 'YYYY-MM-DD')) as "Benefit Effective Date",
#           ec."CONTRACT_COMPLETED_AT" as "Benefit End Date",
#           '' as "Salary Effective Date",
#           '' as "Inactive Date",
#           '' as "Rehire Date"

#       from
#         "DBT_EOR"."FACT_EOR_CONTRACTS" ec
#         left join "DBT_POSTGRES_RDS"."DIM_HEALTH_PLAN" hp
#           on ec."HEALTH_PLAN_ID" = hp."HEALTH_PLAN_ID"
#         left join "DBT"."DIM_COUNTRY" wcoun
#           on wcoun."ALPHA_2" = ec."EMPLOYMENT_COUNTRY"
#       where ec."HEALTH_PLAN_ID" is not null
# ;;
