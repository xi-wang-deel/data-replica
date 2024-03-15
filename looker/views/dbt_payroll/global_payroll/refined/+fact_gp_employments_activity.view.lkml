include: "/looker/views/dbt_payroll/global_payroll/base/fact_gp_employments_activity.view.lkml"
view: +fact_gp_employments_activity {

  measure: count_active_contracts {
    type: count_distinct
    sql: ${contract_oid} ;;
    drill_fields: [contract_oid, dim_gp_employments.name, payroll_legal_entity_id, dim_gp_entities.legal_entity_name, dim_gp_employments.admin_link_to_contract]
    description: "Count of active GP contracts"
  }

  measure: count_active_entities {
    type: count_distinct
    sql: ${payroll_legal_entity_id} ;;
    drill_fields: [payroll_legal_entity_id, dim_gp_entities.legal_entity_name]
    description: "Count of active GP entities. It includes entities running parallel payroll"
  }

  measure: count_active_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    description: "Count of active organization with at least one entity running Global Payroll"
  }

}
