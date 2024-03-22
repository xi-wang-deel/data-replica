view: contractor_file_requirements_and_uploads {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_extra.contractor_file_requirements_and_uploads
    -- if prod -- analytics.dbt_deel_extra.contractor_file_requirements_and_uploads
    ;;

  dimension_group: acknowledgement_date {
    group_label: "Employee Acknowledgement At"
    label: ""
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."ACKNOWLEDGEMENT_DATE_TIME" AS TIMESTAMP_NTZ) ;;
  }
  dimension: acknowledgment_contract_id {
    group_label: "Employee Acknowledgement"
    type: number
    sql: ${TABLE}."ACKNOWLEDGMENT_CONTRACT_ID" ;;
  }
  dimension: acknowledgment_hris_profile_id {
    group_label: "Employee Acknowledgement"
    type: number
    sql: ${TABLE}."ACKNOWLEDGMENT_HRIS_PROFILE_ID" ;;
  }
  dimension: acknowledgment_profile_id {
    group_label: "Employee Acknowledgement"
    type: number
    sql: ${TABLE}."ACKNOWLEDGMENT_PROFILE_ID" ;;
  }
  dimension: action_required {
    group_label: "Worker Document Requirements"
    type: string
    sql: ${TABLE}."ACTION_REQUIRED" ;;
  }
  dimension: client_template_status {
    group_label: "Template By Client"
    type: string
    sql: ${TABLE}."CLIENT_TEMPLATE_STATUS" ;;
  }
  dimension: client_template_title {
    group_label: "Template By Client"
    type: string
    sql: ${TABLE}."CLIENT_TEMPLATE_TITLE" ;;
  }
  dimension: creator_id {
    group_label: "Worker Document Requirements"
    type: number
    sql: ${TABLE}."CREATOR_ID" ;;
  }
  dimension: description {
    group_label: "Worker Document Requirements"
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }
  dimension: document_type {
    group_label: "Worker Document Requirements"
    type: string
    sql: ${TABLE}."DOCUMENT_TYPE" ;;
  }
  dimension: expected_quantity_of_files {
    group_label: "Worker Document Requirements"
    type: number
    sql: ${TABLE}."EXPECTED_QUANTITY_OF_FILES" ;;
  }
  dimension: file_comment {
    group_label: "File By Client"
    type: string
    sql: ${TABLE}."FILE_COMMENT" ;;
  }
  dimension: file_content_type {
    group_label: "File By Client"
    label: "File Content Type"
    type: string
    sql: ${TABLE}."FILE_CONTENT_TYPE" ;;
  }
  dimension_group: file_created_at {
    group_label: "File By Client Created At"
    label: ""
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."FILE_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: file_id {
    group_label: "File By Client"
    label: "Client File ID"
    type: number
    sql: ${TABLE}."FILE_ID" ;;
  }
  dimension: file_key {
    group_label: "File By Client"
    type: string
    sql: ${TABLE}."FILE_KEY" ;;
  }
  dimension: file_uploader_id {
    group_label: "File By Client"
    type: number
    sql: ${TABLE}."FILE_UPLOADER_ID" ;;
  }
  dimension: hiring_types {
    group_label: "Worker Document Requirements"
    type: string
    sql: ${TABLE}."HIRING_TYPES" ;;
  }
  dimension: ip {
    group_label: "Worker Document Requirements"
    type: string
    sql: ${TABLE}."IP" ;;
  }
  dimension: is_required {
    group_label: "Worker Document Requirements"
    type: yesno
    sql: ${TABLE}."IS_REQUIRED" ;;
  }
  dimension: name {
    group_label: "Worker Document Requirements"
    type: string
    sql: ${TABLE}."NAME" ;;
  }
  dimension: organization_id {
    group_label: "Worker Document Requirements"
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  dimension: original_file_name {
    group_label: "File By Client"
    type: string
    sql: ${TABLE}."ORIGINAL_FILE_NAME" ;;
  }
  dimension_group: required_since {
    group_label: "Worker Document Required Since"
    label: ""
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."REQUIRED_SINCE" AS TIMESTAMP_NTZ) ;;
  }
  dimension_group: requirement_created {
    group_label: "Worker Document Requirement Created At"
    label: ""
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."REQUIREMENT_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension_group: requirement_disabled {
    group_label: "Worker Document Requirement Disabled At"
    label: ""
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."REQUIREMENT_DISABLED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension_group: requirement_updated {
    group_label: "Worker Document Requirement Updated At"
    label: ""
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."REQUIREMENT_UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: template_id {
    group_label: "Template By Client"
    type: number
    sql: ${TABLE}."TEMPLATE_ID" ;;
  }
  dimension: unique_key {
    primary_key: yes
    type: string
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }
  dimension: view_contract_id {
    group_label: "Employee Views"
    type: number
    sql: ${TABLE}."VIEW_CONTRACT_ID" ;;
  }
  dimension_group: view_date {
    group_label: "Employee Views At"
    label: ""
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."VIEW_DATE_TIME" AS TIMESTAMP_NTZ) ;;
  }
  dimension: view_hris_profile_id {
    group_label: "Employee Views"
    type: number
    sql: ${TABLE}."VIEW_HRIS_PROFILE_ID" ;;
  }
  dimension: worker_document_acknowledgement_id {
    group_label: "Employee Acknowledgement"
    type: number
    sql: ${TABLE}."WORKER_DOCUMENT_ACKNOWLEDGEMENT_ID" ;;
  }
  dimension: worker_document_file_id {
    group_label: "File By Employee"
    type: number
    sql: ${TABLE}."WORKER_DOCUMENT_FILE_ID" ;;
  }
  dimension: worker_document_requirement_id {
    group_label: "Worker Document Requirements"
    type: number
    sql: ${TABLE}."WORKER_DOCUMENT_REQUIREMENT_ID" ;;
  }
  dimension: worker_document_views_id {
    group_label: "Employee Views"
    type: number
    sql: ${TABLE}."WORKER_DOCUMENT_VIEWS_ID" ;;
  }
  dimension_group: worker_file_created {
    group_label: "File By Employee Created At"
    label: ""
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."WORKER_FILE_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: worker_file_profile_id {
    group_label: "File By Employee"
    type: number
    sql: ${TABLE}."WORKER_FILE_PROFILE_ID" ;;
  }
  measure: count_worker_document_requirement {
    label: "Count Worker Document Requirement Sent By Client"
    type: count_distinct
    sql: ${worker_document_requirement_id} ;;
    drill_fields: [worker_document_requirement_id, organization_id, name, description, requirement_created_raw]
  }
  measure: count_template_by_client {
    label: "Count Template Created By Client"
    type: count_distinct
    sql: ${template_id} ;;
    drill_fields: [template_id, client_template_title, client_template_status, worker_document_requirement_id]
  }
  measure: count_file_uploaded_by_client {
    type: count_distinct
    sql: ${file_id} ;;
    drill_fields: [file_id, file_content_type, file_uploader_id, file_created_at_raw, worker_document_requirement_id]
  }
  measure: count_file_uploaded_by_employee {
    type: count_distinct
    sql: ${worker_document_file_id} ;;
    drill_fields: [worker_document_file_id, worker_file_profile_id, worker_file_created_raw, worker_document_requirement_id]
  }
  measure: count_acknowledgements_by_employee {
    type: count_distinct
    sql: ${worker_document_acknowledgement_id} ;;
    drill_fields: [worker_document_acknowledgement_id, acknowledgment_hris_profile_id, acknowledgment_contract_id, acknowledgement_date_raw, worker_document_requirement_id]
  }
  measure: count_docs_viewed_by_employee {
    type: count_distinct
    sql: ${worker_document_views_id} ;;
    drill_fields: [worker_document_views_id, view_hris_profile_id, view_contract_id, view_date_raw, worker_document_requirement_id]
  }
}
