view: worker_document_requirements {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.worker_document_requirements
    -- if prod -- analytics.dbt_product.worker_document_requirements
    ;;

  drill_fields: [worker_document_requirement_id]

  dimension: worker_document_requirement_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."WORKER_DOCUMENT_REQUIREMENT_ID" ;;
  }

  dimension: creator_id {
    type: number
    sql: ${TABLE}."CREATOR_ID" ;;
  }

  dimension: file_id {
    type: number
    sql: ${TABLE}."FILE_ID" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: template_id {
    type: number
    sql: ${TABLE}."TEMPLATE_ID" ;;
  }

  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: disabled {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."DISABLED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: required_since {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."REQUIRED_SINCE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: action_required {
    type: string
    sql: ${TABLE}."ACTION_REQUIRED" ;;
  }

  dimension: document_type {
    type: string
    sql: ${TABLE}."DOCUMENT_TYPE" ;;
  }

  dimension: hiring_types {
    type: string
    sql: ${TABLE}."HIRING_TYPES" ;;
  }

  dimension: expected_quantity_of_files {
    type: number
    sql: ${TABLE}."EXPECTED_QUANTITY_OF_FILES" ;;
  }

  dimension: total_uploaded_files {
    type: number
    sql: ${TABLE}."TOTAL_UPLOADED_FILES" ;;
  }

  dimension: is_required {
    type: yesno
    sql: ${TABLE}."IS_REQUIRED" ;;
  }

#### MEASURES ####

  measure: count {
    type: count
    drill_fields: [requirement_set*]
  }

  measure: total_uploaded_documents{
    type: sum
    sql: ${total_uploaded_files} ;;
    drill_fields: [requirement_set*]
  }

  measure: number_organizations{
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [requirement_set*]
  }

#### SETS ####

  set: requirement_set {
    fields:[worker_document_requirement_id, name, is_required, created_date, document_type]
  }

}
