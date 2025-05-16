view: dim_worker_document_requirements_breakdown {
  sql_table_name:
   -- if dev -- dev_analytics.onboarding.dim_worker_document_requirements_breakdown
   -- if prod -- analytics.onboarding.dim_worker_document_requirements_breakdown
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:05/12/25;;
## Updated date:05/12/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    primary_key: yes
    description: "Unique Id for the record"
  }

  dimension: worker_document_requirement_id {
    type: number
    sql: ${TABLE}.worker_document_requirement_id ;;
    description: "Unique Id for the document requirement"
  }

  dimension: hiring_type {
    type: string
    sql: ${TABLE}.hiring_type ;;
    description: "What contract type the document is requested for"
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
    description: "What country the document is requested for"
  }

#}

##################
#---MEASURES---#
##################

  measure: number_custom_documents {
    type: count_distinct
    sql: ${TABLE}.worker_document_requirement_id ;;
    description: "Measure for number of Custom Documents"
  }


}
