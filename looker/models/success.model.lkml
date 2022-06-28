connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_sales/*.view.lkml"
include: "../views/dbt_success/*.view.lkml"

################
#---EXPLORES---#
################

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

explore: churn_and_retention_1mth{
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${churn_and_retention_1mth.organization_id} ;;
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

explore: churn_and_retention_2mth {
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${churn_and_retention_2mth.organization_id} ;;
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

  join: csm_subscription_stats{
    from:  csm_subscription_stats
    type: left_outer
    relationship: many_to_many
    sql_on:
      ${csm_subscription_stats.user_id} = ${customer_success_manager.user_id}
      and ${csm_subscription_stats.subscription_start_month} = ${churn_and_retention_2mth.subscription_start_month}
      and ${csm_subscription_stats.analysed_month_month} = ${churn_and_retention_2mth.analysed_month_month};;
  }

  join: vitally_churn_monthly {
    view_label: "Vitally Churn Monthly (In Review)"
    from:  vitally_churn_monthly
    type: left_outer
    relationship: one_to_one
    sql_on: ${churn_and_retention_2mth.organization_id} = ${vitally_churn_monthly.organization_id} and ${churn_and_retention_2mth.analysed_month_month} = ${vitally_churn_monthly.month_month} ;;
  }

}

explore: client_onboarding_and_feature_usage_funnel {}

explore: vitally_objects {
  view_label: "Vitally Objects (In Review)"
}

named_value_format: currency_value_format {
  value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  # strict_value_format: yes
}
