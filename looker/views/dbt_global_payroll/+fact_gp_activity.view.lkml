include: "/looker/views/dbt_global_payroll/fact_gp_activity.view.lkml"
view: +fact_gp_activity {

  measure: active_employee_count {
    type: count_distinct
    sql: ${TABLE}."CONTRACT_ID" ;;
    filters: [contract_type:"global_payroll"]
    drill_fields: [organization_id, organizations.company_name, global_payroll_entity_id, entities.country_code, contract_id]
  }

  measure: active_organization_count {
    type: count_distinct
    sql: ${TABLE}."ORGANIZATION_ID" ;;
    drill_fields: [organization_id, organizations.company_name, active_payroll_entity_count, active_employee_count]
  }

  measure: active_payroll_entity_count {
    type: count_distinct
    sql: ${TABLE}."GLOBAL_PAYROLL_ENTITY_ID" ;;
    drill_fields: [global_payroll_entity_id,entities.country_code, active_organization_count, active_employee_count]
  }

}
