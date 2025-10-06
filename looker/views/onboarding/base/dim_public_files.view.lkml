view: dim_public_files {
  sql_table_name:
    -- if dev -- dev_analytics.onboarding.dim_public_files
    -- if prod -- analytics.onboarding.dim_public_files
    ;;
  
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
  
  dimension_group: secure_vault_file_deleted_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year]
    sql: CAST(${TABLE}."SV_DELETED_AT" AS TIMESTAMP_NTZ) ;;
    description: "Timestamp for when the file was deleted from the secure vault"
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
      year]
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  
  dimension: file_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."FILE_ID" ;;
  }
  
  dimension: sv_file_has_tag {
    type: yesno
    sql: ${TABLE}.sv_file_has_tag;;
    description: "Does the file have a tag in the SV"
  }
  
  dimension: sv_file_number_tags {
    type: number
    sql: ${TABLE}.sv_file_number_tags;;
    description: "Number of tags the file has in the SV"
  }
  
  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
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
  
  dimension: secure_vault_file_deleted_by_id {
    type: number
    sql: ${TABLE}."SV_DELETED_BY_ID" ;;
    description: "The id of the user or the profile which deleted the file from the secure vault"
  }
  
  dimension: secure_vault_file_has_folder {
    type: yesno
    sql: ${TABLE}."SV_FILE_HAS_FOLDER" ;;
    description: "Boolean for the Secure Vault file being in a folder"
  }
  
  dimension_group: secure_vault_last_downloaded {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year]
    sql: CAST(${TABLE}."SV_LAST_DOWNLOADED_AT" AS TIMESTAMP_NTZ) ;;
  }
  
  dimension: is_mass_upload {
    type: yesno
    sql: ${TABLE}.is_mass_upload ;;
    description: "A boolean flag indicating if file was uploaded via the mass upload feature."
  }
  
  ##### MEASURES #####
  
  measure: count {
    type: count
    drill_fields: [original_file_name]
  }
  
}
