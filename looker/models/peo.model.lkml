connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt_deel_peo/base/peo_contracts.view.lkml"
include: "../views/dbt_deel_peo/refined/+peo_contracts.view.lkml"

# Specific includes
include: "../views/dbt_postgres_rds/fact_contracts.view.lkml"
include: "../views/dbt_postgres_rds/dim_organization.view.lkml"
include: "../views/dbt_emails/fact_emails.view.lkml"
include: "../views/dbt_deel_peo/base/peo_benefit_groups.view.lkml"
include: "../views/dbt_deel_peo/base/peo_organization_applications.view.lkml"
include: "../views/dbt_marketing/salesforce_accounts.view.lkml"
include: "../views/dbt_marketing/salesforce_opportunities.view.lkml"


################
#---EXPLORES---#
################

explore: peo_contracts {
  view_label: "» PEO contracts"

  join: dim_organization {
    from: dim_organization
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${peo_contracts.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: fact_contracts {
    from: fact_contracts
    view_label: "Contract"
    type: left_outer
    relationship: one_to_one
    sql_on: ${peo_contracts.deel_contract_id} = ${fact_contracts.contract_id} ;;
  }

  join: fact_emails {
    from: fact_emails
    view_label: "Emails"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_emails.email_address} = ${peo_contracts.employee_email} ;;
  }

  join: peo_benefit_groups {
    from: peo_benefit_groups
    view_label: "PEO Benefit Groups"
    type: left_outer
    relationship: many_to_many
    sql_on: ${peo_benefit_groups.peo_client_id} = ${peo_contracts.peo_client_id} ;;
  }

  join: peo_organization_applications {
    from: peo_organization_applications
    view_label: "PEO Organization Applications"
    type: left_outer
    relationship: many_to_one
    sql_on: ${peo_organization_applications.organization_id} = ${peo_contracts.organization_id} ;;
  }

  join: salesforce_accounts {
    from: salesforce_accounts
    fields: []
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_accounts.organization_id} = ${peo_contracts.organization_id} ;;
  }

  join: salesforce_opportunities {
    from: salesforce_opportunities
    fields: []
    type: left_outer
    relationship: one_to_many
    sql_on: ${salesforce_opportunities.account_id} = ${salesforce_accounts.account_id} ;;
  }
}
