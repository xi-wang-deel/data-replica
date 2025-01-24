view: fact_payroll_components {
  label: "Payroll Components"
  sql_table_name:
   -- if dev -- dev_analytics.payroll.fact_payroll_components
   -- if prod -- analytics.payroll.fact_payroll_components
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:11/01/2024;;
## Updated date:11/01/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    hidden: yes
    sql: ${TABLE}.unique_key ;;
    description: "Primary key"
  }

  dimension: payroll_legal_entity_id {
    type: number
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: "Payroll legal entity id"
  }

  dimension: payroll_component_id {
    type: number
    sql: ${TABLE}.payroll_component_id ;;
    description: "Payroll component id"
  }

  dimension: entity_mapping_status_id {
    type: number
    sql: ${TABLE}.entity_mapping_status_id ;;
    description: "Entity mapping status id"
  }

  dimension: payroll_component_title {
    type: string
    sql: ${TABLE}.payroll_component_title ;;
    description: "Payroll component title"
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}.legal_entity_name ;;
    description: "Legal entity name"
  }

  dimension: payroll_treatment_description {
    type: string
    sql: ${TABLE}.payroll_treatment_description ;;
    description: "Payroll treatment description"
  }

  dimension: entity_mapping_status {
    type: string
    sql: ${TABLE}.entity_mapping_status ;;
    description: "Entity mapping status"
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}.country_code ;;
    description: "Country code for where entity is based"
  }

  dimension: is_legal_entity_mapped {
    type: yesno
    sql: ${TABLE}.is_legal_entity_mapped ;;
    description: "Boolean flag indicates whether the legal entity is mapped"
  }

  dimension_group: payroll_component_created {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.payroll_component_created_at ;;
    description: "Payroll component created at timestamp"
  }

  measure: count_entities {
    type: count_distinct
    sql: ${payroll_legal_entity_id} ;;
    description: "Count distinct entities"
    drill_fields: [ payroll_legal_entity_id, legal_entity_name, country_code]
  }

  measure: count_entities_payroll_components_in_progress {
    type: count_distinct
    sql: ${payroll_legal_entity_id} ;;
    description: "Count distinct entities"
    filters: [entity_mapping_status: "in_progress"]
    drill_fields: [detail*]

  }

  measure: count_entities_payroll_components_completed {
    type: count_distinct
    sql: ${payroll_legal_entity_id} ;;
    description: "Count distinct entities"
    filters: [entity_mapping_status: "completed"]
    drill_fields: [detail*]

  }

  set: detail {
    fields: [
      payroll_legal_entity_id,
      legal_entity_name,
      country_code,
      payroll_component_id,
      payroll_component_title,
      payroll_component_created_date,
      entity_mapping_status
    ]
  }

#}

}
