include: "../base/fact_requisition_activity.view.lkml"

view: +fact_requisition_activity {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:21/04/25;;
## Updated date:21/04/24;;
## Description: 'This view consolidates main data points that exists at Requisition granularity for each given calendar day';;

#}


##################
#---PARAMETERS---#
##################

#{


#}

#########################
#---CUSTOM MEASURES---#
#########################

#{

  measure: count_requisitions {
    type: count_distinct
    label: "# Requisitions"
    group_label: "Candidates measures"
    description: "Total number of requisitions"
    sql: ${TABLE}.REQUISITION_ID ;;
  }

  measure: count_of_candidates_on_date {
    type: sum
    label: "# Candidates on date"
    group_label: "Candidates measures"
    description: "Total number of candidates"
    sql: ${TABLE}.COUNT_OF_CANDIDATES_ON_DATE ;;
  }

  measure: count_of_candidates_w_active_contracts_on_date {
    type: sum
    label: "# Candidates with active contracts on date"
    group_label: "Candidates measures"
    description: "Total number of candidates with active contracts"
    sql: ${TABLE}.COUNT_OF_CANDIDATES_W_ACTIVE_CONTRACTS_ON_DATE ;;
  }


#}

}
