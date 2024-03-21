connection: "snowflake_analytics"

include: "../views/dbt_deel_time_tracking/*.view.lkml"
include: "../views/dbt_contracts/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
include: "../views/dbt_postgres_rds/base/*.view.lkml"
include: "../views/dbt_postgres_rds/refined/*.view.lkml"

explore: time_tracking_shifts {
  label: "Time tracking contracts shifts"
  view_label: "Time tracking contracts shifts"

  join: contract {
    from: fact_contracts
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
