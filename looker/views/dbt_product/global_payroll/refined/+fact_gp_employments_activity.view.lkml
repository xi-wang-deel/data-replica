include: "/looker/views/dbt_product/global_payroll/base/fact_gp_employments_activity.view.lkml"
view: +fact_gp_employments_activity {

  measure: count_active_contracts {
    type: count_distinct
    sql: ${contract_oid} ;;
    description: "count of gp contracts in the payroll cycle"
  }

  measure: count_active_entities {
    type: count_distinct
    sql: ${payroll_legal_entity_id} ;;
    description: "count of gp entities with at least one contract in the payroll cycle"
  }

  measure: count_active_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    description: "count of organizations with at least one gp contract in the payroll cycle"
  }

}
