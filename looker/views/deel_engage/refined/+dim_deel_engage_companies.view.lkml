include: "../base/dim_deel_engage_companies.view.lkml"

view: +dim_deel_engage_companies {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PENKO_ATANASCHEV' ;;
## Created date:06/04/24;;
## Updated date:06/04/24;;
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

  set: detail {
    fields: [
      organization_id,
      engage_enabled_date_date,
      churn_date_date,
      churned_before_success_handoff
    ]
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension_group: activated_after_signed {
    type: duration
    intervals: [week, month, year]
    sql_start: ${TABLE}.engage_enabled_date ;;
    sql_end: ${TABLE}.org_activated_date;;
  }


#}

#################
#--- MEASURES ---#
#################

#{

  measure: count_distinct_company_id {
    label: "Count distinct - Organizations"
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "Count distinct Zavvy companies"
  }

  measure: avg_days_to_first_assignment {
    label: "Avg Days to First Assignment"
    type: average
    sql: ${TABLE}.days_to_first_assignment ;;
    value_format: "0.#"
    filters: [days_to_first_assignment: ">0"]
    description: "The average number of days from engage enabled to the first assignment"
  }

  measure: avg_days_first_to_tenth_assignment {
    label: "Avg Days 1st to 10th Assignment"
    type: average
    sql: ${days_1st_to_10th_assignment} ;;
    value_format: "0.#"
    filters: [days_1st_to_10th_assignment: ">0"]
    description: "The average number of days from 1st to 10th assignment"
  }

  measure: avg_days_tenth_to_fiftieth_assignment {
    label: "Avg Days 10th to 50th Assignment"
    type: average
    sql: ${days_10th_to_50th_assignment} ;;
    value_format: "0.#"
    filters: [days_10th_to_50th_assignment: ">0"]
    description: "The average number of days from 10th to 50th assignment"
  }

  measure: avg_days_to_first_goal_assignment {
    label: "Avg Days to First Goal Assignment"
    type: average
    sql: ${TABLE}.days_to_first_assignment ;;
    value_format: "0.#"
    filters: [days_to_first_goal_assignment: ">0"]
    description: "The average number of days from engage enabled to the first assignment"
  }

  measure: avg_days_to_first_survey_assignment {
    label: "Avg Days to First Survey Assignment"
    type: average
    sql: ${TABLE}.days_to_first_survey_assignment ;;
    value_format: "0.#"
    filters: [days_to_first_survey_assignment: ">0"]
    description: "The average number of days from engage enabled to the first survey assignment"
  }

  measure: avg_days_to_first_review_assignment {
    label: "Avg Days to First Review Assignment"
    type: average
    sql: ${TABLE}.days_to_first_review_assignment ;;
    value_format: "0.#"
    filters: [days_to_first_review_assignment: ">0"]
    description: "The average number of days from engage enabled to the first review assignment"
  }

  measure: avg_days_to_first_journey_assignment {
    label: "Avg Days to First Journey Assignment"
    type: average
    sql: ${TABLE}.days_to_first_journ_assignment ;;
    value_format: "0.#"
    filters: [days_to_first_journey_assignment: ">0"]
    description: "The average number of days from engage enabled to the first journey assignment"
  }

  measure: avg_days_to_first_career_assignment {
    label: "Avg Days to First Career Assignment"
    type: average
    sql: ${TABLE}.days_to_first_career_assignment ;;
    value_format: "0.#"
    filters: [days_to_first_career_assignment: ">0"]
    description: "The average number of days from engage enabled to the first career assignment"
  }

  measure: avg_days_worker_to_assignment {
    label: "Avg Days Worker to Assignment"
    type: average
    sql: ${TABLE}.days_worker_to_assignment ;;
    value_format: "0.#"
    filters: [days_worker_to_assignment: ">0"]
    description: "The average number of days between the first active worker and first assignment"
  }

  measure: avg_days_enabled_to_worker {
    label: "Avg Days Enabled to Worker"
    type: average
    sql: ${TABLE}.days_enabled_to_worker ;;
    value_format: "0.#"
    filters: [days_enabled_to_worker: ">0"]
    description: "The average number of days between engage enabled and the first activated worker"
  }

  measure: avg_days_start_to_enabled {
    label: "Avg Days Start to Enabled"
    type: average
    sql: ${TABLE}.days_start_to_enabled ;;
    value_format: "0.#"
    filters: [days_start_to_enabled: ">0"]
    description: "The average number of days between the product start date and engage enabled date"
  }

  measure: avg_days_signed_to_start {
    label: "Avg Days Signed to Start"
    type: average
    sql: ${TABLE}.days_signed_to_start ;;
    value_format: "0.#"
    filters: [days_signed_to_start: ">0"]
    description: "The average number of days between the order form signed date and the product start date"
  }

  measure: avg_days_first_worker_to_activate {
    label: "Avg Days First Worker to Activate"
    type: average
    sql: ${TABLE}.days_first_worker_to_activated ;;
    value_format: "0.#"
    filters: [days_signed_to_start: ">0"]
    description: "The average number of days between the first worker added to 30% of committed seats activated"
  }

  measure: avg_days_to_adopted {
    label: "Avg Days to Org Adopted"
    type: average
    sql: ${TABLE}.days_to_adopted_timestamp ;;
    value_format: "0.#"
    filters: [days_to_adopted_timestamp: ">0"]
    description: "The average number of days from engage enabled to the adoption timestamp i.e. 30% of workers each with an assignment"
  }


#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}
