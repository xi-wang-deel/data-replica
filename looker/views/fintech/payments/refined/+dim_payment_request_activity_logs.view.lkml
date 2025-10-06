include: "../base/dim_payment_request_activity_logs.view.lkml"
view: +dim_payment_request_activity_logs {


##################
#---VIEW ADMIN---#
##################

## Owner:'Vishal Gandhi' ;;
## Created date: 2025-05-22 ;;
## Updated date: 2025-06-03 ;;
## Description: 'This view contains information about template mappings and whether the GP entities have a bank file template mapping request created and their status' ;;


##################
#---PARAMETERS---#
##################

#{

#}

############
#---SETS---#
############

#{

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

#}

  #################
  #---MEASURES----#
  #################

  measure: payment_creation_failed {
    type: count_distinct
    sql: ${payment_request_id} ;;
    filters: [action: "PAYMENT_CREATION_FAILED"]
    description: "Distinct count of payment requests that failed during creation"
  }

  measure: total_payment_requests {
    type: count_distinct
    sql: ${payment_request_id} ;;
    description: "Total distinct payment requests seen in the activity logs"
  }

  measure: payment_creation_error {
    type: number
    sql: CASE
           WHEN ${total_payment_requests} = 0 THEN NULL
           ELSE 1.0 * ${payment_creation_failed} / ${total_payment_requests}
         END ;;
    value_format_name: "percent_2"
    description: "Share of requests that failed during creation"
  }

############################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
############################################

#{
#}

}
