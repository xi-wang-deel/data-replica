connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_aml/*.view.lkml"

################
#---EXPLORES---#
################

explore: aml_rules {
  join: aml_rule_monitoring {
    type: left_outer
    relationship: many_to_one
    sql_on: ${aml_rule_monitoring.rule_id} = ${aml_rules.rule_id} ;;
  }
  join: profile {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${profile.profile_id} = ${aml_rules.profile_id} ;;
  }
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${profile.last_organization_id} = ${organization.organization_id} ;;
  }
}
