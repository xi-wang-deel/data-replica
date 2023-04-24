include: "/looker/views/dbt_product/global_payroll/base/dim_gp_entities.view.lkml"
view: +dim_gp_entities {

  measure: count_entities {
    type: count_distinct
    sql: ${payroll_legal_entity_id} ;;
  }

  measure: count_active_entities {
    type: count_distinct
    sql: ${payroll_legal_entity_id} ;;
    filters: [is_payroll_entity_active: "yes"]
    description: "count of gp entities with at least one contract in the current payroll cycle"
  }

  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
  }

  measure: count_active_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_payroll_entity_active: "yes"]
    description: "count of organizations with at least one gp contract in the current payroll cycle"
  }

}
