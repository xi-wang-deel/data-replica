view: fact_sync_contracts {
  label: "fact_sync_contracts"
  sql_table_name:
   -- if dev -- dev_analytics.payroll.fact_sync_contracts
   -- if prod -- analytics.payroll.fact_sync_contracts
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Payroll Team ;;
## Created date: 06/26/25;;
## Updated date: 06/26/25;;
## Description: 'Analytics model with the resources and status a single employment synchronization (employee sync) with PAYSPACE vendor.The metrics to be build with this model was originally designed in the Gsheets:https://docs.google.com/spreadsheets/d/1ybHwOoa_0VMuxKTj_s4Xqf8NexIPlRiRmG7b030-x8Y/edit?gid=0#gid=0. Slack channel: #temp-native-engines-payroll-dashboard';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: sync_entity_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.sync_entity_id ;;
    primary_key: yes
    description: "Table PK"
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

  dimension: legal_entity_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.legal_entity_id ;;
    description: "Reference to a legal entity"
  }

  dimension: trigger_type {
    group_label: "Contract Sync Dimensions"
    type: string
    sql: ${TABLE}.trigger_type ;;
    description: "Type of trigger that initiated the sync run"
  }

  dimension: sync_entity_status {
    group_label: "Contract Sync Dimensions"
    type: string
    sql: ${TABLE}.sync_entity_status ;;
    description: "Status of the sync"
  }

  dimension: sync_run_status {
    group_label: "Contract Sync Dimensions"
    type: string
    sql: ${TABLE}.sync_run_status ;;
    description: "Status of the sync run"
  }

  dimension: is_full_sync {
    group_label: "Contract Sync Dimensions"
    type: yesno
    sql: ${TABLE}.is_full_sync ;;
    description: "Specify if the sync was for entire legal entities or particular child entities"
  }

  dimension_group: sync_entity_created_at {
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
    sql: ${TABLE}.sync_entity_created_at ;;
    description: "The creation date"
  }

  dimension_group: sync_entity_updated_at {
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
    sql: ${TABLE}.sync_entity_updated_at ;;
    description: "The latest updated at date"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    label: "Count Contract Syncs"
    description: "number of sync of contracts (employees)"
    type: count
  }

  measure: count_entities {
    label: "Count Entities with Sync"
    description: "number of distinct entities with at least one contract sync"
    type: count_distinct
    sql: ${legal_entity_id} ;;
  }

  measure: count_successful_sync_contracts {
    label: "Count Successful Contract Syncs"
    description: "number of sync of contracts (employees) with SUCCESSFUL status"
    type: count_distinct
    sql: ${legal_entity_id} ;;
    filters: [sync_entity_status: "SUCCESSFUL"]
  }

  measure: count_failed_sync_contracts {
    label: "Count Failed Contract Syncs"
    description: "number of sync of contracts (employees) with FAILED status"
    type: count_distinct
    sql: ${legal_entity_id} ;;
    filters: [sync_entity_status: "FAILED"]
  }

#}

}
