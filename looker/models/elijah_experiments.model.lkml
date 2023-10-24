connection: "snowflake_analytics"

include: "/looker/views/dbt/elijah_churn_retention_experiments/elijah_churn_and_retention.view.lkml"
include: "/looker/views/dbt/elijah_churn_retention_experiments/+elijah_churn_and_retention.view.lkml"
include: "/looker/views/dbt_postgres_rds/*.view.lkml"
include: "../views/dbt_sales/*.view.lkml"
include: "../views/dbt_success/*.view.lkml"
include: "../views/dbt_success/*/*.view.lkml"
include: "../views/dbt_product/integrations/*/*.view.lkml"
include: "../views/dbt/*.view.lkml"

# # Select the views that should be a part of this model,
# # and define the joins that connect them together.
#
explore: elijah_churn_and_retention {
  label: "Experimental Churn and Retention Model"
  join: dim_organization {
      view_label: "Organization"
      type: left_outer
      relationship: many_to_one
      sql_on: ${elijah_churn_and_retention.organization_id} = ${dim_organization.organization_id} ;;
  }
  join: account_owner {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_organization.owner_id} = ${account_owner.user_id} ;;
  }
  join: customer_success_manager {
    from: customer_success_manager
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_organization.csm_id} = ${customer_success_manager.user_id} ;;
  }
  join: org_country {
    from:  dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_organization.legal_entity_country_code} = ${org_country.alpha_2} ;;
  }
  join: dim_country {
    view_label:  "Contract Country"
    type: left_outer
    relationship: many_to_one
    sql_on: ${elijah_churn_and_retention.contract_country} = ${dim_country.alpha_2} ;;
  }
}
