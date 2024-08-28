view: fact_us_tax_registrations {
  view_label: "US Tax Registration"
  sql_table_name:
   -- if dev -- dev_analytics.dbt_payroll.fact_us_tax_registrations
   -- if prod -- analytics.dbt_payroll.fact_us_tax_registrations
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:08/26/2024;;
## Updated date:08/26/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Primary key"
  }

  dimension: entity_registration_id {
    type: number
    sql: ${TABLE}.entity_registration_id ;;
    description: "Entity tax registration ID"
  }

  dimension: legal_entity_id {
    type: number
    sql: ${TABLE}.legal_entity_id ;;
    description: "Legal entity id"
  }

  dimension_group: registration_created_at {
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
    sql: ${TABLE}.registration_created_at ;;
    description: "Tax registration created at timestamp"
  }

  dimension: registration_status {
    type: string
    sql: ${TABLE}.registration_status ;;
    description: "Tax registration status. E.g, PENDING, ACTIVE, etc"
  }

  dimension: agency_name {
    type: string
    sql: ${TABLE}.agency_name ;;
    description: "Agency name"
  }

  dimension: agency_id {
    type: number
    sql: ${TABLE}.agency_id ;;
    description: "Agency id, primary key"
  }

  dimension: field_name {
    type: string
    sql: ${TABLE}.field_name ;;
    description: "Field name"
  }

  dimension: field_description {
    type: string
    sql: ${TABLE}.field_description ;;
    description: "Field description"
  }

  dimension: data_type {
    type: string
    sql: ${TABLE}.data_type ;;
    description: "Data type. E.g, ID"
  }

  dimension: field_id {
    type: number
    sql: ${TABLE}.field_id ;;
    description: "Field ID"
  }

  dimension: field_value {
    type: string
    sql: ${TABLE}.field_value ;;
    description: "Field value"
  }

  dimension_group: last_value_input_at {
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
    sql: ${TABLE}.last_value_input_at ;;
    description: "Last value input at timestamp"
  }

  dimension: tax_registration_state {
    type: string
    sql: ${TABLE}.tax_registration_state ;;
    description: "The state of the tax registration"
  }

  measure: count_fields {
    type: count_distinct
    sql: ${TABLE}.field_id ;;
    description: "Count distinct fields in tax registration"
    drill_fields: [agency_name, field_id, field_name, field_description, field_value]
  }

  measure: count_filled_fields {
    type: count_distinct
    sql: ${TABLE}.field_id ;;
    description: "Count distinct fields with value in tax registration"
    filters: [field_value: "-NULL"]
    drill_fields: [agency_name, field_id, field_name, field_description, field_value]
  }

  measure: count_empty_fields {
    type: count_distinct
    sql: ${TABLE}.field_id ;;
    description: "Count distinct fields with no value in tax registration"
    filters: [field_value: "NULL"]
    drill_fields: [agency_name, field_id, field_name, field_description, field_value]
  }

  measure: fields_completion_rate {
    type: number
    value_format_name: percent_2
    sql: ${count_filled_fields}/nullif(${count_fields},0) ;;
    description: "Ratio of fields with values devided by total fields"
  }

  dimension: count_current_active_contracts {
    type: number
    sql: ${TABLE}.count_current_active_contracts ;;
    description: "Count currently active contracts of the entity in the specified state"
  }

  dimension: count_total_contracts_alltime {
    type: number
    sql: ${TABLE}.count_total_contracts_alltime ;;
    description: "Count all time contracts of the entity in the specified state"
  }

  dimension: first_cycle_of_state {
    type: date
    sql: ${TABLE}.first_cycle_of_state ;;
    description: "Start date of the entity’s first cycle in the specified state"
  }

  dimension: days_since_first_cycle {
    type: number
    sql: ${TABLE}.days_since_first_cycle ;;
    description: "The duration in days since the first cycle start date of the entity in the specified state"
  }


#}

}
