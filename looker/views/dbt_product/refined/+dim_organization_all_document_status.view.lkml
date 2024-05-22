include: "/looker/views/dbt_product/base/dim_organization_all_document_status.view.lkml"
view: +dim_organization_all_document_status {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [legal_entity_id,
      legal_entity_country,
      legal_entity_name,
      organization_id,
      organization_name,
      document_name,
      document_compliance_status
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

  measure: number_submissions {
    type: count_distinct
    sql: case when ${submitted_at_date} is not null then concat(${document_name}, ${legal_entity_id}, ${document_compliance_status}) end ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Submissions"
  }

  measure: number_requests {
    type: count_distinct
    sql: case when ${requested_at_date} is not null then concat(${document_name}, ${legal_entity_id}, ${document_compliance_status}) end ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Requests"
  }

  measure: number_approved_submissions {
    type: count_distinct
    sql: case when ${document_compliance_status} = 'APPROVED' then concat(${document_name}, ${legal_entity_id}, ${document_compliance_status}) end ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Submissions that were approved"
  }



}
