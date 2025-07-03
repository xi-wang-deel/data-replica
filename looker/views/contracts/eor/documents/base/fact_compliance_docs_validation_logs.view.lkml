view: fact_compliance_docs_validation_logs {
sql_table_name:
   -- if dev -- dev_analytics.eor.fact_compliance_docs_validation_logs
   -- if prod -- analytics.eor.fact_compliance_docs_validation_logs
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HANNAH_WEBB' ;;
## Created date:05/14/24;;
## Updated date:05/14/24;;
## Description:'';;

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

dimension: compliance_doc_validation_id {
  primary_key: yes
  type: number
  sql: ${TABLE}.compliance_doc_validation_id ;;
  description: "Unique Identifier for each document validation. Primary key of this model."
}

dimension: contract_id {
  type: string
  sql: ${TABLE}.contract_id ;;
  description: "ID of the contract that the document has been submitted for"
}

dimension: public_id {
  hidden: yes
  type: string
  sql: ${TABLE}.public_id ;;
  description: "Public identifier of the document validation"
}

dimension: contract_requirement_id {
  type: number
  sql: ${TABLE}.contract_requirement_id ;;
  description: "Identifier of the contract requirement that this document is linked to"
}

dimension: document_type {
  type: string
  sql: ${TABLE}.document_type ;;
  description: "Type of document that has been submitted for validation eg. passport"
}

dimension: ai_service {
  type: string
  sql: ${TABLE}.ai_service ;;
  description: "Source of the AI validation; either FIRSTWORK (external provider) or INTERNAL"
}

dimension: firstwork_rejection_reason {
  group_label: "Rejection Reasons"
  type: string
  sql: ${TABLE}.firstwork_rejection_reason ;;
  description: "Valid only for records where ai_service = 'FIRSTWORK', free text field containing the rejection reason"
}

dimension: is_validation_passed {
  type: yesno
  sql: ${TABLE}.is_validation_passed ;;
  description: "Boolean to indicate whether the document validation passed"
}

  dimension: is_submitted_with_failure {
    type: yesno
    sql: ${TABLE}.is_submitted_with_failure ;;
    description: "Boolean to indicate whether the employee submits the document even if the AI validation is not passed"
  }

dimension: is_rejected_for_wrong_document {
  group_label: "Rejection Reasons"
  type: yesno
  sql: ${TABLE}.is_rejected_for_wrong_document ;;
  description: "Boolean to indicate whether the document had the rejection reason 'WRONG_DOCUMENT'"
}

dimension: is_rejected_for_poor_quality {
  group_label: "Rejection Reasons"
  type: yesno
  sql: ${TABLE}.is_rejected_for_poor_quality ;;
  description: "Boolean to indicate whether the document had the rejection reason 'DOCUMENT_EXPIRED'"
}

dimension: is_rejected_for_document_expired {
  group_label: "Rejection Reasons"
  type: yesno
  sql: ${TABLE}.is_rejected_for_document_expired ;;
  description: "Boolean to indicate whether the document had the rejection reason 'DOCUMENT_EXPIRED'"
}

dimension: is_rejected_for_inaccurate_data {
  group_label: "Rejection Reasons"
  type: yesno
  sql: ${TABLE}.is_rejected_for_inaccurate_data ;;
  description: "Boolean to indicate whether the document had the rejection reason 'INACCURATE_DATA'"
}

dimension: has_valid_date_of_birth {
  group_label: "Data Validity Checks"
  type: yesno
  sql: ${TABLE}.has_valid_date_of_birth ;;
  description: "Boolean to indicate whether the validation could find a valid date of birth on the document"
}

dimension: has_valid_first_name {
  group_label: "Data Validity Checks"
  type: yesno
  sql: ${TABLE}.has_valid_first_name ;;
  description: "Boolean to indicate whether the validation could find a valid first name on the document"
}

dimension: has_valid_last_name {
  group_label: "Data Validity Checks"
  type: yesno
  sql: ${TABLE}.has_valid_last_name ;;
  description: "Boolean to indicate whether the validation could find a valid last name on the document"
}

dimension: has_valid_nationality {
  group_label: "Data Validity Checks"
  type: yesno
  sql: ${TABLE}.has_valid_nationality ;;
  description: "Boolean to indicate whether the validation could find a valid nationality on the document"
}

dimension_group: validation_expires_at {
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
  sql: ${TABLE}.validation_expires_at ;;
  description: "Timestamp of when the document validation expires. This is 15 days after the validation was created."
}

dimension_group: validation_created_at {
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
  sql: ${TABLE}.validation_created_at ;;
  description: "Timestamp of when the document validation was created"
}

dimension_group: validation_updated_at {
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
  sql: ${TABLE}.validation_updated_at ;;
  description: "Timestamp of when the document validation was last updated"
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
