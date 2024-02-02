connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_deel_employment/*.view.lkml"
include: "../views/dbt_eor/*.view.lkml"
include: "../views/dbt_eor/*/*.view.lkml"
include: "../views/dbt_payroll/*/*/*.view.lkml"
include: "../views/dbt_payroll/payroll/base/*.view.lkml"
include: "../views/dbt_payroll/payroll/refined/*.view.lkml"
include: "../views/dbt_sales/*.view.lkml"
include: "../views/dbt_deel_hr/time_off_requests.view.lkml"
include: "../views/reporting/*.view.lkml"

################
#---EXPLORES---#
################

explore: dim_deel_employment_employments {
  label: "Global Employment Base"
  fields: [ALL_FIELDS*,
    -dim_eor_contracts.i9_deadline,
    -dim_eor_contracts.is_insurer_list_3_months,
    -dim_eor_contracts.confirmed_end_date_dd_mm_yyyy,
    -dim_eor_contracts.is_insurer_list,
    -dim_eor_contracts.payroll_lock_date_filter,
    -dim_eor_contracts.eor_mid_month_time,
    -dim_eor_contracts.eor_mid_month_date,
    -dim_eor_contracts.created_approved_in_payroll,
    -dim_eor_contracts.time_from_employee_signup_to_ea_countersigned_median,
    -dim_eor_contracts.holidays_per_ea
  ]
  join: dim_deel_employment_entities {
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_deel_employment_employments.payroll_legal_entity_id} = ${dim_deel_employment_entities.payroll_legal_entity_id} ;;
  }

  join: dim_organization {
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_deel_employment_entities.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: customer_success_manager {
    from: customer_success_manager
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_organization.csm_id} = ${customer_success_manager.user_id} ;;
  }

  join: fact_payroll_cycles {
    type: left_outer
    relationship: one_to_many
    sql_on:${dim_deel_employment_entities.payroll_legal_entity_id} = ${fact_payroll_cycles.payroll_legal_entity_id} ;;
  }

  join: payroll_packages {
    type: left_outer
    relationship: many_to_many
    sql_on: ${payroll_packages.payroll_event_external_id} = ${fact_payroll_cycles.payroll_event_id} ;;
  }

  join: dim_profile {
    from: dim_profile
    view_label: "Uploader Profile"
    relationship: many_to_many
    sql_on: ${payroll_packages.uploader_id} = ${dim_profile.profile_id} ;;
  }

  join: rpt_payroll_cycle_quality_framework  {
    view_label: "Payroll Cycle Quality Indicators - v0"
    type: left_outer
    relationship: one_to_one
    sql_on: ${rpt_payroll_cycle_quality_framework.payroll_event_id} = ${fact_payroll_cycles.payroll_event_id} ;;
  }

  join: contract {
    from: fact_contracts
    view_label: "Fact Contracts"
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_deel_employment_employments.contract_oid} = ${contract.contract_oid} ;;
  }

  join: fact_eor_contracts_base {
    view_label: "Fact EOR Contracts"
    type: left_outer
    relationship: one_to_one
    sql_on: ${contract.contract_id} = ${fact_eor_contracts_base.contract_id} ;;
  }

  join: dim_eor_contracts {
    view_label: "Dim EOR Contracts"
    type: left_outer
    relationship: one_to_one
    sql_on: ${contract.contract_id} = ${dim_eor_contracts.contract_id} ;;
  }

  join: eor {
    from: dim_eors
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_eor_contracts_base.eor_id} = ${eor.eor_id} ;;
  }

  join: eor_sow {
    from: fact_eor_sow
    type: left_outer
    sql_on: ${fact_eor_contracts_base.eor_contract_id} = ${eor_sow.eor_contract_id} ;;
    relationship: one_to_many
  }

  join: time_off_requests {
    from: time_off_requests
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_eor_contracts_base.employee_profile_id} = ${time_off_requests.requestor_profile_id} or ${contract.contractor_profile_id} = ${time_off_requests.requestor_profile_id};;
  }

  join: dim_legal_entity {
    view_label: "Entity"
    type: left_outer
    relationship: many_to_one
    sql_on: ${contract.client_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

  join: dim_integration_steps_logs {
    view_label: "Integration Steps Logs"
    type: left_outer
    relationship: one_to_one
    sql_on: ${contract.contract_oid} = ${dim_integration_steps_logs.contract_oid} ;;
  }
}

explore: dim_internal_employees {}

# VALUE FORMATS

named_value_format: duration_minutes {
  value_format: "0.0 \" min\""
}

named_value_format: duration_hours {
  value_format: "0.0 \" h\""
}

named_value_format: duration_days {
  value_format: "0.0 \" d\""
}
