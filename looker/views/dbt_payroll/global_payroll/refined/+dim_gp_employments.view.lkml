include: "/looker/views/dbt_payroll/global_payroll/base/dim_gp_employments.view.lkml"
view: +dim_gp_employments {

  measure: count_registered {
    type: count
    filters: [is_registered_by_icp: "yes"]
    drill_fields: [employment_drill_fields*]
  }

  measure: count_onboarded {
    type: count
    filters: [is_onboarded: "yes"]
    drill_fields: [employment_drill_fields*]
  }

  measure: count_late_onboardings {
    type: count
    filters: [is_late_onboarding: "yes"]
    drill_fields: [employment_drill_fields*]
  }

  measure: count_contracts {
    type: count_distinct
    sql: ${contract_oid} ;;
    drill_fields: [employment_drill_fields*]
  }

  measure: count_employee_profiles {
    type: count_distinct
    sql: ${contractor_profile_id} ;;
    drill_fields: [employment_drill_fields*]
  }

  measure: count_onboarded_via_integration {
    type: count_distinct
    sql: ${contract_oid} ;;
    filters: [was_created_via_integration: "yes"]
    drill_fields: [employment_drill_fields*]
  }

  measure: count_onboarded_manually_or_mass {
    type: count_distinct
    sql: ${contract_oid} ;;
    filters: [was_created_via_integration: "no"]
    drill_fields: [employment_drill_fields*]
  }

  measure: count_employees_without_compliance_docs {
    type: count_distinct
    sql: ${contract_oid} ;;
    filters: [has_compliance_docs: "false"]
    drill_fields: [employment_drill_fields*]
  }

  measure: count_employees_with_compliance_docs {
    type: count_distinct
    sql: ${contract_oid} ;;
    filters: [has_compliance_docs: "true"]
    drill_fields: [employment_drill_fields*]
  }

  measure: count_employees_without_bank_info {
    type: count_distinct
    sql: ${contract_oid} ;;
    filters: [has_bank_details: "false"]
    drill_fields: [employment_drill_fields*]
  }

  measure: count_employees_with_bank_info {
    type: count_distinct
    sql: ${contract_oid} ;;
    filters: [has_bank_details: "true"]
    drill_fields: [employment_drill_fields*]
  }

  measure: count_employees_without_additional_data {
    type: count_distinct
    sql: ${contract_oid} ;;
    filters: [has_additional_details: "false"]
    drill_fields: [employment_drill_fields*]
  }

  measure: count_employees_with_additional_data {
    type: count_distinct
    sql: ${contract_oid} ;;
    filters: [has_additional_details: "true"]
    drill_fields: [employment_drill_fields*]
  }

  measure: count_overdue_onboardings {
    type: count_distinct
    sql: ${contract_oid} ;;
    filters: [people_list_status: "onboarding_overdue"]
    drill_fields: [employment_drill_fields*]
  }

  measure: count_contracts_in_progress {
    type: count_distinct
    sql: ${contract_oid} ;;
    description: "Number of contracts in progress at this moment"
    filters: [contract_status: "in_progress"]
    drill_fields: [employment_drill_fields*]
  }

  measure: count_contracts_onboarding {
    type: count_distinct
    sql: ${contract_oid} ;;
    description: "Number of contracts onboarding at this moment"
    filters: [people_list_status: "onboarding"]
    drill_fields: [employment_drill_fields*]
  }

  measure: count_contracts_onboarded {
    type: count_distinct
    sql: ${contract_oid} ;;
    description: "Number of contracts in the onboarded status at this moment"
    filters: [people_list_status: "onboarded"]
    drill_fields: [employment_drill_fields*]
  }

  measure: count_active_contracts {
    label: "Count Active Contracts in People List"
    type: count_distinct
    sql: ${contract_oid} ;;
    filters: [people_list_status: "active"]
    description: "Count of contracts in an active status in People List. It is not the definition of Active GP Contract used in the official dashboards of GP teams"
    drill_fields: [employment_drill_fields*]
  }

  measure: count_contracts_pending_invite {
    type: count_distinct
    sql: ${contract_oid} ;;
    filters: [people_list_status: "pending_invite"]
    description: "Count of contracts pending invite"
    drill_fields: [employment_drill_fields*]
  }

  measure: count_employees_logged_in{
    type: count_distinct
    sql: ${employment_id};;
    filters: [dim_profile.has_logged_in: "yes"]
    description: "Count of distinct employee profile id's where employee has logged in"
    drill_fields: [employment_drill_fields*]
  }

  measure: count_employees_not_logged_in{
    type: count_distinct
    sql: ${employment_id};;
    filters: [dim_profile.has_logged_in: "no"]
    description: "Count of distinct employee profile id's where employee has NOT logged in"
    drill_fields: [employment_drill_fields*]
  }

  measure: count_onboardings_at_risk {
    type: count_distinct
    sql: ${contract_oid} ;;
    filters: [people_list_status: "onboarding_at_risk"]
    description: "Count of distinct contract ID's where employee is at risk of missing onboarding deadline"
    drill_fields: [employment_drill_fields*]
  }

  measure: count_onboardings_over_10_days {
    type: count_distinct
    sql: ${contract_oid} ;;
    filters: [days_to_onboard: ">10"]
    description: "Count of distinct contract ID's where employee days to onboard was > 10 days"
    drill_fields: [employment_drill_fields*]
  }

  measure: pct_contracts_in_progress {
    type: number
    value_format_name: percent_1
    sql: ${count_contracts_in_progress} / ${count_contracts} ;;
    description: "Percent of total employees that are in-progress"
    drill_fields: [employment_drill_fields*]
  }

  measure: pct_contracts_onboarding {
    type: number
    value_format_name: percent_1
    sql: ${count_contracts_onboarding} / ${count_contracts} ;;
    description: "Percent of total employees that are onboarding"
    drill_fields: [employment_drill_fields*]
  }

  measure: pct_contracts_onboarded {
    type: number
    value_format_name: percent_1
    sql: ${count_contracts_onboarded} / ${count_contracts} ;;
    description: "Percent of total employees that are in the onboarded status"
    drill_fields: [employment_drill_fields*]
  }

  measure: pct_employees_logged_in {
    type: number
    value_format_name: percent_1
    sql: ${count_employees_logged_in} / ${count_employee_profiles} ;;
    description: "Percent of total employee profiles that have logged in on Deel Platform"
    drill_fields: [employment_drill_fields*]
  }

  measure: pct_at_risk_missing_onboarding_due_date {
    type: number
    value_format_name: percent_1
    sql: ${count_onboardings_at_risk} / ${count_contracts_onboarding} ;;
    description: "Percent of employees in onboarding at risk of missing onboarding deadline."
    drill_fields: [employment_drill_fields*]
  }

  measure: pct_of_onboardings_overdue {
    type: number
    value_format_name: percent_1
    sql: ${count_overdue_onboardings} / ${count_contracts_onboarding} ;;
    description: "Percent of employees in onboarding that have missed the onboarding deadline."
    drill_fields: [employment_drill_fields*]
  }

  measure: avg_days_to_onboard {
    type: average
    value_format: "0.# \" days\""
    sql: ${days_to_onboard} ;;
    description: "Average Days to Onboard"
    drill_fields: [employment_drill_fields*]
  }

  measure: median_days_to_onboard {
    type: median
    value_format: "0.# \" days\""
    sql: ${days_to_onboard} ;;
    description: "Median Days to Onboard"
    drill_fields: [employment_drill_fields*]
  }

  measure: pct_onboardings_over_10_days {
    type: number
    value_format_name: percent_1
    sql: nullif(${count_onboardings_over_10_days},0) / ${count_onboarded} ;;
    description: "Percent of employees that took longer than 10 days to onboard"
    drill_fields: [employment_drill_fields*]
  }

  measure: avg_hours_to_onboard {
    type: average
    value_format_name: decimal_1
    sql: ${hours_to_onboard} ;;
    description: "Average Hours to Onboard"
    drill_fields: [employment_drill_fields*]
  }



}
