view: fact_integration_syncs_daily {
  sql_table_name:
  -- if dev -- dev_analytics.connectivity.fact_integration_syncs_daily
  -- if prod -- analytics.connectivity.fact_integration_syncs_daily
  ;;


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARCO_MONG' ;;
## Created date:03/08/24;;
## Updated date:06/21/24;;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: sync_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.sync_id ;;
    description: "ID of the sync event."
  }

  dimension: resource_id {
    type: string
    sql: ${TABLE}.resource_id ;;
    description: "The ID of resource that is synced against the integration."
  }

  dimension: integration_id {
    type: string
    sql: ${TABLE}.integration_id ;;
    description: "UUID of the integration."
  }

  dimension: external_employee_id {
    type: string
    sql: ${TABLE}.external_employee_id ;;
    description: "The external employee ID for the sync.
    Created as a surrogate key using integration_id and employee_reference_id from the source data."
  }

  dimension: raw_external_employee_id {
    type: string
    sql: ${TABLE}.raw_external_employee_id ;;
    description: "The raw employee reference ID for the sync."
  }

  dimension: legal_entity_id {
    type: string
    sql: ${TABLE}.legal_entity_id ;;
    description: "Legal entity ID associated with the sync."
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: integration_name {
    type: string
    sql: ${TABLE}.integration_name ;;
    description: "The name of the integration. e.g. `slack`, `bamboohr`, `xero` etc."
  }

  dimension: integration_segment {
    type: string
    sql: ${TABLE}.integration_segment ;;
    description: "Segment of the integration e.g. accounting or gp."
  }

  dimension: sync_status {
    type: string
    sql: ${TABLE}.sync_status ;;
    description: "Status of the sync. Can be `sync_completed` or `sync_failed`."
  }

  dimension: sync_item {
    type: string
    sql: ${TABLE}.sync_item ;;
    description: "Item of the sync. e.g. `bill`, `payslip`, `time_off` etc."
  }

  dimension: error_message {
    type: string
    sql: ${TABLE}.error_message ;;
    description: "The error message if the sync results in an error."
  }

  dimension: error_type {
    type: string
    sql: ${TABLE}.error_type ;;
    description: "Type of error based on error message content."
  }

  dimension: error_category {
    type: string
    sql: ${TABLE}.error_category ;;
    description: "Categorizes errors for GP and accounting errors as follows:
    - 'client preventable error': errors caused by incomplete or incorrect client-provided data or configurations.
    - 'product preventable error': system-related errors, fixable through product enhancements.
    - 'undefined error': ambiguous errors.
    - 'uncategorized': unclassified errors."
  }

  dimension: number_of_days_to_resolve {
    type: number
    sql: ${TABLE}.number_of_days_to_resolve ;;
    description: "Number of days it took to resolve the sync error from the time it first occurred."
  }

  dimension: number_of_days_still_outstanding {
    type: number
    sql: ${TABLE}.number_of_days_still_outstanding ;;
    description: "Number of days since the sync error occurred and it has not been resolved yet."
  }

  dimension: rank_error_group {
    type: number
    sql: ${TABLE}.rank_error_group ;;
    description: "The Nth number of error in an error group."
  }

  dimension: is_synced {
    type: yesno
    sql: ${TABLE}.is_synced ;;
    description: "True if the sync is successful."
  }

  dimension: is_outstanding {
    type: yesno
    sql: ${TABLE}.is_outstanding ;;
    description: "Flag whether the sync error was outstanding on a particular date."
  }

  dimension: is_now_outstanding {
    type: yesno
    sql: ${TABLE}.is_now_outstanding ;;
    description: "Flag whether the sync error is currently outstanding."
  }

  dimension: is_resolved {
    type: yesno
    sql: ${TABLE}.is_resolved ;;
    description: "Flag whether the sync error has been resolved."
  }

  dimension: is_resolved_next_date {
    type: yesno
    sql: ${TABLE}.is_resolved_next_date ;;
    description: "Flag whether the sync error has been resolved within the next day after a failure."
  }

  dimension: is_resolved_next_3d {
    type: yesno
    sql: ${TABLE}.is_resolved_next_3d ;;
    description: "Flag whether the sync error has been resolved within the next 3 days after a failure."
  }

  dimension: is_deleted {
    type: yesno
    sql: ${TABLE}.is_deleted ;;
    description: "The boolean flagging rows that were deleted or the past versions of the rows changed in the source system."
  }

  dimension: is_last_in_error_group {
    type: yesno
    sql: ${TABLE}.is_last_in_error_group ;;
    description: "Flag whether the sync error is the last in its error group."
  }

  dimension: has_solution {
    type: yesno
    sql: ${TABLE}.has_solution ;;
    description: "Flags if the sync error has a suggested solution."
  }

  dimension_group: sync_created_at {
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
    sql: ${TABLE}.sync_created_at ;;
    description: "The timestamp when the row was created."
  }

  dimension_group: sync_group_first_failed_at {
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
    sql: ${TABLE}.sync_group_first_failed_at ;;
    description: "Timestamp when the first sync failed for the group sync failures.
    Sync group refers to a group of consecutive failures."
  }

  dimension_group: resolved_at {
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
    sql: ${TABLE}.resolved_at ;;
    description: "Timestamp when the sync error was resolved."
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
