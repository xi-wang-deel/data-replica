view: fact_provider_change_log_mapped {
  label: "fact_provider_change_log_mapped"
  sql_table_name:
   -- if dev -- dev_analytics.payroll.fact_provider_change_log_mapped
   -- if prod -- analytics.payroll.fact_provider_change_log_mapped
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Joao Ducatti ;;
## Created date: 10/01/25;;
## Updated date: 10/01/25;;
## Description: 'Fact model with records to track change in events in the PAYSPACE provider system';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: payroll_data_sync_hub_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_data_sync_hub_id ;;
    description: "Table PK"
  }

  dimension: payroll_run_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_run_id ;;
    description: "The ID of payroll cycle in the provider system"
  }

  dimension: entity_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.entity_id ;;
    description: "The entity ID that was updated"
  }

  dimension: provider_legal_entity_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.provider_legal_entity_id ;;
    description: "The ID of legal entity in the provides system"
  }

  dimension: deel_legal_entity_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.deel_legal_entity_id ;;
    description: "The ID of the entity in the vendor system. For the home_table BACKEND_LEGAL_ENTITY, it is the provider legal entity ID"
  }

  dimension: provider_employee_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.provider_employee_id ;;
    description: "The ID of employee in the provider system"
  }

  dimension: entity_name {
    type: string
    group_label: "Provider Datapoints"
    sql: ${TABLE}.entity_name ;;
    description: "The entity type that was updated"
  }

  dimension: provider {
    type: string
    group_label: "Provider Datapoints"
    sql: ${TABLE}.provider ;;
    description: "The name of provider"
  }

  dimension: source {
    type: string
    group_label: "Provider Datapoints"
    sql: ${TABLE}.source ;;
    description: "Source of the update"
  }

  dimension: update_type {
    type: string
    group_label: "Provider Datapoints"
    sql: ${TABLE}.update_type ;;
    description: "The update type in provider system"
  }

  dimension: provider_legal_entity_name {
    type: string
    group_label: "Provider Datapoints"
    sql: ${TABLE}.provider_legal_entity_name ;;
    description: "The name of legal entity in the provides system"
  }

  dimension: provider_employee_number {
    type: string
    group_label: "Provider Datapoints"
    sql: ${TABLE}.provider_employee_number ;;
    description: "The employee number in the provider system"
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    description: "Time when the record was created"
  }

  dimension_group: provider_timestamp {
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
    sql: ${TABLE}.provider_timestamp ;;
    description: "The time of the change"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_cycles {
    type: count_distinct
    label: "Count Cycles"
    sql: ${payroll_run_id} ;;
  }

  measure: count_provider_entities {
    type: count_distinct
    label: "Count Provider Entities"
    sql: ${provider_legal_entity_id} ;;
  }

#}

}
