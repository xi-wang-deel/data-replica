include: "/looker/views/dbt_eor/base/fact_compliance_docs_validation_logs.view.lkml"
view: +fact_compliance_docs_validation_logs {

##################
#---VIEW ADMIN---#
##################

## Owner: Hannah Webb
## Created date: 2024-05-14
## Updated date: 2024-05-14
## Description:
  ## Shows logs for AI powered document validation. One row for each document validation; this means that there is a many to one relationship with contracts as they can have multiple validations (eg. one fails and they need to submit another).
  ## Contains details about the validation such as rejection reason, document type, and which aspect of the document caused the rejection.



##################
#---PARAMETERS---#
##################

#{ -- this enables to expand/collapse the code inside
#}

############
#---SETS---#
############

#{
  set: validation_details {
    fields: [contract_id, validation_created_at_time, is_validation_passed, document_type, is_rejected_for_document_expired, is_rejected_for_inaccurate_data, is_rejected_for_poor_quality, is_rejected_for_wrong_document]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

#}

#################
#--- MEASURES ---#
#################

#{
  measure: count_unique_contracts {
    type: count_distinct
    sql: ${contract_id} ;;
    description: "Count of unique contracts"
    drill_fields: [validation_details*]
  }

  measure: count_wrong_document_rejections {
    type: count_distinct
    group_label: "Rejection Reason Counts"
    sql: ${compliance_doc_validation_id} ;;
    filters: [is_rejected_for_wrong_document: "yes"]
    description: "Count rejections for wrong document"
    drill_fields: [validation_details*]
  }

  measure: count_inaccurate_data_rejections {
    group_label: "Rejection Reason Counts"
    type: count_distinct
    sql: ${compliance_doc_validation_id} ;;
    filters: [is_rejected_for_inaccurate_data: "yes"]
    description: "Count rejections for inaccurate data"
    drill_fields: [validation_details*]
  }

  measure: count_poor_quality_rejections {
    group_label: "Rejection Reason Counts"
    type: count_distinct
    sql: ${compliance_doc_validation_id} ;;
    filters: [is_rejected_for_poor_quality: "yes"]
    description: "Count rejections for poor quality"
    drill_fields: [validation_details*]
  }

  measure: count_document_expired_rejections {
    group_label: "Rejection Reason Counts"
    type: count_distinct
    sql: ${compliance_doc_validation_id} ;;
    filters: [is_rejected_for_document_expired: "yes"]
    description: "Count rejections for document expired"
    drill_fields: [validation_details*]
  }

  measure: count_invalid_date_of_birth {
    group_label: "Data Validity Counts"
    type: count_distinct
    sql: ${compliance_doc_validation_id} ;;
    filters: [has_valid_date_of_birth: "no"]
    description: "Count validations with invalid date of birth"
    drill_fields: [validation_details*]
  }

  measure: count_invalid_last_name {
    group_label: "Data Validity Counts"
    type: count_distinct
    sql: ${compliance_doc_validation_id} ;;
    filters: [has_valid_last_name: "no"]
    description: "Count validations with invalid last name"
    drill_fields: [validation_details*]
  }

  measure: count_invalid_first_name {
    group_label: "Data Validity Counts"
    type: count_distinct
    sql: ${compliance_doc_validation_id} ;;
    filters: [has_valid_first_name: "no"]
    description: "Count validations with invalid first name"
    drill_fields: [validation_details*]
  }

  measure: count_invalid_nationality {
    group_label: "Data Validity Counts"
    type: count_distinct
    sql: ${compliance_doc_validation_id} ;;
    filters: [has_valid_nationality: "no"]
    description: "Count validations with invalid nationality"
    drill_fields: [validation_details*]
  }

  measure: count_failed_validations {
    type: count_distinct
    sql: ${compliance_doc_validation_id} ;;
    filters: [is_validation_passed: "no"]
    description: "Count validations that failed"
    drill_fields: [validation_details*]
  }

  measure: count_passed_validations {
    type: count_distinct
    sql: ${compliance_doc_validation_id} ;;
    filters: [is_validation_passed: "yes"]
    description: "Count validations that passed"
    drill_fields: [validation_details*]
  }

  measure: pct_passed_validations {
    type: number
    sql: ${count_passed_validations}/nullif(${count},0) ;;
    description: "% of validations that passed"
    value_format_name: percent_1
    drill_fields: [validation_details*]
  }

  measure: pct_failed_validations {
    type: number
    sql: ${count_failed_validations}/nullif(${count},0) ;;
    description: "% of validations that failed"
    value_format_name: percent_1
    drill_fields: [validation_details*]
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
