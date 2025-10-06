include: "../base/time_off_requests.view.lkml"

view: +time_off_requests {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LEONARDO RABAJOLI' ;;
## Created date:30/01/25;;
## Updated date:30/01/25;;
## Description:'';;

#}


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

  dimension: days_to_approve_request {
    type: duration_day
    sql_start: ${created_date} ;;
    sql_end: ${approved_at_date} ;;
  }

  dimension: is_start_or_end_date_half_day {
    type: yesno
    sql:is_integer(${time_off_request_amount}) ;;
    description: "Flag indicating whether start or end date is a half day."
  }
#{



#}

#################
#--- MEASURES ---#
#################

#{

  measure: average_days_to_approve_request {
    type: average
    value_format: "0.00"
    sql: ${days_to_approve_request}  ;;
  }

  measure: total_days_requested {
    type: sum
    sql: ${time_off_request_amount} ;;
    drill_fields: [time_off_id, recipient_profile_id, requestor_profile_id, created_date, type, time_off_description, count_time_off_requests, time_off_request_amount, total_days_requested]
    description: "Sum of days requested"
  }

  measure: total_days_granted {
    type: sum
    sql: ${time_off_granted_amount} ;;
    drill_fields: [time_off_id, recipient_profile_id, requestor_profile_id, created_date, type, time_off_description, count_time_off_requests, time_off_request_amount, total_days_requested]
    description: "Sum of days granted"
  }

  measure: count_time_off_requests {
    type: count_distinct
    sql: ${time_off_id} ;;
    drill_fields: [time_off_id, recipient_profile_id,  requestor_profile_id, created_date, type, time_off_description, count_time_off_requests, time_off_request_amount, total_days_requested]
    description: "Total number of time off requests"
  }

#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
