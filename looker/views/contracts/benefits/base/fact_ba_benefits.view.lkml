view: fact_ba_benefits {
  sql_table_name:
    -- if dev -- dev_analytics.benefits.fact_ba_benefits
    -- if prod -- analytics.benefits.fact_ba_benefits
    ;;

  dimension: ba_contract_benefit_id {
    type: string
    sql: ${TABLE}."BA_CONTRACT_BENEFIT_ID" ;;
    primary_key: yes
    hidden: yes

  }
  # dimension_group: benefit_enrollment_window_ends {
  #   type: time
  #   timeframes: [raw, time, date, week, month, quarter, year]
  #   sql: CAST(${TABLE}."BENEFIT_ENROLLMENT_WINDOW_ENDS_AT" AS TIMESTAMP_NTZ) ;;
  # }
  # dimension_group: benefit_enrollment_window_starts {
  #   type: time
  #   timeframes: [raw, time, date, week, month, quarter, year]
  #   sql: CAST(${TABLE}."BENEFIT_ENROLLMENT_WINDOW_STARTS_AT" AS TIMESTAMP_NTZ) ;;
  # }
  dimension: benefit_type {
    description: "The type of benefit the provider offers e.g. Healthcare, Life Insurance, Meal Voucher, Meantal Health, Pension"
    type: string
    sql: ${TABLE}."BENEFIT_TYPE" ;;
    hidden: no
  }
  dimension: benefit_class {
    description: "Class of the benefit"
    type: string
    sql: ${TABLE}."BENEFIT_CLASS" ;;
  }
  dimension: client_contribution_type {
    type: string
    sql: ${TABLE}."CLIENT_CONTRIBUTION_TYPE" ;;
    description: "Contribution type selected by a client:
                  - FIXED_AMOUNT
                  - MATCH
                  - PERCENTAGE"
    hidden: no
  }
  dimension: client_contribution_value {
    type: number
    sql: ${TABLE}."CLIENT_CONTRIBUTION_VALUE" ;;
    description: "Contribution value of a client in local currency."
    hidden: no
  }
  # dimension: client_max_contribution {
  #   type: number
  #   sql: ${TABLE}."CLIENT_MAX_CONTRIBUTION" ;;
  # }
  # dimension: client_min_contribution {
  #   type: number
  #   sql: ${TABLE}."CLIENT_MIN_CONTRIBUTION" ;;
  # }
  dimension: client_period_contribution {
    type: number
    sql: ${TABLE}."CLIENT_PERIOD_CONTRIBUTION" ;;
  }
  # dimension: client_selected_plan_description {
  #   type: string
  #   sql: ${TABLE}."CLIENT_SELECTED_PLAN_DESCRIPTION" ;;
  # }
  dimension: client_selected_plan_id {
    type: string
    sql: ${TABLE}."CLIENT_SELECTED_PLAN_ID" ;;
  }
  dimension: client_selected_plan_name {
    type: string
    sql: ${TABLE}."CLIENT_SELECTED_PLAN_NAME" ;;
    description: "Name of the plan selected by a client (offered to a worker)."
    hidden: no
  }
  dimension: client_selected_plan_policy_number {
    type: string
    sql: ${TABLE}."CLIENT_SELECTED_PLAN_POLICY_NUMBER" ;;
  }
  # dimension: client_selected_provider_billing_period_rule {
  #   type: string
  #   sql: ${TABLE}."CLIENT_SELECTED_PROVIDER_BILLING_PERIOD_RULE" ;;
  # }
  # dimension: client_selected_provider_eligibility_rule {
  #   type: string
  #   sql: ${TABLE}."CLIENT_SELECTED_PROVIDER_ELIGIBILITY_RULE" ;;
  # }
  # dimension: client_selected_provider_eligibility_value {
  #   type: number
  #   sql: ${TABLE}."CLIENT_SELECTED_PROVIDER_ELIGIBILITY_VALUE" ;;
  # }
  dimension: client_selected_provider_id {
    type: string
    sql: ${TABLE}."CLIENT_SELECTED_PROVIDER_ID" ;;
  }
  dimension: client_selected_provider_name {
    description: "Name of the provider selected (offered) by a client."
    type: string
    sql: ${TABLE}."CLIENT_SELECTED_PROVIDER_NAME" ;;
    hidden: no
  }
  # dimension: client_selectedplan_price_period {
  #   type: string
  #   sql: ${TABLE}."CLIENT_SELECTEDPLAN_PRICE_PERIOD" ;;
  # }
  dimension: client_total_contribution {
    label: "Client Annual Contribution"
    type: number
    sql: ${TABLE}."CLIENT_TOTAL_CONTRIBUTION" ;;
  }
  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }
  dimension: contribution_period {
    type: string
    sql: ${TABLE}."CONTRIBUTION_PERIOD" ;;
  }
  dimension: cover_all {
    type: yesno
    sql: ${TABLE}."COVER_ALL" ;;
    description: "Client contribution covers an employee but also dependents"
  }
  dimension: cover_dependents {
    type: yesno
    sql: ${TABLE}."COVER_DEPENDENTS" ;;
    description: "Client contribution covers an employee but also dependents"
  }
  dimension_group: created {
    description: "When the client offered the benefit (this happens when the quote was requested) or the timestamp on the new benefit post an admin change"
    type: time
    timeframes: [time, date]
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension_group: deleted_at {
    type: time
    timeframes: [date]
    sql: CAST(${TABLE}."DELETED_AT" AS TIMESTAMP_NTZ) ;;
    description: "When the benefit was changed in admin, in a meaning that old version of a benefit record was deleted and replaced by the new version."
    hidden: no
  }
  dimension_group: eligibility_start {
    type: time
    timeframes: [date]
    sql: ${TABLE}.eligibility_start_date ;;
    description: "Start date of Benefit eligibility. Refers to the first day of the month following the contract's start date.
    If the contract's start date is already the first day of the month, then refers to that start date instead."
    hidden: no
  }
  dimension_group: eligibility_end {
    type: time
    timeframes: [date]
    sql: ${TABLE}.eligibility_end_date ;;
    description: "End date of Benefit eligibility. Refers to the last day of the month of the contract's end date."
  }
  dimension: dependents_coverage_cost {
    type: number
    sql: ${TABLE}."DEPENDENTS_COVERAGE_COST" ;;
  }
  dimension: does_allow_dependents {
    type: yesno
    sql: ${TABLE}."DOES_ALLOW_DEPENDENTS" ;;
  }
  # dimension: employee_age {
  #   type: number
  #   sql: ${TABLE}."EMPLOYEE_AGE" ;;
  # }
  dimension: employee_contribution_type {
    type: string
    sql: ${TABLE}."EMPLOYEE_CONTRIBUTION_TYPE" ;;
  }
  dimension: employee_contribution_value {
    label: "Employee Benefit Amount"
    type: number
    sql: ${TABLE}."EMPLOYEE_CONTRIBUTION_VALUE" ;;
  }
  dimension: employee_coverage_cost {
    type: number
    sql: ${TABLE}."EMPLOYEE_COVERAGE_COST" ;;
  }
  dimension: employee_gender {
    type: string
    sql: ${TABLE}."EMPLOYEE_GENDER" ;;
  }
  # dimension: employee_max_contribution {
  #   type: number
  #   sql: ${TABLE}."EMPLOYEE_MAX_CONTRIBUTION" ;;
  # }
  # dimension: employee_min_contribution {
  #   type: number
  #   sql: ${TABLE}."EMPLOYEE_MIN_CONTRIBUTION" ;;
  # }
  dimension: employee_period_contribution {
    type: number
    sql: ${TABLE}."EMPLOYEE_PERIOD_CONTRIBUTION" ;;
  }
  # dimension: employee_selected_plan_description {
  #   type: string
  #   sql: ${TABLE}."EMPLOYEE_SELECTED_PLAN_DESCRIPTION" ;;
  # }
  dimension: employee_selected_plan_id {
    type: string
    sql: ${TABLE}."EMPLOYEE_SELECTED_PLAN_ID" ;;
  }
  dimension: employee_selected_plan_name {
    type: string
    sql: ${TABLE}."EMPLOYEE_SELECTED_PLAN_NAME" ;;
    description: "Name of the plan selected by an employee (this is the correct plan name if employee is enrolled)."
    hidden: no
  }
  # dimension: employee_selected_plan_policy_number {
  #   type: string
  #   sql: ${TABLE}."EMPLOYEE_SELECTED_PLAN_POLICY_NUMBER" ;;
  # }
  dimension: employee_selected_provider_id {
    type: string
    sql: ${TABLE}."EMPLOYEE_SELECTED_PROVIDER_ID" ;;
  }
  dimension: employee_selected_provider_name {
    description: "Name of the provider plan the employee selected"
    type: string
    sql: ${TABLE}."EMPLOYEE_SELECTED_PROVIDER_NAME" ;;
  }
  dimension: employee_total_contribution {
    label: "Employee Annual Contribution"
    type: number
    sql: ${TABLE}."EMPLOYEE_TOTAL_CONTRIBUTION" ;;
  }
  dimension_group: end_at {
    group_label: "Provider Report Timestamps"
    description: "Either deleted_at of old benefit (when benefit is changed in admin) or timestamp when a contract is terminated or fixed contract ends. Otherwise null."
    type: time
    timeframes: [date]
    sql: CAST(${TABLE}."END_AT" AS TIMESTAMP_NTZ) ;;
    hidden: no
  }
  dimension_group: ended_or_opted_out_at {
    description: "End date of the benefit, including when the employee opted out of the benefit."
    type: time
    timeframes: [date]
    sql: CAST(${TABLE}."ENDED_OR_OPTED_OUT_AT" AS TIMESTAMP_NTZ) ;;
    hidden: no
  }
  dimension_group: opted_out_at {
    description: "Timestamp when the employee opted-out of the benefit."
    type: time
    timeframes: [date]
    sql: CAST(${TABLE}."OPTED_OUT_AT" AS TIMESTAMP_NTZ) ;;
    hidden: no
  }
  dimension_group: estimated_opted_out_at {
    description: "Last day of the previous month from opt-out date."
    type: time
    timeframes: [date]
    sql: CAST(${TABLE}."ESTIMATED_OPTED_OUT_AT" AS TIMESTAMP_NTZ) ;;
    hidden: no
  }
  dimension_group: ended_or_opted_out_at {
    description: "End date of the benefit, including when the employee opted out of the benefit."
    type: time
    timeframes: [date]
    sql: CAST(${TABLE}."ENDED_OR_OPTED_OUT_AT" AS TIMESTAMP_NTZ) ;;
    hidden: no
  }
  dimension_group: enrolled {
    type: time
    timeframes: [date]
    sql: CAST(${TABLE}."ENROLLED_AT" AS TIMESTAMP_NTZ) ;;
  }
  # dimension_group: first_billing {
  #   type: time
  #   label: "Benefit Billing Start"
  #   timeframes: [raw, time, date, week, month, quarter, year]
  #   sql: CAST(${TABLE}."FIRST_BILLING_AT" AS TIMESTAMP_NTZ) ;;
  # }
  dimension_group: coverage_start {
    type: time
    label: "Benefit Coverage Start"
    timeframes: [date]
    sql: CAST(${TABLE}.coverage_start_at AS TIMESTAMP_NTZ) ;;
    description: "The time when the employee benefit coverage started."
  }
  # dimension_group: billing_ended {
  #   type: time
  #   label: "Benefit Billing End"
  #   timeframes: [time, date, week, month]
  #   sql: CAST(${TABLE}.billing_ended_at AS TIMESTAMP_NTZ) ;;
  #   description: "The time when the employee benefit billing ended."
  # }
  dimension: has_admin_benefit_change {
    type: yesno
    sql: ${TABLE}."HAS_ADMIN_BENEFIT_CHANGE" ;;
    description: "Whether the contract have an admin benefit change. It means that benefit type or benefit name has changed at some point."
    hidden: no
  }
  dimension: has_employee_disability {
    type: yesno
    sql: ${TABLE}."HAS_EMPLOYEE_DISABILITY" ;;
  }
  dimension: is_admin_benefit_change_pre_contract_start_date {
    description: "Wether this benefit has been changed in admin change and it happened before the employee actual start date"
    type: yesno
    sql: ${TABLE}."IS_ADMIN_BENEFIT_CHANGE_PRE_CONTRACT_START_DATE" ;;
  }
  dimension: is_benefit_exception {
    type: yesno
    sql: ${TABLE}.is_benefit_exception ;;
    description: "Indicates if the benefit was offered by an org with discrimination on, i.e. an org that is not required to offer the same benefit to all employees."
  }
  # dimension: is_employee_tobacco_user {
  #   type: yesno
  #   sql: ${TABLE}."IS_EMPLOYEE_TOBACCO_USER" ;;
  # }
  # dimension: is_hsa_compatible {
  #   type: yesno
  #   sql: ${TABLE}."IS_HSA_COMPATIBLE" ;;
  # }
  # dimension: is_insurer_list_3_months {
  #   type: yesno
  #   sql: ${TABLE}.is_insurer_list_3_months ;;
  #   description: "Flag (T/F) - indicates if an employee benefits is currently active or was active in the last 3 months."
  # }
  dimension: is_insurer_list {
    type: yesno
    sql: ${TABLE}.is_insurer_list ;;
    description: "Flag (T/F) - indicates if an employee benefits is currently active."
  }
  dimension: provider_country {
    type: string
    sql: ${TABLE}."PROVIDER_COUNTRY" ;;
  }
  # dimension: provider_custom_status {
  #   type: string
  #   sql: ${TABLE}."PROVIDER_CUSTOM_STATUS" ;;
  # }
  # dimension: rejection_reason {
  #   type: string
  #   sql: ${TABLE}."REJECTION_REASON" ;;
  # }
  dimension_group: start_at {
    group_label: "Provider Report Timestamps"
    description: "Either actual start date for employee OR new offered Date (created_at) as a result of an admin benefit change"
    type: time
    timeframes: [date]
    sql: CAST(${TABLE}."START_AT" AS TIMESTAMP_NTZ) ;;
    hidden: no
  }
  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
    description: "One of following benefit statuses:
                    -AWAITING_CONTRACT_ACTIVATION
                    -AWAITING_ENROLLMENT
                    -ENROLLED
                    -EXPIRED
                    -NOT_ENROLLED
                    -OPTED_OUT"
    hidden: no
  }
  # dimension: is_client_selected_provider_administered_by_deel {
  #   type: yesno
  #   sql: ${TABLE}.is_client_selected_provider_administered_by_deel ;;
  #   description: "Flag indicates if provider is administered by Deel in BanAdmin."
  # }
  # dimension: is_employee_selected_provider_administered_by_deel {
  #   type: yesno
  #   sql: ${TABLE}.is_employee_selected_provider_administered_by_deel ;;
  #   description: "Flag indicates if provider is administered by Deel in BanAdmin."
  # }
  # dimension_group: updated {
  #   hidden: yes
  #   type: time
  #   timeframes: [raw, time, date, week, month, quarter, year]
  #   sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  # }
  # dimension: deel_se_configured_health {
  #   type:  string
  #   sql: case when ${client_selected_provider_name} ilike '%Soderberg & Partners%' then 'Yes' end ;;
  # }
  dimension: client_selected_provider_currency {
    type:  string
    sql: ${TABLE}.client_selected_provider_currency ;;
    description: "Plan cost currency configured for a provider selected by client."
  }
  dimension: employee_selected_provider_currency {
    type:  string
    sql: ${TABLE}.employee_selected_provider_currency ;;
    description: "Plan cost currency configured for a provider selected by employee."
  }
  dimension: total_annual_contribution {
    type:  number
    sql: ${TABLE}.total_annual_contribution ;;
    description: "Total annual contribution calculated as employee total contribution + client total contribution."
  }
  dimension: confirmed_end_date_dd_mm_yyyy {
    group_label: "dd-mm-yyyy"
    type: string
    sql: concat(split_part(${end_at_date}, '-', 3), '-', split_part(${end_at_date}, '-', 2), '-', split_part(${end_at_date}, '-', 1));;
    description: "End date of benefit in the form dd-mm-yyyy"
  }
  dimension: is_active_offering {
    type:  yesno
    sql: iff(${end_at_date} is null or ${end_at_date} >= current_date(), true, false) ;;
    description: "Flag (Y/N) that indicates if an employee has active offering (contract is not terminated or will terminate in the future)."
    hidden: no
  }
  measure: benefit_count {
    type: count
    drill_fields: [client_selected_plan_name, client_selected_provider_name, employee_selected_plan_name, employee_selected_provider_name]
  }
  measure: contract_count {
    type: count_distinct
    sql: ${contract_id} ;;
  }
}
