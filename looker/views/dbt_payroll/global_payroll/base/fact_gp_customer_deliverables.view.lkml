view: fact_gp_customer_deliverables {
  label: "fact_gp_customer_deliverables"
  sql_table_name:
    -- if dev -- dev_analytics.dbt_payroll.fact_gp_customer_deliverables
    -- if prod -- analytics.dbt_payroll.fact_gp_customer_deliverables
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Joao Ducatti ;;
## Created date:24-jan-24;;
## Updated date: 24-jan-24;;
## Description: 'View model with all the payroll customer deliverables documents per country and per entity for GP clients';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      legal_entity_id,
      dim_legal_entity.country_code,
      document_name,
      document_name_local,
      document_type_label,
      cadence,
      document_status
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Table PK"
  }

  dimension: customer_deliverable_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.customer_deliverable_id ;;
    description: "Customer deliverable ID"
  }

  dimension: document_type_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.document_type_id ;;
    description: "foreign key reference to document type"
  }

  dimension: legal_entity_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.legal_entity_id ;;
    description: "foreign key reference to legal entity"
  }

  dimension: country_code {
    type: string
    group_label: "Customer Deliverable Information"
    sql: ${TABLE}.country_code ;;
    description: "Country code (e.g US, CA, CN)"
  }

  dimension: region_code {
    type: string
    group_label: "Customer Deliverable Information"
    sql: ${TABLE}.region_code ;;
    description: "Region code (e.g NY, ON, CN-BJ)"
  }

  dimension: document_name {
    type: string
    group_label: "Customer Deliverable Information"
    sql: ${TABLE}.document_name ;;
    description: "Name of the deliverable"
  }

  dimension: document_name_local {
    type: string
    group_label: "Customer Deliverable Information"
    sql: ${TABLE}.document_name_local ;;
    description: "Name of the deliverable in local language"
  }

  dimension: document_type_label {
    type: string
    group_label: "Customer Deliverable Information"
    sql: ${TABLE}.document_type_label ;;
    description: "Label of customer deliverable document type"
  }

  dimension: document_description {
    type: string
    group_label: "Customer Deliverable Information"
    sql: ${TABLE}.document_description ;;
    description: "A short description of this deliverable"
  }

  dimension: document_type_description {
    type: string
    group_label: "Customer Deliverable Information"
    sql: ${TABLE}.document_type_description ;;
    description: "Name of the deliverable in local language"
  }

  dimension: cadence {
    type: string
    group_label: "Customer Deliverable Information"
    sql: ${TABLE}.cadence ;;
    description: "Deliverable cadence one of MONTHLY, PER_CYCLE"
  }

  dimension: delivery_method {
    type: string
    group_label: "Customer Deliverable Information"
    sql: ${TABLE}.delivery_method ;;
    description: "Delivery method one of DEEL"
  }

  dimension: document_status {
    type: string
    group_label: "Customer Deliverable Information"
    sql: ${TABLE}.document_status ;;
    description: "Document status one of STATUTORY, CUSTOM"
  }

  dimension: days_after_approval {
    type: number
    group_label: "Customer Deliverable Information"
    sql: ${TABLE}.days_after_approval ;;
    description: "number of days after the approval date of the current cycle to deliver the document, null means delivery is part of payroll package"
  }

  dimension_group: customer_deliverable_created_at {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.customer_deliverable_created_at ;;
    description: "Creation date of the deliverable. It identifies when the document for a specific country was created but do not identify when a specific entity created the document"
  }

  dimension_group: entity_document_created_at {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.entity_document_created_at ;;
    description: "Date when the legal entity created the payroll document"
  }

  dimension_group: customer_deliverable_updated_at {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.customer_deliverable_updated_at ;;
    description: "Last update date of the deliverable"
  }

  dimension_group: entity_document_updated_at {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.entity_document_updated_at ;;
    description: ""
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: yes
    type: count
    drill_fields: [detail*]
  }

#}

}
