connection: "snowflake_analytics"

include: "../views/dbt_sales/*.view.lkml"
include: "../views/DBT_SUCCESS/*.view.lkml"
include: "../views/DBT_POSTGRES_RDS/*.view.lkml"
include: "../views/DBT/*.view.lkml"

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
    sql_on: ${organization.billing_country_code} = ${client_country.alpha_2} ;;
  }

  join: client {
    from:  dim_client
    type: left_outer
    relationship: many_to_one
    sql_on: ${client.id} = ${fact_contracts.client_profile_id} ;;
  }

  join: contractor {
    from:  dim_contractor
    type: left_outer
    relationship: many_to_one
    sql_on: ${contractor.id} = ${fact_contracts.contractor_profile_id} ;;
  }

}


explore: churn_and_retention {
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${churn_and_retention.organization_id} ;;
  }

  join: account_owner {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.owner_id} = ${account_owner.user_id} ;;
  }

  join: customer_success_manager {
    from: customer_success_manager
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.csm_id} = ${customer_success_manager.user_id} ;;
  }

  join: org_country {
    from:  dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.legal_entity_country_code} = ${org_country.alpha_2} ;;
  }
}

explore: churn_and_retention_org_level_arr_quarterly_view_for_bod {
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${churn_and_retention_org_level_arr_quarterly_view_for_bod.organization_id} ;;
  }

  join: account_owner {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.owner_id} = ${account_owner.user_id} ;;
  }

  join: customer_success_manager {
    from: customer_success_manager
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.csm_id} = ${customer_success_manager.user_id} ;;
  }

  join: org_country {
    from:  dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.legal_entity_country_code} = ${org_country.alpha_2} ;;
  }
}


explore: churn_and_retention_org_and_prod_level {
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${churn_and_retention_org_and_prod_level.organization_id} ;;
  }

  join: account_owner {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.owner_id} = ${account_owner.user_id} ;;
  }

  join: customer_success_manager {
    from: customer_success_manager
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.csm_id} = ${customer_success_manager.user_id} ;;
  }

  join: org_country {
    from:  dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.legal_entity_country_code} = ${org_country.alpha_2} ;;
  }
}
