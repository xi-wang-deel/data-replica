view: dim_public_files {
  sql_table_name: "DBT_PRODUCT"."DIM_PUBLIC_FILES" ;;

##### DIMENSIONS #####

  dimension: comment {
    type: string
    sql: ${TABLE}."COMMENT" ;;
  }

  dimension: content_type {
    type: string
    sql: ${TABLE}."CONTENT_TYPE" ;;
    description: "The type of the file - like pdf, doc, etc."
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
        year]
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: file_id {
    type: number
    sql: ${TABLE}."FILE_ID" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."GP_ORGANIZATION_ID" ;;
  }

  dimension: original_file_name {
    type: string
    sql: ${TABLE}."ORIGINAL_FILE_NAME" ;;
  }

  dimension: process_type {
    type: string
    sql: ${TABLE}."PROCESS_TYPE" ;;
    description: "The Deel internal type of the document like I9, MSA, word document, kyc, etc"
  }

  dimension: public_file_key {
    type: string
    sql: ${TABLE}."PUBLIC_FILE_KEY" ;;
    description: "A unique key to identify the files. It consists of the process type + a unique key"
  }

  dimension_group: updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: uploader_id {
    type: number
    sql: ${TABLE}."UPLOADER_ID" ;;
    description: "The id of the user or the profile which uploaded the file"
  }

  dimension: uploader_type {
    type: string
    sql: ${TABLE}."UPLOADER_TYPE" ;;
    description: "Is the uploader a Profile or a User"
  }

  ##### MEASURES #####

  measure: count {
    type: count
    drill_fields: [original_file_name]
  }

  measure: organizations_with_uploaded_msa {
    type: count_distinct
    label: "Distinct count Orgs with uploaded GP MSA"
    sql: case when ${public_file_key} like '%_msa.pdf%' then ${organization_id} end ;;
    description: "Count the organizations with uploaded GP MSA"
    drill_fields: [organization_id, original_file_name, file_id]
  }

  measure: organizations_with_uploaded_msa_ratio {
    type: number
    value_format: "0.00%"
    label: "Orgs with Uploaded GP MSA on Total Active GP Orgs - Ratio %"
    sql: ${organizations_with_uploaded_msa} / ${fact_gp_employments_activity.count_active_organizations} ;;
    description: "Organizations with uploaded GP MSA over total Active GP Orgs - ratio"
    drill_fields: [original_file_name]
  }

}
