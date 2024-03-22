view: contractor_document_requirements_and_uploads {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.contractor_document_requirements_and_uploads
    -- if prod -- analytics.dbt_product.contractor_document_requirements_and_uploads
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
    sql: CAST(${TABLE}."APPROVED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: company_type {
    type: string
    sql: ${TABLE}."COMPANY_TYPE" ;;
  }

  dimension: contract_requirement_id {
    type: number
    sql: ${TABLE}."CONTRACT_REQUIREMENT_ID" ;;
  }

  dimension: contract_id {
    type: string
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY" ;;
  }

dimension: has_required_docs {
  type: yesno
  sql: ${TABLE}."HAS_REQUIRED_DOCS" ;;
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

  dimension_group: contract_created_at {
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
    sql: CAST(${TABLE}."CONTRACT_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: profile_created_at {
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
    sql: CAST(${TABLE}."PROFILE_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: days_to_upload_file_from_contract_creation {
    type: string
    sql: datediff('day', ${contract_created_at_date}, ${created_date}) ;;
  }

  dimension: days_to_upload_file_from_profile_creation {
    type: string
    sql: datediff('day', ${profile_created_at_date}, ${created_date}) ;;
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
    link: {
      label: "Admin Profile"
      url: "https://admin.deel.network/users/{{ value }}"
    }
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
    drill_fields: [detail_drill_set*]
  }

  measure: number_of_distinct_contractors {
    type: count_distinct
    sql: ${profile_id} ;;
    drill_fields: [detail_drill_set*]
  }

  measure: avg_days_to_upload_file_from_contract_creation {
    type: average
    value_format_name: integer
    sql: ${days_to_upload_file_from_contract_creation} ;;
    drill_fields: [detail_drill_set*]
  }

  measure: avg_days_to_upload_file_from_profile_creation {
    type: average
    value_format_name: integer
    sql: ${days_to_upload_file_from_profile_creation} ;;
    drill_fields: [detail_drill_set*]
  }

set: detail_drill_set {
  fields: [profile_id, contract_requirement_id, type, status, title, description, has_file_upload, file_name, created_date, approved_date]
  }
}
