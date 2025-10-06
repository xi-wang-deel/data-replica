view: fact_payroll_data_sync_hub {
  label: "fact_payroll_data_sync_hub"
  sql_table_name:
   -- if dev -- dev_analytics.payroll.fact_payroll_data_sync_hub
   -- if prod -- analytics.payroll.fact_payroll_data_sync_hub
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Isabel Rojas;;
## Created date: 05/02/25;;
## Updated date: 05/02/25;;
## Description: Explore that contains the data synced from PRM portal Payroll Software, specifically for entities synced and errors;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: sync_entity_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.sync_entity_id ;;
    description: "ID related to entity sync"
  }

  dimension: contract_oid {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: "Reference to an employment contract"
  }

  dimension: sync_run_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.sync_run_id ;;
    description: "Reference to a sync run"
  }

  dimension: sync_error_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.sync_error_id ;;
    description: "ID related to the error sync"
  }

  dimension: entity_sync_status {
    type: string
    sql: ${TABLE}.entity_sync_status ;;
    description: "Status of the entity sync"
  }

  dimension: error_message {
    group_label: "Errors Information"
    type: string
    sql: ${TABLE}.error_message ;;
    description: "Message indicating the details of the error"
  }

  dimension: error_type {
    group_label: "Errors Information"
    type: string
    sql: ${TABLE}.error_type ;;
    description: "Status of the entity sync"
  }

  dimension: is_error_resolved {
    group_label: "Errors Information"
    type: yesno
    sql: ${TABLE}.is_error_resolved ;;
    description: "Boolean indicating if the issue is resolved"
  }

  dimension_group: entity_sync_created {
    group_label: "Timestamps"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.entity_sync_created_at ;;
    description: "The creation date of the entity sync"
  }

  dimension_group: entity_sync_updated {
    group_label: "Timestamps"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.entity_sync_updated_at ;;
    description: "The latest updated at date of entity sync"
  }

  dimension_group: issue_resolved {
    group_label: "Timestamps"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.issue_resolved_at ;;
    description: "Timestamp of resolution of the issue in case it is resolved"
  }

#}

}
