view: dim_organization_document_status {
  sql_table_name:
    -- if dev -- dev_analytics.onboarding.dim_organization_document_status
    -- if prod -- analytics.onboarding.dim_organization_document_status
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:11/01/23;;
## Updated date:11/01/23;;
## Description:None;;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: dim_organization_document_status_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.dim_organization_document_status_id ;;
    description: "unique key for the vies"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "unique id of the organization"
  }

  dimension: legal_entity_id {
    type: number
    sql: ${TABLE}.legal_entity_id ;;
    description: "unique id of the entity"
  }

  dimension: legal_entity_document_submissions_id {
    type: number
    label: "Document Submissions ID"
    sql: ${TABLE}.legal_entity_document_submissions_id ;;
    description: "unique id for the submission"
  }

  dimension: legal_entity_document_submissions_oid {
    type: string
    label: "Document Submissions OID"
    sql: ${TABLE}.legal_entity_document_submissions_oid ;;
    description: "unique oid for the submission"
  }

  dimension: legal_entity_document_requirements_id {
    type: number
    label: "Document Requirements ID"
    sql: ${TABLE}.legal_entity_document_requirements_id ;;
    description: "unique id for the requirement"
  }

  dimension: legal_entity_document_requirement_locations_id {
    type: number
    label: "Document Requirement Locations ID"
    sql: ${TABLE}.legal_entity_document_requirement_locations_id ;;
    description: "unique id for the requirement location"
  }

  dimension: legal_entity_document_submission_checks_id {
    type: number
    label: "Document Submission Checks ID"
    sql: ${TABLE}.legal_entity_document_submission_checks_id ;;
    description: "unique id for the submission check"
  }

  dimension: legal_entity_document_requirement_checks_id {
    type: number
    label: "Document Requirement Checks ID"
    sql: ${TABLE}.legal_entity_document_requirement_checks_id ;;
    description: "unique id for the requirement check"
  }

  dimension: legal_entity_document_requirement_checks_description {
    type: string
    label: "Document Requirement Checks Description"
    sql: ${TABLE}.legal_entity_document_requirement_checks_description ;;
    description: ""
  }

  dimension_group: legal_entity_document_requirement_checks_created_at {
    type: time
    label: "Document Requirement Checks Created AT"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.legal_entity_document_requirement_checks_created_at ;;
    description: ""
  }

  dimension_group: legal_entity_document_submission_created_at {
    type: time
    label: "Document Submission Created AT"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.legal_entity_document_submission_created_at ;;
    description: ""
  }

  dimension: legal_entity_document_requirement_locations_country {
    type: string
    label: "Document Requirement Location Country"
    sql: ${TABLE}.legal_entity_document_requirement_locations_country ;;
    description: ""
  }

  dimension: legal_entity_document_requirement_locations_province {
    type: string
    label: "Document Requirement Location Province"
    sql: ${TABLE}.legal_entity_document_requirement_locations_province ;;
    description: ""
  }

  dimension: legal_entity_document_requirements_template_file_id {
    type: number
    label: "Document Requirements Template File ID"
    sql: ${TABLE}.legal_entity_document_requirements_template_file_id ;;
    description: ""
  }

  dimension: legal_entity_document_requirements_name {
    type: string
    label: "Document Requirements Name"
    sql: ${TABLE}.legal_entity_document_requirements_name ;;
    description: ""
  }

  dimension: legal_entity_document_requirements_product_type {
    type: string
    label: "Document Requirements Product Type"
    sql: ${TABLE}.legal_entity_document_requirements_product_type ;;
    description: ""
  }

  dimension: legal_entity_document_requirements_ownership_email {
    type: string
    label: "Document Requirements Ownership Email"
    sql: ${TABLE}.legal_entity_document_requirements_ownership_email ;;
    description: ""
  }

  dimension: is_approval_required {
    type: yesno
    sql: ${TABLE}.is_approval_required ;;
    description: ""
  }

  dimension: is_submission_required {
    type: yesno
    sql: ${TABLE}.is_submission_required ;;
    description: ""
  }

  dimension: was_uploaded_in_time {
    type: yesno
    sql: ${TABLE}.was_uploaded_in_time ;;
    description: "Was the document uploaded before the applicable stage date"
  }

  dimension: enabled_submitters {
    type: string
    sql: ${TABLE}.enabled_submitters ;;
    description: ""
  }

  dimension: target_entities {
    type: string
    sql: ${TABLE}.target_entities ;;
    description: ""
  }

  dimension: legal_entity_document_requirements_applicable_stage {
    type: string
    label: "Document Applicable Stage"
    sql: ${TABLE}.legal_entity_document_requirements_applicable_stage ;;
    description: ""
  }

  dimension_group: legal_entity_document_requirements_published_at {
    type: time
    label: "Document Requirements Published AT"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.legal_entity_document_requirements_published_at ;;
    description: ""
  }

  dimension: legal_entity_document_submission_checks_description {
    type: string
    label: "Document Submission Checks Description"
    sql: ${TABLE}.legal_entity_document_submission_checks_description ;;
    description: ""
  }

  dimension: check_type {
    type: string
    sql: ${TABLE}.check_type ;;
    description: ""
  }

  dimension: is_checked {
    type: yesno
    sql: ${TABLE}.is_checked ;;
    description: ""
  }

  dimension: file_id {
    type: number
    sql: ${TABLE}.file_id ;;
    description: ""
  }

  dimension: reviewed_by_user_id {
    type: number
    sql: ${TABLE}.reviewed_by_user_id ;;
    description: ""
  }

  dimension: submitted_by_profile_id {
    type: number
    sql: ${TABLE}.submitted_by_profile_id ;;
    description: ""
  }

  dimension: submission_reason {
    type: string
    sql: ${TABLE}.submission_reason ;;
    description: ""
  }

  dimension: submission_source {
    type: string
    sql: ${TABLE}.submission_source ;;
    description: "Notes how the user submitted the file"
  }

  dimension: rejection_reason {
    type: string
    sql: ${TABLE}.rejection_reason ;;
    description: ""
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: ""
  }

  dimension: ai_review_result {
    type: string
    sql: ${TABLE}.ai_review_result ;;
    description: "Indicates the result of the AI review"
  }

  dimension: days_to_upload {
    type: number
    sql: ${TABLE}.days_to_upload ;;
    description: "How long it took the company to submit a document after it was requested"
  }

  dimension: days_to_check {
    type: number
    sql: ${TABLE}.days_to_check ;;
    description: "How long it took deel operations to check a document after it was submitted"
  }

  dimension_group: first_payroll_at {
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
    sql: ${TABLE}.first_payroll_at ;;
    description: "Datetime where has been the first payroll event for the entity"
  }

  dimension_group: first_regular_payroll_at {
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
    sql: ${TABLE}.first_regular_regular_at ;;
    description: "Datetime where has been the first regular payroll event for the entity"
  }

  dimension_group: archived_at {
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
    sql: ${TABLE}.archived_at ;;
    description: "Datetime  where the document has been archived"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
