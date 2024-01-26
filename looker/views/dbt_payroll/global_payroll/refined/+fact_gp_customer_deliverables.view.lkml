include: "/looker/views/dbt_payroll/global_payroll/base/fact_gp_customer_deliverables.view.lkml"
view: +fact_gp_customer_deliverables {

  measure: count_deliverables {
    label: "Count Deliverables"
    group_label: "Count metrics"
    type: count_distinct
    description: "Number of customer deliverables (documents)"
    sql: ${customer_deliverable_id} ;;
    drill_fields: [detail*]
  }

  measure: count_entities {
    label: "Count Entities"
    group_label: "Count metrics"
    type: count_distinct
    description: "Number of entities with at least one payroll document uploaded"
    sql: ${legal_entity_id} ;;
    drill_fields: [detail*]
  }

  measure: count_countries {
    label: "Count Countries"
    group_label: "Count metrics"
    type: count_distinct
    description: "Number of countries"
    sql: ${country_code} ;;
    drill_fields: [detail*]
  }

  measure: count_region {
    label: "Count Regions"
    group_label: "Count metrics"
    type: count_distinct
    description: "Number of regions"
    sql: ${region_code} ;;
    drill_fields: [detail*]
  }

  measure: count_custom_documents {
    label: "Count Custom Deliverables"
    group_label: "Count metrics"
    description: "Numer of documents with document_status = CUSTOM"
    type: count_distinct
    sql: ${customer_deliverable_id} ;;
    filters: [document_status: "CUSTOM"]
    drill_fields: [detail*]
  }

}
