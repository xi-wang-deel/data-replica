connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_deel_employment/*.view.lkml"
include: "../views/dbt_eor/*.view.lkml"
include: "../views/dbt_global_payroll/*.view.lkml" ##to deprecate
include: "../views/dbt_product/global_payroll/*/*.view.lkml"
include: "../views/dbt_sales/*.view.lkml"

################
#---EXPLORES---#
################

explore: dim_deel_employment_employments {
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

  join: fact_deel_employment_payroll_cycles {
    type: left_outer
    relationship: one_to_many
    sql_on:${dim_deel_employment_entities.payroll_legal_entity_id} = ${fact_deel_employment_payroll_cycles.payroll_legal_entity_id} ;;
  }

  join: fact_contracts {
    view_label: "Contracts"
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_deel_employment_employments.contract_oid} = ${fact_contracts.contract_oid} ;;
  }

  join: dim_legal_entity {
    view_label: "Entity"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_contracts.client_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

  join: dim_integration_steps_logs {
    view_label: "Integration Steps Logs"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_contracts.contract_oid} = ${dim_integration_steps_logs.contract_oid} ;;
  }
}

explore: dim_internal_employees {}
