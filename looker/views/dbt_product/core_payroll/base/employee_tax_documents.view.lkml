view: employee_tax_documents {
  sql_table_name: "DBT_CORE_PAYROLL"."EMPLOYEE_TAX_DOCUMENTS"
    ;;
  drill_fields: [employee_tax_document_id]

  dimension: employee_tax_document_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."EMPLOYEE_TAX_DOCUMENT_ID" ;;
  }

  dimension_group: approved {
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
    sql: ${TABLE}."APPROVED_AT" ;;
  }

  dimension: approved_by_id {
    type: number
    sql: ${TABLE}."APPROVED_BY_ID" ;;
  }

  dimension: client_legal_entity_id {
    type: number
    sql: ${TABLE}."CLIENT_LEGAL_ENTITY_ID" ;;
  }

  dimension: country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY" ;;
  }

   dimension: contract_oid {
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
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
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension: document_type {
    type: string
    sql: ${TABLE}."DOCUMENT_TYPE" ;;
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
  }

  dimension: experience_type {
    type: string
    sql: ${TABLE}."EXPERIENCE_TYPE" ;;
  }

  dimension: file {
    type: string
    sql: ${TABLE}."FILE" ;;
  }

  dimension: gp_contract_id {
    type: number
    sql: ${TABLE}."GP_CONTRACT_ID" ;;
  }

  dimension_group: published {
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
    sql: ${TABLE}."PUBLISHED_AT" ;;
  }

  dimension: published_by {
    type: number
    sql: ${TABLE}."PUBLISHED_BY" ;;
  }

  dimension_group: rejected {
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
    sql: ${TABLE}."REJECTED_AT";;
  }

  dimension: rejected_by_id {
    type: number
    sql: ${TABLE}."REJECTED_BY_ID" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: tax_document_package_id {
    type: number
    sql: ${TABLE}."TAX_DOCUMENT_PACKAGE_ID" ;;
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
    sql: ${TABLE}."UPDATED_AT" ;;
  }

  dimension: uploader_id {
    type: number
    sql: ${TABLE}."UPLOADER_ID" ;;
  }

  dimension: year {
    type: number
    sql: ${TABLE}."YEAR" ;;
  }

  measure: count {
    type: count
    drill_fields: [drill_set*]
  }

  measure: count_published {
    type: count
    filters: [status: "PUBLISHED"]
    drill_fields: [drill_set*]
  }

  measure: count_rejected {
    type: count
    filters: [status: "REJECTED"]
    drill_fields: [drill_set*]
  }


  set: drill_set {
    fields: [employee_tax_document_id, eor_contract_id, client_legal_entity_id, status, country, experience_type, document_type, file ]
  }
}
