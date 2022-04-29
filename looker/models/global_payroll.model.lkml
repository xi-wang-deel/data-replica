connection: "snowflake_analytics"

include: "../views/dbt_global_payroll/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"

explore: global_payroll_activity {}

explore: contracts {
  from: fact_contracts
  sql_always_where: ${contracts.contract_type} = 'global_payroll' ;;
  join: legal_entity {
    from: dim_legal_entity
    type: left_outer
    relationship: many_to_one
    sql_on: ${legal_entity.legal_entity_id} = ${contracts.client_legal_entity_id} ;;
  }

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${legal_entity.organization_id} ;;
  }
}
