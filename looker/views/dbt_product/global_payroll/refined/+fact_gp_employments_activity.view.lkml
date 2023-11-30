include: "/looker/views/dbt_product/global_payroll/base/fact_gp_employments_activity.view.lkml"
view: +fact_gp_employments_activity {

  measure: count_active_contracts {
    type: count_distinct
    sql: ${contract_oid} ;;
    description: "Count of active GP contracts"
  }

  measure: count_active_entities {
    type: count_distinct
    sql: ${payroll_legal_entity_id} ;;
    description: "Count of active GP entities. It includes entities running parallel payroll"
  }

  measure: count_active_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    description: "Count of active organization with at least one entity running Global Payroll"
  }

}
