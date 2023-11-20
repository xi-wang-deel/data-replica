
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


}
