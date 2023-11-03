
include: "/looker/views/dbt_product/base/rpt_organization_document_summary.view.lkml"
view: +rpt_organization_document_summary {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [organization_id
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

  measure: sum_total_submitted_documents {
    type: sum
    sql: ${total_submitted_documents} ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Submitted Documents"
  }

  measure: sum_total_approved_documents {
    type: sum
    sql: ${total_approved_documents} ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Approved Documents"
  }

  measure: number_organizations_all_documents_submitted {
    type: count_distinct
    sql: case when ${are_all_documents_submitted} = true then ${organization_id} end ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Organizations that have submitted all documents"
  }

  measure: number_organizations_all_documents_approved {
    type: count_distinct
    sql: case when ${are_all_documents_approved} = true then ${organization_id} end ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Organizations that have submitted all documents and they got approved"
  }


}
