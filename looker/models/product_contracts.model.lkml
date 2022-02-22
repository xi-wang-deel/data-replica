connection: "snowflake_analytics"

include: "../views/DBT_POSTGRES_RDS/*.view.lkml"
include: "../views/DBT/*.view.lkml"
include: "../views/DBT_AGGREGATION/*.view.lkml"
include: "../views/DBT_EOR/*.view.lkml"
include: "../views/dbt_sales/*.view.lkml"

explore: fact_contracts {
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${fact_contracts.organization_id} ;;
  }

  join: account_owner {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_contracts.owner_id} = ${account_owner.user_id} ;;
  }

  join: client {
    from:  dim_client
    type: left_outer
    relationship: many_to_one
    sql_on: ${client.id} = ${fact_contracts.client_profile_id} ;;
  }

  join: client_country {
    from:  dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${client.country_code} = ${client_country.alpha_2} ;;
  }

  join: contractor {
    from:  dim_contractor
    type: left_outer
    relationship: many_to_one
    sql_on: ${contractor.id} = ${fact_contracts.contractor_profile_id} ;;
  }

  join: contractor_country {
    from:  dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${contractor.country} = ${contractor_country.alpha_2} ;;
  }

  join: client_activity {
    from: client_activity
    relationship: many_to_one
    sql_on: ${client_activity.client_id} = ${client.id} ;;
  }

  join: fact_draft_contracts{
    view_label: "Integrations Draft Contracts"
    type: full_outer
    relationship: one_to_one
    sql_on: ${fact_contracts.contract_id} = ${fact_draft_contracts.contract_id} ;;
  }


}
