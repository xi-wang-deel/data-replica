connection: "snowflake_analytics"

include: "../views/DBT/*.view.lkml"
include: "../views/DBT_INTEGRATIONS/*.view.lkml"
include: "../views/dbt_sales/*.view.lkml"
include: "../views/DBT_INTEGRATIONS/*.view"
include: "../views/DBT_POSTGRES_RDS/*.view.lkml"
include: "../views/DBT_SUCCESS/*.view.lkml"


explore: integrations {
  label: "Integrations"
  join: fact_organization_activity {
    type: full_outer
    sql_on: ${fact_organization_activity.organization_id} = ${integrations.organization_id}
      and ${fact_organization_activity.activity_month} = ${integrations.day_month};;
    relationship: one_to_one
  }

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${fact_organization_activity.organization_id} ;;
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

  join: client_country {
    from:  dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.legal_entity_country_code} = ${client_country.alpha_2} ;;
  }

  join: churn_and_retention {
    from: churn_and_retention
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${churn_and_retention.organization_id} ;;
  }


  }
