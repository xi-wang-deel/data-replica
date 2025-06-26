include: "../base/eor_amendment_flows.view.lkml"

view: +eor_amendment_flows {

##################
#---VIEW ADMIN---#
##################

## Owner: Hannah Webb
## Created date: 2025-06-25
## Updated date: 2025-06-25
## Description: Expand on EOR Amendments Flows base view.



##################
#---PARAMETERS---#
##################

#{ -- this enables to expand/collapse the code inside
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

## Dimensions

  dimension: minutes_between_amendment_submission_and_sent_to_employee {
    type: duration_minute
    sql_start: COALESCE(
          ${eor_amendment_flows.amendment_submitted_by_client_timestamp_time},
          ${eor_amendment_flows.created_at_time}
        ) ;;
    sql_end: ${eor_amendment_flows.amendment_ea_sent_to_employee_first_timestamp_time} ;;
    label: "Minutes Between Amendment Submission and Sent to Employee"
    description: "Time in minutes between amendment submission (or creation) and sent to employee. Used for HRX SLA performance management."
    group_label: "HRX SLA Performance Management"
  }

  dimension: hours_between_amendment_submission_and_sent_to_employee {
    type: duration_hour
    sql_start: COALESCE(
          ${eor_amendment_flows.amendment_submitted_by_client_timestamp_time},
          ${eor_amendment_flows.created_at_time}
        ) ;;
    sql_end: ${eor_amendment_flows.amendment_ea_sent_to_employee_first_timestamp_time} ;;
    label: "Hours Between Amendment Submission and Sent to Employee"
    description: "Time in hours between amendment submission (or creation) and sent to employee. Used for HRX SLA performance management."
    group_label: "HRX SLA Performance Management"
  }

  dimension: days_between_amendment_submission_and_sent_to_employee {
    type: duration_day
    sql_start: COALESCE(
          ${eor_amendment_flows.amendment_submitted_by_client_timestamp_time},
          ${eor_amendment_flows.created_at_time}
        ) ;;
    sql_end: ${eor_amendment_flows.amendment_ea_sent_to_employee_first_timestamp_time} ;;
    label: "Days Between Amendment Submission and Sent to Employee"
    description: "Time in days between amendment submission (or creation) and sent to employee. Used for HRX SLA performance management."
    group_label: "HRX SLA Performance Management"
  }



#}

#################
#--- MEASURES ---#
#################

#{

## Measures

# — Minutes —
  measure: avg_minutes_between_amendment_submission_and_sent_to_employee {
    label: "Avg Minutes Between Submission and Sent"
    type: average
    sql: ${minutes_between_amendment_submission_and_sent_to_employee} ;;
    description: "Average time in minutes between amendment submission and sent to employee. Used for HRX SLA performance management."
    group_label: "HRX SLA Performance Management"
  }

  measure: median_minutes_between_amendment_submission_and_sent_to_employee {
    label: "Median Minutes Between Submission and Sent"
    type: median
    sql: ${minutes_between_amendment_submission_and_sent_to_employee} ;;
    description: "Median time in minutes between amendment submission and sent to employee. Used for HRX SLA performance management."
    group_label: "HRX SLA Performance Management"
  }

  measure: p95_minutes_between_amendment_submission_and_sent_to_employee {
    label: "P95 Minutes Between Submission and Sent"
    type: percentile
    sql: ${minutes_between_amendment_submission_and_sent_to_employee} ;;
    percentile: 95
    description: "95th percentile of time in minutes between amendment submission and sent to employee. Used for HRX SLA performance management."
    group_label: "HRX SLA Performance Management"
  }

# — Hours —
  measure: avg_hours_between_amendment_submission_and_sent_to_employee {
    label: "Avg Hours Between Submission and Sent"
    type: average
    sql: ${hours_between_amendment_submission_and_sent_to_employee} ;;
    description: "Average time in hours between amendment submission and sent to employee. Used for HRX SLA performance management."
    group_label: "HRX SLA Performance Management"
  }

  measure: median_hours_between_amendment_submission_and_sent_to_employee {
    label: "Median Hours Between Submission and Sent"
    type: median
    sql: ${hours_between_amendment_submission_and_sent_to_employee} ;;
    description: "Median time in hours between amendment submission and sent to employee. Used for HRX SLA performance management."
    group_label: "HRX SLA Performance Management"
  }

  measure: p95_hours_between_amendment_submission_and_sent_to_employee {
    label: "P95 Hours Between Submission and Sent"
    type: percentile
    sql: ${hours_between_amendment_submission_and_sent_to_employee} ;;
    percentile: 95
    description: "95th percentile of time in hours between amendment submission and sent to employee. Used for HRX SLA performance management."
    group_label: "HRX SLA Performance Management"
  }

# — Days —
  measure: avg_days_between_amendment_submission_and_sent_to_employee {
    label: "Avg Days Between Submission and Sent"
    type: average
    sql: ${days_between_amendment_submission_and_sent_to_employee} ;;
    description: "Average time in days between amendment submission and sent to employee. Used for HRX SLA performance management."
    group_label: "HRX SLA Performance Management"
  }

  measure: median_days_between_amendment_submission_and_sent_to_employee {
    label: "Median Days Between Submission and Sent"
    type: median
    sql: ${days_between_amendment_submission_and_sent_to_employee} ;;
    description: "Median time in days between amendment submission and sent to employee. Used for HRX SLA performance management."
    group_label: "HRX SLA Performance Management"
  }

  measure: p95_days_between_amendment_submission_and_sent_to_employee {
    label: "P95 Days Between Submission and Sent"
    type: percentile
    sql: ${days_between_amendment_submission_and_sent_to_employee} ;;
    percentile: 95
    description: "95th percentile of time in days between amendment submission and sent to employee. Used for HRX SLA performance management."
    group_label: "HRX SLA Performance Management"
  }



#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
