connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_eor/*/*.view.lkml"
include: "../views/dbt_eor/*.view.lkml"
include: "../views/dbt_payroll/*/*/*.view.lkml"
include: "../views/dbt_postgres_rds/dim_team.view.lkml"
include: "../views/dbt_deel_employment/*.view.lkml"
include: "../views/dbt_deel_payroll_qa/*/*.view.lkml"
include: "../views/dbt_contracts/*.view.lkml"
include: "../views/dbt_product/*.view.lkml"
include: "../views/dbt_sales/*.view.lkml"
include: "../views/dbt_simplesat/*/*.view.lkml"
include: "../views/reporting/*.view.lkml"


################
#---GLOBAL PAYROLL EXPLORES---#
################

explore: dim_gp_employments {
  label: "Global Payroll Base"
  view_label: "» Global Payroll Base"
  description: "This explore stores the current state of all global payroll employments at the level of employment granularity"

  join: fact_gp_payroll_cycles {
    view_label: "Global Payroll Cycles"
    type: left_outer
    relationship: one_to_many
    sql_on:${dim_gp_entities.payroll_legal_entity_id} = ${fact_gp_payroll_cycles.payroll_legal_entity_id} ;;
  }

  join: dim_gp_entities {
    view_label: "Global Payroll Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_gp_employments.payroll_legal_entity_id} = ${dim_gp_entities.payroll_legal_entity_id} ;;
  }

  join: fact_gp_organization {
    view_label: "Global Payroll Organzations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_gp_organization.organization_id} = ${dim_gp_entities.organization_id} ;;
  }

  join: dim_organization {
    view_label: "Global Payroll Organzations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_gp_organization.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: dim_profile {
    view_label: "Profiles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_profile.profile_id} = ${dim_gp_employments.contractor_profile_id} ;;
  }

  join: customer_success_manager {
    from: customer_success_manager
    view_label: "Customer Success Manager"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_organization.csm_id} = ${customer_success_manager.user_id} ;;
  }

  join: dim_country {
    view_label: "Go-Live Status by Country"
    type: full_outer
    relationship: many_to_one
    sql_on: ${dim_country.alpha_2} = ${dim_gp_entities.country_code} ;;
    fields: [dim_country.country, dim_country.count]
  }

  join: simplesat_hrx_nps_surveys {
    from: simplesat_hrx_nps_surveys
    view_label: "Customer NPS Surveys"
    type: left_outer
    sql_on: ${simplesat_hrx_nps_surveys.customer_email} = ${dim_profile.email} ;;
    relationship: many_to_one
  }

  join: dim_gp_smoke_test_logs {
    view_label: "Global Payroll Smoke Test Logs"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_gp_employments.contract_oid} = ${dim_gp_smoke_test_logs.contract_oid} ;;
  }

  join: fact_hris_termination_details {
    view_label: "Global Payroll Terminations"
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_hris_termination_details.contract_id} = ${dim_gp_employments.gp_contract_id} ;;
    sql_where:  ${fact_hris_termination_details.type} = 'GLOBAL_PAYROLL' ;;
  }

}

explore: fact_gp_employments_activity {
  label: "Global Payroll Employments Activity"
  view_label: "» Global Payroll Employments Activity"
  description: "This explore contains data on active global payroll contracts at a daily granularity, including dimensions such as organizations, entities, profiles, MSA files, payroll cycles, and payslips."
  join: dim_gp_employments {
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_gp_employments_activity.contract_oid} = ${dim_gp_employments.contract_oid} ;;
  }

  join: dim_gp_entities {
    view_label: "GP Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_gp_employments_activity.payroll_legal_entity_id} = ${dim_gp_entities.payroll_legal_entity_id} ;;
  }

  join: dim_organization {
    view_label: "Organizations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_gp_employments_activity.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: payslips {
    view_label: "Payslips of Active Contracts"
    from: fact_payslips
    type: left_outer
    sql_on: ${fact_gp_employments_activity.gp_contract_id} = ${payslips.global_payroll_contract_id} ;;
    relationship: many_to_many
  }

  join: dim_public_files {
    view_label: "GP MSAs"
    from: dim_public_files
    type: left_outer
    sql_on: ${fact_gp_employments_activity.organization_id} = ${dim_public_files.organization_id} and ${dim_public_files.public_file_key} like '%_msa.pdf%';;
    relationship: many_to_many
  }

  join: dim_profile {
    view_label: "Employee Profile Information"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_gp_employments.contractor_profile_id} = ${dim_profile.profile_id} ;;
  }

  join: fact_gp_payroll_cycles {
    view_label: "GP Payroll Cycles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_gp_payroll_cycles.payroll_event_id} = ${fact_gp_employments_activity.payroll_event_id};;
  }
}

