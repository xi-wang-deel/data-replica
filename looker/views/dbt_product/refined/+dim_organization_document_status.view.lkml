
include: "/looker/views/dbt_product/base/dim_organization_document_status.view.lkml"
view: +dim_organization_document_status {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [organization_id,
             legal_entity_document_requirements_id,
             legal_entity_document_requirement_checks_created_at_date,
             legal_entity_document_requirements_applicable_stage,
             legal_entity_document_requirement_locations_country,
             legal_entity_document_requirements_product_type,
             legal_entity_document_submissions_id
    ]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{


#}

#######################
#  CUSTOM MEASURES  #
#######################

  measure: number_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Organizations that are using Organization Documents"
  }

  measure: number_requirements {
    type: count_distinct
    sql: ${legal_entity_document_requirements_id} ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Documents that are required for each organization"
  }

  measure: number_submissions {
    type: count_distinct
    sql: ${legal_entity_document_submissions_id} ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Submissions that are the organization has submitted"
  }

  measure: number_checked_submissions {
    type: count_distinct
    sql: case when ${is_checked} then ${legal_entity_document_submissions_id} end ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Submissions that deel has already checked"
  }

  measure: number_submissions_on_time {
    type: count_distinct
    sql: case when ${was_uploaded_in_time} then ${legal_entity_document_submissions_id} end ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Submissions that are the organization has submitted on time"
  }

  measure: number_approved_submissions {
    type: count_distinct
    sql: case when ${status} = 'APPROVED' then ${legal_entity_document_submissions_id} end ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Submissions that the organization has submitted and are approved"
  }

  measure: number_rejected_submissions {
    type: count_distinct
    sql: case when ${status} = 'REJECTED' then ${legal_entity_document_submissions_id} end ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Submissions that the organization has submitted and were rejected"
  }

  measure: percentage_approved_submissions {
    value_format_name:  percent_0
    sql: ${number_approved_submissions} / ${number_submissions} ;;
    drill_fields: [detail*]
    description: "Measure for the Percentage of submissions that were approved"
  }

  measure: percentage_rejected_submissions {
    value_format_name:  percent_0
    sql: ${number_rejected_submissions} / ${number_submissions} ;;
    drill_fields: [detail*]
    description: "Measure for the Percentage of submissions that were rejected"
  }

  measure: percentage_submissions_on_time {
    value_format_name:  percent_0
    sql: ${number_submissions_on_time} / ${number_submissions} ;;
    drill_fields: [detail*]
    description: "Measure for the Percentage of submissions that were submitted on time"
  }

  measure: average_days_to_upload {
    value_format_name: decimal_1
    type: average
    sql: ${days_to_upload} ;;
    drill_fields: [detail*]
    description: "Average Number of days that it takes companies to submit a document"
  }

  measure: average_days_to_check {
    value_format_name: decimal_1
    type: average
    sql: ${days_to_check} ;;
    drill_fields: [detail*]
    description: "Average Number of days that it takes deel to check a submitted document"
  }

}
