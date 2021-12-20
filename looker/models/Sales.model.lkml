connection: "snowflake_analytics"

include: "../views/dbt_sales/*.view.lkml"
include: "../views/DBT_POSTGRES_RDS/*.view.lkml"
include: "../views/DBT/*.view.lkml"

explore: fact_organization_activity {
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
    sql_on: ${fact_organization_activity.account_owner_id} = ${account_owner.user_id} ;;
  }

  join: customer_success_manager {
    from: customer_success_manager
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.csm_id} = ${customer_success_manager.user_id};;
  }

  join: organization_country {
    from:  dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.legal_entity_country_code} = ${organization_country.alpha_2} ;;
  }
}

explore: fact_opportunities {
  join: opportunity_owner {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_opportunities.opportunity_owner_id} = ${opportunity_owner.user_id} ;;
  }

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.account_id} = ${fact_opportunities.account_id} ;;
  }

  join: organization_country {
    from:  dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.legal_entity_country_code} = ${organization_country.alpha_2} ;;
  }

  join: lead_owner {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_opportunities.lead_owner_id} = ${lead_owner.user_id} ;;
  }

}