explore: fact_gp_offcycle_payroll_requests {
  label: "GP Offcycle Payroll Requests"
  view_label: "» GP Offcycle Payroll Requests"
  description: "This explore stores data on GP off-cycle payroll requests along with their related dimension data on contracts and entities"

  join: dim_deel_employment_employments {
    view_label: "Employments"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_gp_offcycle_payroll_requests.contract_oid} = ${dim_deel_employment_employments.contract_oid} ;;
  }

  join: dim_deel_employment_entities {
    view_label: "Payroll Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_gp_offcycle_payroll_requests.payroll_legal_entity_id} = ${dim_deel_employment_entities.payroll_legal_entity_id} ;;
  }
}

explore: dim_gp_expenses {
  label: "Global Payroll Expense Requests"
  view_label: "» Global Payroll Expense Requests"
  description: "This explore stores attribution data for GP expense requests along with related information on organizations, entities, and employees."

  join: dim_deel_employment_entities {
    view_label: "Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_deel_employment_entities.payroll_legal_entity_id} = ${dim_gp_expenses.client_legal_entity_id} ;;
  }

  join: dim_deel_employment_employments {
    view_label: "GP Employments"
    type: full_outer
    relationship: many_to_one
    sql_on: ${dim_deel_employment_employments.contract_oid} = ${dim_gp_expenses.contract_oid} ;;
    sql_where: ${dim_deel_employment_employments.gp_contract_id} is not null ;;
  }

  join: dim_organization {
    view_label: "Organizations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_organization.organization_id} = ${dim_deel_employment_employments.organization_id} ;;
  }
}

explore: fact_gp_payroll_cycles {
  label: "GP Payroll Cycles"
  view_label: "» GP Payroll Cycles"
  description: "Payroll event level table storing expected dates and actual dates of each payroll cycle for all experience types, along with their related data on G2N , entities and organization"

  join: payroll_packages {
    view_label: "Payroll Packages"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_gp_payroll_cycles.payroll_event_id} = ${payroll_packages.payroll_event_external_id} ;;
  }

  join: gross_to_net_payroll_reports {
    view_label: "Deel G2N Reports"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_gp_payroll_cycles.payroll_event_id} = ${gross_to_net_payroll_reports.payroll_event_id} ;;
  }

  join: dim_gp_entities {
    view_label: "GP Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_gp_payroll_cycles.payroll_legal_entity_id} = ${dim_gp_entities.payroll_legal_entity_id} ;;
  }

  join: dim_organization {
    view_label: "Organizations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_gp_entities.organization_id} = ${dim_organization.organization_id} ;;
    fields: [dim_organization.company_name]
  }

  join: dim_gp_client_input_files {
    view_label: "GP Client Upload Files"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_gp_payroll_cycles.payroll_event_id} = ${dim_gp_client_input_files.payroll_event_external_id} ;;
  }

}

explore: dim_gp_countries {
  label: "GP Country Metrics"
  view_label: "» GP Country Metrics"
  description: "Country level dimension data for Global Payroll"

  join: dim_gp_entities {
    view_label: "GP Entities"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_gp_entities.country_code} = ${dim_gp_countries.alpha_2};;
  }
}

explore: dim_gp_general_ledger {
  label: "GP General Ledger"
  view_label: "» GP General Ledger"
  description: "Explorer to deep dive in GP GL templates created and published by entities"

  join: dim_gp_entities {
    view_label: "GP Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_gp_general_ledger.payroll_legal_entity_id} = ${dim_gp_entities.payroll_legal_entity_id} ;;
  }

  join: dim_organization {
    view_label: "Organizations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_gp_entities.organization_id} = ${dim_organization.organization_id} ;;
  }
}

explore: gp_zendesk_tickets_per_gp_contract_in_onboarding {
  label: "GP Zendesk Ticket Inbound"
  description: "Global Payroll tickets created per contracts in onboarding by month"
}

explore: rpt_payroll_gp_scorecard {
  label: "Global Payroll Executive Scorecard"
  description: "Executive Scorecard for Global Payroll, featuring key business metrics tracked on a monthly basis"

}
