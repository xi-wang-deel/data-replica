connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_okrs/*.view.lkml"
include: "../views/dbt_payments/*.view.lkml"
include: "../views/dbt_public_relations/*.view.lkml"
include: "../views/dbt_sales/*.view.lkml"

################
#---EXPLORES---#
################

explore: child_invoices {
  from: fact_invoices
  sql_always_where: ${status} = 'paid' and ${team_id} is not null and ${is_parent_invoice} = false;;
  label: "Public Relations Orgs and Employees"
  join: team {
    from: dim_team
    type: left_outer
    relationship: many_to_one
    sql_on: ${child_invoices.team_id} = ${team.team_id} ;;
  }

  join: fact_contracts {
    type: left_outer
    relationship: many_to_one
    sql_on: ${child_invoices.contract_id} = ${fact_contracts.contract_id};;
  }

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${team.organization_id} = ${organization.id} ;;
  }

  join: organization_country {
    from:  dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.legal_entity_country_code} = ${organization_country.alpha_2} ;;
  }

  join: account_owner {
    from: dim_salesforce_user
    type: full_outer
    relationship: many_to_one
    sql_on: ${organization.owner_id} = ${account_owner.user_id} ;;
  }

  join: customer_success_manager {
    from: customer_success_manager
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.csm_id} = ${customer_success_manager.user_id};;
  }

  join: client {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${child_invoices.client_profile_id} = ${client.profile_id} ;;
  }

  join: contractor {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${child_invoices.contractor_profile_id} = ${contractor.profile_id} ;;
  }

  join: contractor_country {
    from:  dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${contractor.country} = ${contractor_country.alpha_2} ;;
  }

}

explore: fact_withdrawal {
  sql_always_where: ${status} = 'paid' and ${paid_raw} is not null ;;
  label: "Public Relations Withdrawals"
  join: fact_contracts {
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_withdrawal.withdrawer_profile_id} = ${fact_contracts.contractor_profile_id}
    AND ${fact_contracts.is_latest_contract_for_contractor} = true;;
  }

  join: contractor {
    from: dim_profile
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_contracts.contractor_profile_id} = ${contractor.profile_id} ;;
  }

  join: contractor_country {
    from:  dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${contractor.country} = ${contractor_country.alpha_2} ;;
  }

  join: team {
    from: dim_team
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_contracts.team_id} = ${team.team_id} ;;
  }

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${team.organization_id} = ${organization.id} ;;
  }

  join: organization_country {
    from:  dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.legal_entity_country_code} = ${organization_country.alpha_2} ;;
  }
}

explore: global_hiring_statistics{
  join: country {
    from: dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${global_hiring_statistics.country} = ${country.alpha_2} ;;
  }
  join: hiring_country {
    from: dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${global_hiring_statistics.hiring_country} = ${hiring_country.alpha_2} ;;
  }
}
