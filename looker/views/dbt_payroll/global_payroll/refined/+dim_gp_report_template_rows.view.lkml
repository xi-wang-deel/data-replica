include: "/looker/views/dbt_payroll/global_payroll/base/dim_gp_report_template_rows.view.lkml"
view: +dim_gp_report_template_rows {

  measure: count_entities {
    description: "Number of entities with at least one template created"
    type: count_distinct
    sql: ${payroll_legal_entity_id} ;;
  }

  measure: count_entities_deleted {
    description: "Number of entities with at least one template deleted"
    type: count_distinct
    sql: ${payroll_legal_entity_id} ;;
    filters: [is_templated_deleted: "yes"]
  }

  measure: count_template_created {
    description: "Number of templates created"
    type: count_distinct
    sql: ${payroll_report_item_template_id} ;;
  }

  measure: count_template_deleted {
    description: "Number of templates deleted"
    type: count_distinct
    sql: ${payroll_report_item_template_id} ;;
    filters: [is_templated_deleted: "yes"]
  }


}
