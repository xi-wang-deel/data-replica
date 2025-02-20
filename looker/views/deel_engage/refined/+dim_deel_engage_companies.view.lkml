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
    ]
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{



#}

#################
#--- MEASURES ---#
#################

#{

  measure: count_distinct_company_id {
    label: "Count distinct - Organizations"
    type: count_distinct
    sql: ${company_id} ;;
    drill_fields: [detail*]
    description: "Count distinct Zavvy companies"
  }


  measure: count_distinct_deel_organizations {
    label: "Count distinct - Deel Organization IDs"
    type: count_distinct
    sql: ${deel_organization_id} ;;
    drill_fields: [detail*]
    description: "Count distinct Zavvy companies with corresponding Deel organization ids"
  }

  measure: avg_days_to_first_assignment {
    label: "Avg Days to First Assignment"
    type: average
    sql: ${TABLE}.days_to_first_assignment ;;
    value_format: "0.#"
    filters: [days_to_first_assignment: ">0"]
    description: "The average number of days from engage enabled to the first assignment"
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

#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}
