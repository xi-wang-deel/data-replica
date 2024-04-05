view: invoice_event_log {
    sql_table_name:
        -- if dev -- dev_analytics.dbt_payments.invoice_event_log
        -- if prod -- analytics.dbt_payments.invoice_event_log
    ;;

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
    description: "The number of records including status modifications"
  }

  measure: count_modifications {
    type: count_distinct
    sql: ${unique_key} ;;
    filters: [modification_type: "-status"]
    description: "The number of modifications"
  }
  measure: count_modified_invoices {
    type: count_distinct
    sql: ${invoice_id} ;;
    filters: [modification_type: "-status"]
    description: "The number of modified invoices where modification_type != status"
  }
  measure: pct_modified_invoices {
    type: number
    sql: div0(${count_modified_invoices}, ${invoices.count}) ;;
    value_format_name: "percent_2"
    description: "The share of modified invoices out of issued"
  }
  measure: avg_modifications_per_modified_invoice {
    type: number
    sql: div0(${count_modifications}, ${count_modified_invoices}) ;;
    value_format_name: "decimal_2"
    description: "The average number of modifications per modified invoice"
  }

#}
}
