include: "../base/fact_legal_entity_document_requests.view.lkml"
view: +fact_legal_entity_document_requests {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [legal_entity_id,
      legal_entity_document_requirements_name,
      status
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

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

  measure: number_submissions {
    type: count_distinct
    sql: case when ${submitted_at_date} is not null then concat(${legal_entity_document_requirements_name}, ${legal_entity_id}, ${status}) end ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Submissions"
  }

  measure: number_requests {
    type: count_distinct
    sql: case when ${legal_entity_document_requirements_name} is not null then concat(${legal_entity_document_requirements_name}, ${legal_entity_id}, ${status}) end ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Requests"
  }

  measure: number_approved_submissions {
    type: count_distinct
    sql: case when ${status} = 'APPROVED' then concat(${legal_entity_document_requirements_name}, ${legal_entity_id}, ${status}) end ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Submissions that were approved"
  }



}
