connection: "snowflake_analytics"

# Standard includes

# Specific includes, order alphabetically

include: "/looker/views/core/*/*dim_contracts.view.lkml"
include: "/looker/views/core/invoices/*/*fact_invoices.view.lkml"
include: "/looker/views/core/*/*dim_profile.view.lkml"
include: "/looker/views/core/*/*dim_team.view.lkml"
include: "/looker/views/core/*/*dim_organization.view.lkml"
include: "/looker/views/core/utilities/*/*dim_country.view.lkml"

include: "/looker/views/deel_growth/salesforce/*/*salesforce_users.view.lkml"
include: "/looker/views/deel_growth/salesforce/*/*customer_success_manager.view.lkml"

include: "/looker/views/fintech/payments/*/*payments.view.lkml"
include: "/looker/views/fintech/payments/*/*withdrawal_notifications.view.lkml"
include: "/looker/views/fintech/payments/*/*withdrawals.view.lkml"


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

  join: dim_contracts {
    type: left_outer
    relationship: many_to_one
    sql_on: ${child_invoices.contract_id} = ${dim_contracts.contract_id};;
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
    from: salesforce_users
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

explore: withdrawals {
  sql_always_where: ${status} = 'paid' and ${paid_raw} is not null ;;
  label: "Public Relations Withdrawals"
  join: dim_contracts {
    type: left_outer
    relationship: many_to_one
    sql_on: ${withdrawals.withdrawer_profile_id} = ${dim_contracts.worker_profile_id}
    AND ${dim_contracts.is_latest_contract_for_worker} = true;;
  }

  join: contractor {
    from: dim_profile
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_contracts.worker_profile_id} = ${contractor.profile_id} ;;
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
    sql_on: ${dim_contracts.team_id} = ${team.team_id} ;;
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

  join: payments {
    type: left_outer
    relationship: one_to_many
    sql_on: ${withdrawals.transaction_id} = ${payments.client_ref};;
  }

  join: withdrawal_notifications {
    from: withdrawal_notifications
    type: left_outer
    relationship: many_to_one
    sql_on: ${withdrawal_notifications.payment_id} = ${payments.payment_id};;
  }
}
