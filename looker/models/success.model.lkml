connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_sales/*.view.lkml"
include: "../views/dbt_success/*.view.lkml"
include: "../views/dbt_success/*/*.view.lkml"
include: "../views/dbt_product/integrations/*/*.view.lkml"

################
#---EXPLORES---#
################

explore: churn_and_retention {
  label: "Churn and Retention - Deprecated"
  view_label: "Churn and Retention - Deprecated"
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
  label: "Churn and Retention Prod Level - Deprecated"
  view_label: "Churn and Retention Prod Level - Deprecated"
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
  label: "Churn and Retention 1mth - Deprecated"
  view_label: "Churn and Retention 1mth - Deprecated"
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
  label: "Churn and Retention 2mth - Deprecated"
  view_label: "Churn and Retention 2mth - Deprecated"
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
    view_label: "Churn and Retention 2mth"
    from:  csm_subscription_stats
    type: left_outer
    relationship: many_to_many
    sql_on:
      ${csm_subscription_stats.user_id} = ${customer_success_manager.user_id}
      and ${csm_subscription_stats.subscription_start_month} = ${churn_and_retention_2mth.subscription_start_month}
      and ${csm_subscription_stats.analysed_month_month} = ${churn_and_retention_2mth.analysed_month_month};;
  }

  join: parameters {view_label: "Parameters"}
  join: parameters_cs {view_label: "Parameters"}

  join: integrations_activity {
    from: fact_integrations_activity
    type: left_outer
    relationship: one_to_many
    sql_on: ${churn_and_retention_2mth.organization_id} = ${integrations_activity.organization_id}
      and date_trunc('month', ${churn_and_retention_2mth.analysed_month_raw})
        = dateadd(month, 1, date_trunc('month', ${integrations_activity.date_raw}));;
  }
}

explore: client_onboarding_and_feature_usage_funnel {}

explore: churn_contracts {
  label: "Churn and Retention"
  view_label: "Churn Metrics"
  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${churn_contracts.organization_id} = ${dim_organization.organization_id} ;;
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
}

# explore: churn_contracts {
#   label: "Churn - DO NOT USE"
#   view_label: "Churn Metrics"
#   join: churn_organizations {
#     view_label: "Churn Metrics"
#     from: churn_organizations
#     type: left_outer
#     relationship: many_to_one
#     sql_on: ${churn_contracts.organization_id} = ${churn_organizations.organization_id} and ${churn_contracts.analysed_month_date} = ${churn_organizations.analysed_month_date} ;;
#   }
#   join: churn_organizations_fixed {
#     view_label: "Churn Metrics"
#     type: left_outer
#     relationship: many_to_one
#     sql_on: ${churn_contracts.organization_id} = ${churn_organizations_fixed.organization_id} ;;
#   }
#   join: dim_organization {
#     view_label: "Organization"
#     type: left_outer
#     relationship: many_to_one
#     sql_on: ${churn_contracts.organization_id} = ${dim_organization.organization_id} ;;
#   }
#   join: parameters {view_label: "Parameters"}
#   join: parameters_cs {view_label: "Parameters"}
# }

explore: vitally_objects {
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${vitally_objects.organization_id} ;;
  }
  join: salesforce_users {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${vitally_objects.assignee_email} = ${salesforce_users.user_email} ;;
  }
}

explore: csat_typeform {
  label: "CSAT Typeform"
  view_label: "CSAT Typeform"
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${csat_typeform.organization_id} ;;
  }
  join: dim_salesforce_user {
    view_label: "Salesforce User (Manager Details)"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_salesforce_user.user_email} = ${csat_typeform.manager_email} ;;
  }
}

explore: pts_contracts {
  label: "PTS Contracts"
  view_label: "PTS Contracts"
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${pts_contracts.organization_id} ;;
  }
  join: salesforce_users {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.sf_onboarding_manager_id} = ${salesforce_users.user_id} ;;
  }
  join: org_country {
    from:  dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.legal_entity_country_code} = ${org_country.alpha_2} ;;
  }
}

explore: time_to_reply {
  join: salesforce_users {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${time_to_reply.email_address_clean} = ${salesforce_users.user_email} ;;
  }
}

named_value_format: currency_value_format {
  value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
}
named_value_format: currency_value_format_2dec {
    value_format: "$0"
  # strict_value_format: yes
}
