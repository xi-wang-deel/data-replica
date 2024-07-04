connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_machine_learning/*.view.lkml"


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

# Fincrime transaction monitoring
explore: fincrime_transaction_monitoring_payments {}
explore: fincrime_transaction_monitoring_withdrawals {}

explore: adverse_media_articles {}

explore: client_scoring {}

# Transaction Monitoring review dash
explore: workbench_transaction_monitoring_rules_hit {}
