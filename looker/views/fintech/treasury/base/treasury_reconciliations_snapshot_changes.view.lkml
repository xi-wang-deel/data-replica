view: treasury_reconciliations_snapshot_changes {
  sql_table_name:
   -- if dev -- dev_analytics.treasury.treasury_reconciliations_snapshot_changes
   -- if prod -- analytics.treasury.treasury_reconciliations_snapshot_changes
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ANTONIN_JANMOT' ;;
## Created date:07/03/25;;
## Updated date:07/03/25;;
## Description:None;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    primary_key: yes
    description: "Unique key for the snapshot change - surrogate of reconciliation_id and snapshot_row_order"
  }

  dimension: reconciliation_id {
    type: number
    sql: ${TABLE}.reconciliation_id ;;
    description: "TMS reconciliation id"
  }

  dimension: current_type_if_changed {
    type: string
    sql: ${TABLE}.current_type_if_changed ;;
    description: "Current type of the reconciliation if it has changed, otherwise null"
  }

  dimension: previous_type_if_changed {
    type: string
    sql: ${TABLE}.previous_type_if_changed ;;
    description: "Previous type of the reconciliation if it has changed, otherwise null"
  }

  dimension: current_deel_platform_id_if_changed {
    type: string
    sql: ${TABLE}.current_deel_platform_id_if_changed ;;
    description: "Current Deel platform ID if it has changed, otherwise null"
  }

  dimension: previous_deel_platform_id_if_changed {
    type: string
    sql: ${TABLE}.previous_deel_platform_id_if_changed ;;
    description: "Previous Deel platform ID if it has changed, otherwise null"
  }

  dimension: current_sender_id_if_changed {
    type: string
    sql: ${TABLE}.current_sender_id_if_changed ;;
    description: "Current sender ID if it has changed, otherwise null"
  }

  dimension: previous_sender_id_if_changed {
    type: string
    sql: ${TABLE}.previous_sender_id_if_changed ;;
    description: "Previous sender ID if it has changed, otherwise null"
  }

  dimension: current_receiver_id_if_changed {
    type: string
    sql: ${TABLE}.current_receiver_id_if_changed ;;
    description: "Current receiver ID if it has changed, otherwise null"
  }

  dimension: previous_receiver_id_if_changed {
    type: string
    sql: ${TABLE}.previous_receiver_id_if_changed ;;
    description: "Previous receiver ID if it has changed, otherwise null"
  }

  dimension: current_deel_platform_type_if_changed {
    type: string
    sql: ${TABLE}.current_deel_platform_type_if_changed ;;
    description: "Current Deel platform type if it has changed, otherwise null"
  }

  dimension: previous_deel_platform_type_if_changed {
    type: string
    sql: ${TABLE}.previous_deel_platform_type_if_changed ;;
    description: "Previous Deel platform type if it has changed, otherwise null"
  }

  dimension: snapshot_row_order {
    type: number
    sql: ${TABLE}.snapshot_row_order ;;
    description: "Snapshot row order for the reconciliation change"
  }

  dimension_group: dbt_valid_from {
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
    sql: ${TABLE}.dbt_valid_from ;;
    description: "Timestamp when the snapshot change was valid from"
  }

  dimension_group: dbt_valid_to {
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
    sql: ${TABLE}.dbt_valid_to ;;
    description: "Timestamp when the snapshot change was valid to, null if still valid"
  }

  dimension_group: change_recorded_at {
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
    sql: ${TABLE}.change_recorded_at ;;
    description: "Timestamp when the change was recorded"
  }

  dimension: changed_fields_array {
    type: string
    sql: ${TABLE}.changed_fields_array ;;
    description: "List of fields that have changed in the reconciliation as array"
  }

  dimension: changed_fields {
    type: string
    sql: ${TABLE}.changed_fields ;;
    description: "List of fields that have changed in the reconciliation as string"
  }

}