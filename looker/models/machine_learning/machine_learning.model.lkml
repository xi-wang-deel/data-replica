connection: "snowflake_analytics"

# Source schema includes

include: "/looker/views/machine_learning/*/*.view.lkml"

# Specific other schemas includes, order alphabetically

include: "/looker/views/core/utilities/*/*dim_country.view.lkml"
include: "/looker/views/core/*/*dim_organization.view.lkml"
include: "/looker/views/core/product_usage/base/dim_product_features.view.lkml"

include: "/looker/views/deel_growth/salesforce/*/*salesforce_users.view.lkml"



################
#---EXPLORES---#
################

# Fincrime duplicate profiles
explore: fincrime_duplicate_profiles {}

explore: fincrime_unique_pairs {
  view_name:  fincrime_duplicate_profiles
  sql_always_where: ${fincrime_duplicate_profiles.profile_id} > ${fincrime_duplicate_profiles.duplicate_id} ;;
}

# Fincrime risk scoring
explore: fincrime_monitoring_risk_scoring_signals {}
explore: fincrime_risk_scoring_contractor {}
explore: fincrime_risk_scoring_eor {}
explore: fincrime_risk_scoring_client {}
explore: fincrime_risk_scoring_organization {
  from: fincrime_risk_scoring_organization
  join: organization {
    from: dim_organization_name
    type: left_outer
    relationship: one_to_one
    sql_on: ${fincrime_risk_scoring_organization.organization_id} = ${organization.organization_id} ;;
  }
}
explore: fincrime_aml_risk_scoring_legal_entity {}
explore: fincrime_aml_risk_scoring_legal_entity_all {}

# Fincrime transaction monitoring
explore: fincrime_transaction_monitoring_payments {}
explore: fincrime_transaction_monitoring_withdrawals {}

# Transaction Monitoring review dash
explore: workbench_transaction_monitoring_rules_hit {}

# Product recommendations
explore: organization_product_recommendations {
  view_label: "» Organization Product Recommendations"

  join: dim_organization {
    from: dim_organization
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization_product_recommendations.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: salesforce_users {
    from: salesforce_users
    view_label: "Customer Success Manager"
    type: left_outer
    relationship: many_to_one
    fields: [salesforce_users.manager_name]
    sql_on: ${dim_organization.csm_id} = ${salesforce_users.user_id} ;;
  }

  join: dim_product_features {
    from: dim_product_features
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization_product_recommendations.product} = ${dim_product_features.feature_name} ;;
  }

  join: organization_country {
    from: dim_country
    type: left_outer
    sql_on: coalesce(${dim_organization.billing_country_code}, ${dim_organization.legal_entity_country_code}) = ${organization_country.alpha_2};;
    relationship: many_to_one
  }
}

# Product recommendations
explore: sales_product_recommendations {
  view_label: "» Sales Product Recommendations"

  join: dim_organization {
    from: dim_organization
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${sales_product_recommendations.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: salesforce_users {
    from: salesforce_users
    view_label: "Customer Success Manager"
    type: left_outer
    relationship: many_to_one
    fields: [salesforce_users.manager_name]
    sql_on: ${dim_organization.csm_id} = ${salesforce_users.user_id} ;;
  }

  join: dim_product_features {
    from: dim_product_features
    type: left_outer
    relationship: many_to_one
    sql_on: ${sales_product_recommendations.product} = ${dim_product_features.feature_name} ;;
  }

  join: organization_country {
    from: dim_country
    type: left_outer
    sql_on: coalesce(${dim_organization.billing_country_code}, ${dim_organization.legal_entity_country_code}) = ${organization_country.alpha_2};;
    relationship: many_to_one
  }
}

explore: prospects_product_recommendations {
  view_label: "» Prospects Product Recommendations"

  join: dim_country {
    from: dim_country
    view_label: "Org Country"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_country.alpha_2} = ${prospects_product_recommendations.country_code} ;;
  }
}

explore: product_complements {
  view_label: "» Product Complements"

  join: dim_product_features_product_1 {
    from: dim_product_features
    type: left_outer
    relationship: many_to_one
    sql_on: ${product_complements.product_1} = ${dim_product_features_product_1.feature_name} ;;
  }

  join: dim_product_features_product_2 {
    from: dim_product_features
    type: left_outer
    relationship: many_to_one
    sql_on: ${product_complements.product_2} = ${dim_product_features_product_2.feature_name} ;;
  }
}

explore: fincrime_sanctioned_logins {
  description: "This model displays sanctioned login activity for fincrime analysis"
  label: "Finance | Fincrime Sanctioned Logins"
  view_label: "» Finance Fincrime Sanctioned Logins"
}
