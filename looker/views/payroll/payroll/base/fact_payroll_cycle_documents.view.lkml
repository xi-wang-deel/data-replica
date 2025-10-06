view: fact_payroll_cycle_documents {
  label: "Payroll Cycle Documents"
  sql_table_name:
    -- if dev -- dev_analytics.payroll.fact_payroll_cycle_documents
    -- if prod -- analytics.payroll.fact_payroll_cycle_documents
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Aleksandra Plentsova ;;
## Created date: 27-may-25;;
## Updated date: 27-may-25;;
## Description: 'SOT fact table with payroll cycles documents data;;

#}

  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: data_source {
    type: string
    sql: ${TABLE}."DATA_SOURCE" ;;
  }
  dimension: data_source_document_id {
    type: string
    sql: ${TABLE}."DATA_SOURCE_DOCUMENT_ID" ;;
  }
  dimension: document_type {
    type: string
    sql: ${TABLE}."DOCUMENT_TYPE" ;;
  }
  dimension: file_name {
    type: string
    sql: ${TABLE}."FILE_NAME" ;;
  }
  dimension: payroll_event_external_id {
    type: string
    sql: ${TABLE}."PAYROLL_EVENT_EXTERNAL_ID" ;;
  }
  dimension: unique_key {
    type: string
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }
  dimension: uploader_email {
    type: string
    sql: ${TABLE}."UPLOADER_EMAIL" ;;
  }
  dimension: uploader_id {
    type: string
    sql: ${TABLE}."UPLOADER_ID" ;;
  }
  measure: count {
    type: count
    drill_fields: [file_name]
  }
}
