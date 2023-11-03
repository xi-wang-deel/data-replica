view: rpt_organization_document_summary {
  sql_table_name: dbt_deel_public.rpt_organization_document_summary ;;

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
    fields: [organization_id
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "unique identifier of the organization"
  }

  dimension: total_submitted_documents {
    type: number
    sql: ${TABLE}.total_submitted_documents ;;
    description: "Total number of documents submitted by the organization"
  }

  dimension: total_approved_documents {
    type: number
    sql: ${TABLE}.total_approved_documents ;;
    description: "Total number of documents submitted by the organization that were approved"
  }

  dimension: total_required_documents {
    type: number
    sql: ${TABLE}.total_required_documents ;;
    description: "Total number of documents required from the organization"
  }

  dimension: are_all_documents_submitted {
    type: yesno
    sql: ${TABLE}.are_all_documents_submitted ;;
    description: "True if the number of required documents is the same as the number of submitted documents"
  }

  dimension: are_all_documents_approved {
    type: yesno
    sql: ${TABLE}.are_all_documents_approved ;;
    description: "True if the number of required documents is the same as the number of approved documents"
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
