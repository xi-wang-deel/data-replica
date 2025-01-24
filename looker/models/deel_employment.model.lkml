connection: "snowflake_analytics"

# Source schema includes

include: "/looker/views/_deprecated_views/data_internal/*/*dim_internal_employees.view.lkml"

include: "/looker/views/payroll/payroll/*/*payroll_packages.view.lkml"
include: "/looker/views/payroll/payroll/*/*dim_integration_steps_logs.view.lkml"
include: "/looker/views/payroll/payroll/*/*dim_deel_employment_employments.view.lkml"
include: "/looker/views/payroll/payroll/*/*dim_deel_employment_entities.view.lkml"
include: "/looker/views/payroll/payroll/*/*fact_payroll_cycles.view.lkml"

# Specific other schemas includes, order alphabetically

include: "/looker/views/contracts/eor/*/*dim_eor_contracts.view.lkml"
include: "/looker/views/contracts/eor/sow_and_amendments/*/*fact_eor_sow.view.lkml"

include: "/looker/views/core/*/*dim_contracts.view.lkml"
include: "/looker/views/core/*/*dim_legal_entity.view.lkml"
include: "/looker/views/core/*/*dim_organization.view.lkml"
include: "/looker/views/core/*/*dim_profile.view.lkml"

include: "/looker/views/deel_growth/salesforce/*/*customer_success_manager.view.lkml"

include: "/looker/views/deel_hr/time_off/*/*time_off_requests.view.lkml"


include: "/looker/views/platform/*/*fact_admin_tags.view.lkml"

include: "/looker/views/reporting/payroll/*/*rpt_payroll_cycle_quality_framework.view.lkml"



################
#---EXPLORES---#
################

explore: dim_deel_employment_employments {
  fields: [ALL_FIELDS*, -dim_eor_contracts.holidays_per_ea]
  label: "Global Employment Base"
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
    from: dim_contracts
    view_label: "Contracts"
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_deel_employment_employments.contract_oid} = ${contract.contract_oid} ;;
  }

  join: dim_eor_contracts {
    view_label: "EOR Contracts Consolidated"
    type: left_outer
    relationship: one_to_one
    sql_on: ${contract.contract_id} = ${dim_eor_contracts.contract_id} ;;
  }

  join: eor_sow {
    from: fact_eor_sow
    type: left_outer
    sql_on: ${dim_eor_contracts.eor_contract_id} = ${eor_sow.eor_contract_id} ;;
    relationship: one_to_many
  }

  join: time_off_requests {
    from: time_off_requests
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_eor_contracts.employee_profile_id} = ${time_off_requests.requestor_profile_id} or ${contract.worker_profile_id} = ${time_off_requests.requestor_profile_id};;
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

  join: fact_admin_tags {
    view_label: "Organization Tag"
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_organization.organization_id} = ${fact_admin_tags.organization_id}  ;;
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
