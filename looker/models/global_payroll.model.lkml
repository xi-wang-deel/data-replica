connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_global_payroll/*.view.lkml" ##to deprecate
include: "../views/dbt_product/global_payroll/*/*.view.lkml"
include: "../views/dbt_sales/*.view.lkml"
include: "../views/dbt_eor/*.view.lkml"
include: "../views/dbt_product/core_payroll/base/*.view.lkml"

################
#---EXPLORES---#
################

## TO-DO: understand whether or not to deprecate
explore: fact_gp_activity {
  label: "Global Payroll Activity"
  view_label: "Global Payroll Activity"
  group_label: "Global Payroll Activity"
  join: contracts {
    from: fact_contracts
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_gp_activity.contract_id} = ${contracts.contract_id} ;;
  }

  join: dim_profile {
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_profile.profile_id} = ${fact_gp_activity.contractor_profile_id} ;;
  }

  join: organizations {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_gp_activity.organization_id} = ${organizations.id} ;;
  }

  join: entities {
    from: dim_legal_entity
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_gp_activity.global_payroll_entity_id} = ${entities.legal_entity_id} ;;
  }

  join: payslips {  # model fact_eor_payslips is EOR and GP. Refactoring and fixing nomenclature is WIP
    from: fact_payslips
    type: left_outer
    sql_on: ${fact_gp_activity.contract_id} = ${payslips.global_payroll_contract_id} ;;
    relationship: one_to_many
  }
}

explore: dim_gp_employments {
  label: "Global Payroll Base"
  join: fact_gp_payroll_cycles {
    type: left_outer
    relationship: one_to_many
    sql_on:${dim_gp_entities.payroll_legal_entity_id} = ${fact_gp_payroll_cycles.payroll_legal_entity_id} ;;
  }

  join: dim_gp_entities {
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_gp_employments.payroll_legal_entity_id} = ${dim_gp_entities.payroll_legal_entity_id} ;;
  }

  join: dim_organization {
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_gp_entities.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: dim_profile {
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_profile.profile_id} = ${dim_gp_employments.contractor_profile_id} ;;
  }

  join: customer_success_manager {
    from: customer_success_manager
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
}

explore: fact_gp_employments_activity {
  label: "Global Payroll Employments Activity"
  join: dim_gp_employments {
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_gp_employments_activity.contract_oid} = ${dim_gp_employments.contract_oid} ;;
  }
  join: dim_gp_entities {
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_gp_employments_activity.payroll_legal_entity_id} = ${dim_gp_entities.payroll_legal_entity_id} ;;
  }

  join: dim_organization {
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_gp_employments_activity.organization_id} = ${dim_organization.organization_id} ;;
  }
}

explore: fact_payslips {
  label: "GP Payslips"

  join: fact_eor_payslip_approvals {
    view_label: "Payslip Approvals"
    type: inner
    relationship: one_to_one
    sql_on: ${fact_payslips.payslip_id} = ${fact_eor_payslip_approvals.payslip_id} ;;
  }

  join: fact_contracts {
    view_label: "Contracts"
    type: inner
    relationship: many_to_one
    sql_on: ${fact_payslips.global_payroll_contract_id} = ${fact_contracts.contract_id} ;;
  }

  join: dim_legal_entity {
    view_label: "Entity"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_contracts.client_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

}
