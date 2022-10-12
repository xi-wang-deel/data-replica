connection: "snowflake_analytics"

include: "../views/dbt_global_payroll/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"

explore: global_payroll_activity {
  from: fact_gp_activity
  join: contracts {
    from: fact_contracts
    type: left_outer
    relationship: many_to_one
    sql_on: ${global_payroll_activity.contract_id} = ${contracts.contract_id} ;;
  }

  join: organizations {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${global_payroll_activity.organization_id} = ${organizations.id} ;;
  }

  join: entities {
    from: dim_legal_entity
    type: left_outer
    relationship: many_to_one
    sql_on: ${global_payroll_activity.global_payroll_entity_id} = ${entities.legal_entity_id} ;;
  }
}
