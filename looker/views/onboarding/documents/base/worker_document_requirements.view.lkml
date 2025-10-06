view: worker_document_requirements {
  sql_table_name:
    -- if dev -- dev_analytics.onboarding.worker_document_requirements
    -- if prod -- analytics.onboarding.worker_document_requirements
    ;;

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

  dimension: template_type {
    type: string
    sql: ${TABLE}."TEMPLATE_TYPE" ;;
  }

  dimension: deel_template_type {
    type: string
    sql: ${TABLE}."DEEL_TEMPLATE_TYPE" ;;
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

  dimension: who_should_sign_document {
    type: string
    sql: ${TABLE}.who_should_sign_document ;;
    description: "Explains who has to sign the document, client, worker or both"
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

  dimension: has_client_signature {
    type: yesno
    sql: ${TABLE}."HAS_CLIENT_SIGNATURE" ;;
  }

  dimension: has_worker_signature {
    type: yesno
    sql: ${TABLE}."HAS_WORKER_SIGNATURE" ;;
  }

  dimension: number_worker_signatures {
    type: number
    sql: ${TABLE}."NUMBER_WORKER_SIGNATURES" ;;
  }

}
