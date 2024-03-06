include: "/looker/views/dbt_payroll/global_payroll/base/fact_gp_customer_deliverables.view.lkml"
view: +fact_gp_customer_deliverables {

  measure: count_deliverables {
    label: "Count Deliverable Types"
    group_label: "Count metrics"
    type: count_distinct
    description: "Number of distinct customer deliverables types (document types) uploaded"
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
    label: "Count Deliverable Countries"
    group_label: "Count metrics"
    type: count_distinct
    description: "Number of document countries"
    sql: ${country_code} ;;
    drill_fields: [detail*]
  }

  measure: count_region {
    label: "Count Deliverable Regions"
    group_label: "Count metrics"
    type: count_distinct
    description: "Number of document regions"
    sql: ${region_code} ;;
    drill_fields: [detail*]
  }

  measure: count_custom_documents {
    label: "Count Custom Deliverables"
    group_label: "Count metrics"
    description: "Numer of documents with document_status = CUSTOM"
    type: count
    filters: [document_status: "CUSTOM", legal_entity_id: "-NULL"]
    drill_fields: [detail*]
  }

  measure: total_deliverables {
    label: "Count of Deliverables"
    group_label: "Count metrics"
    description: "Total number of customer deliverables uploaded by entities"
    type: count
    filters: [legal_entity_id: "-NULL"]
    drill_fields: [detail*]
  }

}
