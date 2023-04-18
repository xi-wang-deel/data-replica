view: contractor_document_requirements_and_uploads {
  sql_table_name: "DBT_PRODUCT"."CONTRACTOR_DOCUMENT_REQUIREMENTS_AND_UPLOADS"
    ;;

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
    sql: ${TABLE}.CAST(${TABLE}."APPROVED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: company_type {
    type: string
    sql: ${TABLE}."COMPANY_TYPE" ;;
  }

  dimension: contract_requirement_id {
    type: number
    sql: ${TABLE}."CONTRACT_REQUIREMENT_ID" ;;
  }

  dimension: country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY" ;;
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
    sql: ${TABLE}.CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: file_id {
    type: number
    sql: ${TABLE}."FILE_ID" ;;
  }

  dimension: file_name {
    type: string
    sql: ${TABLE}."FILE_NAME" ;;
  }

  dimension: has_file_upload {
    type: yesno
    sql: ${TABLE}."HAS_FILE_UPLOAD" ;;
  }

  dimension: is_optional {
    type: yesno
    sql: ${TABLE}."IS_OPTIONAL" ;;
  }

  dimension: is_required_for_payroll {
    type: yesno
    sql: ${TABLE}."IS_REQUIRED_FOR_PAYROLL" ;;
  }

  dimension: is_required_in_30_days {
    type: yesno
    sql: ${TABLE}."IS_REQUIRED_IN_30_DAYS" ;;
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: title {
    type: string
    sql: ${TABLE}."TITLE" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }

  measure: count {
    type: count
    drill_fields: [file_name]
  }

  measure: number_of_distinct_contractors {
    type: count_distinct
    sql: ${profile_id} ;;
  }
}
