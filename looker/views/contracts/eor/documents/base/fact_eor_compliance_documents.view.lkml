view: fact_eor_compliance_documents {
  sql_table_name:
    -- if dev -- dev_analytics.eor.fact_eor_compliance_documents
    -- if prod -- analytics.eor.fact_eor_compliance_documents
    ;;

  dimension: compound_primary_key {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}."UNIQUE_KEY" ;;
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

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: employee_profile_id {
    type: number
    sql: ${TABLE}."EMPLOYEE_PROFILE_ID" ;;
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
  }

  dimension: exclude_for_global_payroll {
    type: yesno
    sql: ${TABLE}."EXCLUDE_FOR_GLOBAL_PAYROLL" ;;
  }

  dimension_group: file_approved {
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
    sql: CAST(${TABLE}."FILE_APPROVED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: file_created {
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
    sql: CAST(${TABLE}."FILE_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: file_updated {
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
    sql: CAST(${TABLE}."FILE_UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: file_first_rejected_at {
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
    sql: CAST(${TABLE}."FILE_FIRST_REJECTED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: file_document_type {
    type: string
    sql: ${TABLE}."FILE_DOCUMENT_TYPE" ;;
  }

  dimension: count_file_rejections {
    type: number
    sql: ${TABLE}."COUNT_FILE_REJECTIONS" ;;
  }

  dimension: file_id {
    type: number
    sql: ${TABLE}."FILE_ID" ;;
  }

  dimension: file_name {
    type: string
    sql: ${TABLE}."FILE_NAME" ;;
  }

  dimension: file_rejection_reason {
    type: string
    sql: ${TABLE}."FILE_REJECTION_REASON" ;;
  }

  dimension: first_rejection_reason {
    type: string
    sql: ${TABLE}."FIRST_REJECTION_REASON" ;;
    description: "First rejection reason for given a document requirement"
  }

    dimension: first_rejection_reason_message {
    type: string
    sql: ${TABLE}."FIRST_REJECTION_REASON_MESSAGE" ;;
    description: "First rejection detailed reason for given a document requirement"
  }

  dimension: ai_override_justification {
    type: string
    sql: ${TABLE}."AI_OVERRIDE_JUSTIFICATION" ;;
    description: "Reason inserted by agent in the feedback loop for overriding AI rejection/approval of the file"
  }

  dimension: ai_validation_result {
    type: string
    sql: ${TABLE}."AI_VALIDATION_RESULT" ;;
    description: "Validation result indicating that the document check is fully automated by AI"
  }

  dimension: file_status {
    type: string
    sql: ${TABLE}."FILE_STATUS" ;;
  }

  dimension: is_delivered {
    type: yesno
    sql: ${TABLE}."IS_DELIVERED" ;;
  }

  dimension: is_obsolete {
    type: yesno
    sql: ${TABLE}."IS_OBSOLETE" ;;
  }

  dimension: is_optional {
    type: yesno
    sql: ${TABLE}."IS_OPTIONAL" ;;
  }

  dimension: can_submit_on_platform {
    type: yesno
    sql: ${TABLE}."DEEL_FILLABLE" ;;
  }

  dimension: is_required_for_payroll {
    type: yesno
    sql: ${TABLE}."IS_REQUIRED_FOR_PAYROLL" ;;
  }

  dimension: is_required_in_30_days {
    type: yesno
    sql: ${TABLE}."IS_REQUIRED_IN_30_DAYS" ;;
  }

  dimension: legal_status {
    type: string
    sql: ${TABLE}."LEGAL_STATUS" ;;
  }

  dimension: pages {
    type: number
    sql: ${TABLE}."PAGES" ;;
  }

  dimension: state {
    type: string
    sql: ${TABLE}."STATE" ;;
  }

  dimension: template {
    type: string
    sql: ${TABLE}."TEMPLATE" ;;
  }

  dimension: title {
    type: string
    sql: ${TABLE}."TITLE" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension: is_submitted_on_platform {
    type: yesno
    sql: ${TABLE}."IS_SUBMITTED_ON_PLATFORM" ;;
  }

  dimension: is_custom_fillable_document {
    type: yesno
    sql: ${TABLE}."IS_CUSTOM_FILLABLE_DOCUMENT" ;;
  }

  dimension: has_custom_fillable_template {
    type: yesno
    sql: ${TABLE}."HAS_CUSTOM_FILLABLE_TEMPLATE" ;;
  }

  dimension: required_type {
    type: string
    sql: ${TABLE}."REQUIRED_TYPE" ;;
  }

############
#---SETS---#
############

  set: details {
    fields: [
      contract.admin_dash_link,
      eor_contract_id,
      country,
      type,
      title,
      is_required_for_payroll,
      is_delivered,
      is_optional,
      file_created_date,
      file_approved_date,
      file_status,
      file_rejection_reason,
      dim_eor_contracts.employee_email
    ]
  }

##################
#    MEASURES    #
##################

  measure: count_required {
    type: count
    drill_fields: [details*]
  }

  measure: count_required_mandatory {
    type: sum
    sql: case when ${is_optional} = false or ${is_optional} is null then 1 else 0 end ;;
    drill_fields: [details*]
  }

  measure: count_required_for_payroll {
    type: sum
    sql: case when ${is_required_for_payroll} = true then 1 else 0 end ;;
    drill_fields: [details*]
  }

  measure: count_delivered {
    type: count
    filters: [is_delivered: "true"]
    drill_fields: [details*]
  }

  measure: count_delivered_w_rejections {
    type: count
    filters: [is_delivered: "true", count_file_rejections: ">0"]
    drill_fields: [details*]
  }

  measure: count_custom_fillable_documents {
    type: count
    filters: [is_custom_fillable_document: "true"]
    drill_fields: [details*]
  }

  measure: count_using_custom_fillable_templates {
    type: count
    filters: [has_custom_fillable_template: "true"]
    drill_fields: [details*]
  }

  measure: count_delivered_on_platform {
    type: count
    filters: [is_delivered: "true", is_submitted_on_platform: "true"]
    drill_fields: [details*]
  }

  measure: count_not_delivered {
    type: sum
    sql: case when ${is_delivered} = false then 1 else 0 end ;;
    drill_fields: [details*]
  }

  measure: count_delivered_mandatory {
    type: sum
    sql: case when ${is_delivered} = true and (${is_optional} = false or ${is_optional} is null) then 1 else 0 end ;;
    drill_fields: [details*]
  }

  measure: count_not_delivered_mandatory {
    type: sum
    sql: case when ${is_delivered} = false and (${is_optional} = false or ${is_optional} is null) then 1 else 0 end ;;
    drill_fields: [details*]
  }

  measure: count_delivered_required_for_payroll {
    type: sum
    sql: case when ${is_delivered} = true and ${is_required_for_payroll} = true then 1 else 0 end ;;
    drill_fields: [details*]
  }

  measure: count_not_delivered_required_for_payroll {
    type: sum
    sql: case when ${is_delivered} = false and ${is_required_for_payroll} = true then 1 else 0 end ;;
    drill_fields: [details*]
  }

  measure: avg_rejections_per_file {
    type: average
    sql: ${count_file_rejections} ;;
    drill_fields: [details*]
  }

  measure: pct_missing_mandatory_documents {
    type: number
    sql: ${count_not_delivered_mandatory} / nullif(${count_required_mandatory},0) ;;
    drill_fields: [details*]
  }

  measure: pct_missing_documents {
    type: number
    sql: ${count_not_delivered} / nullif(${count_required},0) ;;
    drill_fields: [details*]
  }

    measure: pct_submitted_on_platform {
    type: number
    value_format: "0.00\%"
    sql: ${count_delivered_on_platform} * 100 / nullif(${count_delivered},0) ;;
    drill_fields: [details*]
  }
}
