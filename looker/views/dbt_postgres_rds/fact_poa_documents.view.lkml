view: fact_poa_documents {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_postgres_rds.fact_poa_documents
    -- if prod -- analytics.dbt_postgres_rds.fact_poa_documents
    ;;

  dimension: content_type {
    type: string
    sql: ${TABLE}."CONTENT_TYPE" ;;
  }

  dimension_group: created {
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: issued {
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
    sql: CAST(${TABLE}."ISSUED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: key {
    type: string
    sql: ${TABLE}."KEY" ;;
  }

  dimension: original_file_name {
    type: string
    sql: ${TABLE}."ORIGINAL_FILE_NAME" ;;
  }

  dimension: poa_document_id {
    type: number
    sql: ${TABLE}."POA_DOCUMENT_ID" ;;
    primary_key: yes
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: reference_number {
    type: string
    sql: ${TABLE}."REFERENCE_NUMBER" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: translation_content_type {
    type: string
    sql: ${TABLE}."TRANSLATION_CONTENT_TYPE" ;;
  }

  dimension: translation_key {
    type: string
    sql: ${TABLE}."TRANSLATION_KEY" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension_group: updated {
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
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: uploaded_by_agent_id {
    type: number
    sql: ${TABLE}."UPLOADED_BY_AGENT_ID" ;;
  }

  dimension: created_date_category {
    type: string
    sql: ${TABLE}."CREATED_DATE_CATEGORY" ;;
  }

  ############
  #---SETS---#
  ############

  set: detail {
    fields: [
      poa_document_id,
      profile_id,
      created_date,
      status,
      type,
      reference_number,
      original_file_name
      ]
  }

  ################
  #---MEASURES---#
  ################

  measure: count {
    type: count
    drill_fields: [detail*]
  }
}
