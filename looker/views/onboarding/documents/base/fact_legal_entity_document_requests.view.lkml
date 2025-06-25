view: fact_legal_entity_document_requests {
  sql_table_name:
   -- if dev -- dev_analytics.onboarding.fact_legal_entity_document_requests
   -- if prod -- analytics.onboarding.fact_legal_entity_document_requests
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:01/30/25;;
## Updated date:01/30/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: document_request_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.document_request_id ;;
    description: "Unique ID for the document request entry"
  }

  dimension: legal_entity_document_requirement_id {
    type: number
    sql: ${TABLE}.legal_entity_document_requirement_id ;;
    description: "Reference to the Legal Entity Document Requirement entity"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Reference to the Organization model"
  }

  dimension: legal_entity_document_submission_id {
    type: number
    sql: ${TABLE}.legal_entity_document_submission_id ;;
    description: "Reference to the LegalEntityDocumentSubmission model"
  }

  dimension: legal_entity_id {
    type: number
    sql: ${TABLE}.legal_entity_id ;;
    description: "Reference to the LegalEntity model"
  }

  dimension: matched_country {
    type: string
    sql: ${TABLE}.matched_country ;;
    description: "Country code of the document’s country"
  }

  dimension: time_to_be_submitted {
    type: string
    sql: ${TABLE}.time_to_be_submitted ;;
    description: "Indicates the time to be submitted"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Indicates the status of the current request"
  }

  dimension: legal_entity_document_requirements_name {
    type: string
    sql: ${TABLE}.legal_entity_document_requirements_name ;;
    description: "the displayable name of document"
  }

  dimension: legal_entity_document_requirements_product_type {
    type: string
    sql: ${TABLE}.legal_entity_document_requirements_product_type ;;
    description: "the product of document"
  }

  dimension: is_approval_required {
    type: yesno
    sql: ${TABLE}.is_approval_required ;;
    description: "Indicates if the submitted documents requires approvement"
  }

  dimension: is_submission_required {
    type: yesno
    sql: ${TABLE}.is_submission_required ;;
    description: "Indicates if the submission of documents is required"
  }

  dimension: reviewed_by_user_id {
    type: string
    sql: ${TABLE}.reviewed_by_user_id ;;
    description: "Indicates User ID who reviewed the document"
  }

  dimension: submitted_by_profile_id {
    type: string
    sql: ${TABLE}.submitted_by_profile_id ;;
    description: "Indicates Profile ID who submitted the document"
  }

  dimension: reviewed_by_user_email {
    type: string
    sql: ${TABLE}.reviewed_by_user_email ;;
    description: "Indicates email of the user who reviewed the document"
  }

  dimension: submitted_by_profile_email {
    type: string
    sql: ${TABLE}.submitted_by_profile_email ;;
    description: "Indicates email of the profile who submitted the document"
  }

  dimension: submission_reason {
    type: string
    sql: ${TABLE}.submission_reason ;;
    description: "Reason why document has been submitted"
  }

  dimension: submission_source {
    type: string
    sql: ${TABLE}.submission_source ;;
    description: "Notes how the user submitted the file"
  }

  dimension: ai_review_result {
    type: string
    sql: ${TABLE}.ai_review_result ;;
    description: "Indicates the result of the AI review"
  }

  dimension: rejection_reason {
    type: string
    sql: ${TABLE}.rejection_reason ;;
    description: "Reason why document has been rejected"
  }

  dimension_group: reviewed_at {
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
    sql: ${TABLE}.reviewed_at ;;
    description: "Indicates when the request was reviewed"
  }

  dimension_group: submitted_at {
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
    sql: ${TABLE}.submitted_at ;;
    description: "Indicates the time the documents were submitted"
  }

  dimension_group: created_at {
    label: "Requested At"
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
    sql: ${TABLE}.created_at ;;
    description: "Indicates when the entry was created (requested)"
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}.updated_at ;;
    description: "Indicates when the entry was last updated"
  }

#}

}
