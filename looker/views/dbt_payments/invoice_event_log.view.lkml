view: invoice_event_log {
  sql_table_name: "DBT_PAYMENTS"."INVOICE_EVENT_LOG" ;;

##################
#---VIEW ADMIN---#
##################

## Owner: Bohdan Karasov, Fintech
## Created date: 2023-09-29
## Updated date: 2023-09-29
## Description: This view stores an invoice event log for a subset of fields on an invoice.

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    hidden: yes
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }
  dimension: contract_id {
    type: string
    sql: ${TABLE}."CONTRACT_ID" ;;
    description: "Id of contract"
  }
  dimension: contractor_profile_id {
    type: string
    sql: ${TABLE}."CONTRACTOR_PROFILE_ID" ;;
    description: "Id of profile"
  }
  dimension: event_type {
    type: string
    sql: ${TABLE}."EVENT_TYPE" ;;
    description: "Shows what was modified: line item or invoice"
  }
  dimension: hourly_report_id {
    type: number
    sql: ${TABLE}."HOURLY_REPORT_ID" ;;
    description: "Id of hourly report"
  }
  dimension: invoice_id {
    type: number
    sql: ${TABLE}."INVOICE_ID" ;;
    description: "Id of invoice"
  }
  dimension: invoice_status {
    type: string
    sql: ${TABLE}."INVOICE_STATUS" ;;
    description: "Status of invoice"
  }
  dimension: line_item_status {
    type: string
    sql: ${TABLE}."LINE_ITEM_STATUS" ;;
    description: "Status of line item"
  }
  dimension: modification_type {
    type: string
    sql: ${TABLE}."MODIFICATION_TYPE" ;;
    description: "Modified field name"
  }
  dimension: new_value {
    type: string
    sql: ${TABLE}."NEW_VALUE" ;;
    description: "New value"
  }
  dimension: old_value {
    type: string
    sql: ${TABLE}."OLD_VALUE" ;;
    description: "Old value"
  }
  dimension_group: snapshot {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."SNAPSHOT_AT" ;;
    description: "Time of snapshot"
  }

#}

#################
#--- MEASURES ---#
#################

#{

  measure: count {
    type: count
  }

#}
}
