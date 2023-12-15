include: "/looker/views/dbt_payroll/global_payroll/base/dim_gp_general_ledger.view.lkml"
view: +dim_gp_general_ledger {

  ############## CUSTOM DIMENSIONS ###################

  set: detail {
    fields: [
      payroll_legal_entity_id,
      payroll_package_external_id,
      consolidation_type, posting_date_type,
      file_generation_format,
      gp_gl_template_name]
  }

  ############## MEASURES ###################

  measure: count_template_published {
    type: count_distinct
    label: "Count of GP GL template published"
    description: "Number of GP GL templates that have been published. Published means the template is available for use in a GL and it is not deleted"
    sql: ${gp_gl_template_id} ;;
    filters: [template_deleted_at_date: "NULL"]
    drill_fields: [detail*]
  }

  measure: count_template_active {
    type: count_distinct
    label: "Count of GL template active"
    description: "Number of GL template presents in a GL report"
    sql: ${gp_gl_template_id} ;;
    filters: [report_created_at_date:"-NULL", template_deleted_at_date: "NULL"]
    drill_fields: [detail*]
  }

  measure: count_entity_template_created {
    type: count_distinct
    label: "Count of entity with GP GL created"
    description: "Number of entity with at least one GP GL template created"
    sql: ${payroll_legal_entity_id} ;;
    drill_fields: [detail*]
  }

  measure: count_entity_template_published {
    type: count_distinct
    label: "Count of entity with GP GL template published"
    description: "Number of entity with at least one GP GL template published. Published means the template is available for use in a GL report"
    sql: ${payroll_legal_entity_id} ;;
    filters: [template_deleted_at_date: "NULL"]
    drill_fields: [detail*]
  }

  measure: count_entity_template_active {
    type: count_distinct
    label: "Count of entity with GL template active"
    description: "Number of entity with at least one GL template present in a GL report"
    sql: ${payroll_legal_entity_id} ;;
    filters: [report_created_at_date: "-NULL", template_deleted_at_date: "NULL"]
    drill_fields: [detail*]
  }

  measure: count_gl_package {
    type: count_distinct
    label: "Count of GP GL Package"
    description: "Number of GP GL package uploaded"
    sql: ${payroll_package_external_id} ;;
    drill_fields: [detail*]
  }

}
