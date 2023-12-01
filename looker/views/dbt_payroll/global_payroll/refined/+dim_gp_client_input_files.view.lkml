include: "/looker/views/dbt_payroll/global_payroll/base/dim_gp_client_input_files.view.lkml"
view: +dim_gp_client_input_files {

  ############## CUSTOM DIMENSIONS ###################

  set: drill_set {
    fields: [
      legal_entity_id,
      payroll_event_external_id,
      file_name,
      file_description,
      file_status
    ]
  }

  ############## MEASURES ###################

  measure: count_entity {
    type: count_distinct
    label: "Count of entity"
    description: "Number of entity with at least one file uploaded in at least ony payroll cycle"
    sql: ${legal_entity_id} ;;
    drill_fields: [drill_set*]
  }

  measure: count_payroll {
    type: count_distinct
    label: "Count of payroll"
    description: "Number of payroll cycle with at least one file uploaded"
    sql: ${payroll_event_external_id} ;;
    drill_fields: [drill_set*]
  }

}
