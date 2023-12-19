connection: "snowflake_analytics"

include: "/looker/views/dbt/elijah_churn_retention_experiments/elijah_churn_and_retention.view.lkml"
include: "/looker/views/dbt/elijah_churn_retention_experiments/+elijah_churn_and_retention.view.lkml"
include: "/looker/views/dbt_postgres_rds/*.view.lkml"
include: "../views/dbt_sales/*.view.lkml"
include: "../views/dbt_success/*.view.lkml"
include: "../views/dbt_success/*/*.view.lkml"
include: "../views/dbt_product/integrations/*/*.view.lkml"
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_core/base/*.view.lkml"
include: "../views/dbt_core/refined/*.view.lkml"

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

### replace any reference to order_items by the explore of your choosing
### We're assuming here that the explore we we want to leverage in the PoP is order_items.

explore: fact_organization_daily {
  description: "This explore contains organization level metrics at the granularity of organization / day. We join to Organization and User level metadata."
  sql_always_where:
    1=1
    {% if fact_organization_daily.current_vs_previous_period_advanced._in_query %}and ${fact_organization_daily.current_vs_previous_period_advanced} is not null{% endif %}
    {% if parameters.apply_to_date_filter_advanced._is_filtered %}and ${fact_organization_daily.is_to_date_advanced}{% endif %}
  ;;
  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_organization_daily.organization_id} = to_char(${dim_organization.organization_id}) ;;
  }
  join: dim_salesforce_user {
    view_label: "Account Owner"
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_organization.owner_id} = ${dim_salesforce_user.user_id} ;;
  }
  join: dim_salesforce_user_csm {
    from: dim_salesforce_user
    view_label: "Customer Success Manager"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_organization.csm_id} = ${dim_salesforce_user_csm.user_id} ;;
  }
  join: parameters {}
}


explore: fact_organization_monthly {
  description: ""
  join: fact_organization_daily {
    view_label: "Fact Organization Daily"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_organization_monthly.organization_id} = ${fact_organization_daily.organization_id}
    and ${fact_organization_monthly.business_unit} = ${fact_organization_daily.business_unit}
    and ${fact_organization_monthly.date_month} = ${fact_organization_daily.date_month};;
  }
  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_organization_monthly.organization_id} = to_char(${dim_organization.organization_id}) ;;
  }
  join: dim_salesforce_user {
    view_label: "Account Owner"
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_organization.owner_id} = ${dim_salesforce_user.user_id} ;;
  }
  join: dim_salesforce_user_csm {
    from: dim_salesforce_user
    view_label: "Customer Success Manager"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_organization.csm_id} = ${dim_salesforce_user_csm.user_id} ;;
  }
  join: parameters {}
}

named_value_format: currency_value_format {
  value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
}
named_value_format: currency_value_format_2dec {
  value_format: "$0"
}
