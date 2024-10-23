connection: "snowflake_analytics"

# Source schema includes

include: "../views/dbt_deel_time_tracking/*.view.lkml"

# Specific other schemas includes, order alphabetically

include: "../views/dbt_contracts/*/*dim_contracts.view.lkml"

include: "../views/dbt_postgres_rds/dim_organization.view.lkml"
include: "../views/dbt_postgres_rds/dim_user.view.lkml"

################
#---EXPLORES---#
################

explore: time_tracking_shifts {
  label: "Time tracking contracts shifts"
  view_label: "Time tracking contracts shifts"

  join: contract {
    from: dim_contracts
    type: left_outer
    relationship: many_to_one
    sql_on: ${time_tracking_shifts.contract_id} = ${contract.contract_id} ;;
  }

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: one_to_one
    sql_on: ${contract.organization_id} =  ${organization.organization_id}  ;;
  }
  }
