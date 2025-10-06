view: fact_payroll_entry_sync_results {
  label: "fact_payroll_entry_sync_results"
  sql_table_name:
   -- if dev -- dev_analytics.payroll.fact_payroll_entry_sync_results
   -- if prod -- analytics.payroll.fact_payroll_entry_sync_results
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Payroll team ;;
## Created date: 06/11/25;;
## Updated date: 06/11/25;;
## Description: 'Analytics model with payroll sync results with Deel Local (PAYSPACE) payroll software';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: payroll_entry_sync_result_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_entry_sync_result_id ;;
    description: "Table PK"
    primary_key: yes
  }

  dimension: payroll_entry_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_entry_id ;;
    description: "ID of the payroll entry in payroll_inputs_core schema"
  }

  dimension: payroll_component_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_component_id ;;
    description: "Public ID of the payroll component from the payroll entry"
  }

  dimension: payroll_event_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_event_id ;;
    description: "ID of the payroll event from the employment schema"
  }

  dimension: organization_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.organization_id ;;
    description: "ID of the organization associated with this sync operation"
  }

  dimension: request_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.request_id ;;
    description: "Request ID from PaySpace response"
  }

  dimension: legal_entity_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.legal_entity_id ;;
    description: "Legal entity associated with the sync"
  }

  dimension: is_success {
    type: yesno
    group_label: "Sync Dimensions"
    sql: ${TABLE}.is_success ;;
    description: "Indicates whether the sync was successful"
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
    description: "Timestamp when the record was created"
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp when the record was last updated"
  }

#}

##################
#---MEASURES---#
##################

#{

  measure: count_total_syncs {
    label: "Count Total Syncs"
    type: count
 }

  measure: count_successful_syncs {
    label: "Count Successful Syncs"
    type: count
    filters: [is_success: "yes"]
  }

  measure: count_failed_syncs {
    label: "Count Failed Syncs"
    type: count
    filters: [is_success: "no"]
  }

  measure: count_components {
    label: "Count Distinct Components"
    type: count_distinct
    sql: ${TABLE}.payroll_component_id ;;
  }

  measure: count_requests {
    label: "Count Distinct Requests"
    type: count_distinct
    sql: ${TABLE}.request_id ;;
  }

  measure: first_sync_date {
    label: "First Sync Date"
    type: min
    sql: ${TABLE}.created_at ;;
  }

  measure: last_sync_date {
    label: "Last Sync Date"
    type: max
    sql: ${TABLE}.created_at ;;
  }

#}

}
