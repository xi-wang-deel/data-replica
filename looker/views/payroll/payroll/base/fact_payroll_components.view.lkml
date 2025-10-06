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
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: "Payroll legal entity id"
  }

  dimension: payroll_component_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_component_id ;;
    description: "Payroll component id"
  }

  dimension: entity_mapping_status_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.entity_mapping_status_id ;;
    description: "Entity mapping status id"
  }

  dimension: payroll_component_category_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_component_category_id ;;
    description: "ID of the payroll component category"
  }

  dimension: payroll_component_sub_category_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_component_sub_category_id ;;
    description: "ID of the payroll component sub category"
  }

  dimension: payroll_component_title {
    type: string
    group_label: "Component Information"
    sql: ${TABLE}.payroll_component_title ;;
    description: "Payroll component title"
  }

  dimension: unit_of_measure {
    type: string
    group_label: "Component Information"
    sql: ${TABLE}.unit_of_measure ;;
    description: "The unit of measure of the payroll component"
  }

  dimension: legal_entity_name {
    type: string
    group_label: "Entity Information"
    sql: ${TABLE}.legal_entity_name ;;
    description: "Legal entity name"
  }

  dimension: payroll_treatment_description {
    type: string
    group_label: "Component Information"
    sql: ${TABLE}.payroll_treatment_description ;;
    description: "Payroll treatment description"
  }

  dimension: entity_mapping_status {
    type: string
    group_label: "Entity Information"
    sql: ${TABLE}.entity_mapping_status ;;
    description: "Entity mapping status"
  }

  dimension: country_code {
    type: string
    group_label: "Entity Information"
    sql: ${TABLE}.country_code ;;
    description: "Country code for where entity is based"
  }

  dimension: is_legal_entity_mapped {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_legal_entity_mapped ;;
    description: "Boolean flag indicates whether the legal entity is mapped"
  }

  dimension: has_g2n_report_last_three_months {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.has_g2n_report_last_three_months ;;
    description: "TRUE if the entity last cycle with G2N was less than 3 months"
  }

  dimension: has_g2n_report_last_six_months {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.has_g2n_report_last_six_months ;;
    description: "TRUE if the entity last cycle with G2N was less than 6 months"
  }

  dimension: is_component_mapped_in_onboarding {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_component_mapped_in_onboarding ;;
    description: "TRUE if the component was created before the first entity parallel cycle"
  }

  dimension: has_regular_cycle_from_this_month {
    label: "Has REGULAR cycle from this month"
    description: "YES for entities with cycle in the current month or next months"
    type: yesno
    group_label: "Flags"
    sql: datediff(month, current_date, ${TABLE}.last_regular_cycle_start_date) >= 0 ;;
  }

  dimension: category_label {
    type: string
    group_label: "Category and Sub Category"
    sql: ${TABLE}.category_label ;;
    description: "Name of the category"
  }

  dimension: category_type {
    type: string
    group_label: "Category and Sub Category"
    sql: ${TABLE}.category_type ;;
    description: "Type of the category"
  }

  dimension: sub_category_label {
    type: string
    group_label: "Category and Sub Category"
    sql: ${TABLE}.sub_category_label ;;
    description: "Name of the sub category"
  }

  dimension: list_allowed_unit_of_measure {
    type: string
    group_label: "Category and Sub Category"
    sql: ${TABLE}.list_allowed_unit_of_measure ;;
    description: "List of all allowed unit of measure of the payroll component"
  }

  dimension: last_regular_cycle_start_date {
    type: date
    group_label: "Entity Information"
    sql: ${TABLE}.last_regular_cycle_start_date ;;
    description: "Last regular cycle start date for an specific entity"
  }

  dimension: last_payroll_report_submitted_at {
    label: "Last Payroll Report Submission Date"
    type: date
    group_label: "Entity Information"
    sql: ${TABLE}.last_payroll_report_submitted_at ;;
    description: "Last client payroll report submission date for an specific entity"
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

  dimension_group: first_payroll_component_created {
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
    sql: ${TABLE}.first_payroll_component_created_at ;;
    description: "First payroll component creation date for each entity"
  }

  dimension_group: entity_mapped {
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
    sql: ${TABLE}.entity_mapped_at ;;
    description: "Date when the entity was mapped"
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

  measure: count_entities_payroll_components_not_started {
    type: count_distinct
    sql: ${payroll_legal_entity_id} ;;
    description: "Count distinct entities"
    filters: [entity_mapping_status: "not_started"]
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
