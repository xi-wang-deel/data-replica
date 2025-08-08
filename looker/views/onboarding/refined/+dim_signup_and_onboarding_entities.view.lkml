include: "../base/dim_signup_and_onboarding_entities.view.lkml"
view: +dim_signup_and_onboarding_entities {

#### There are many commentted out metrics as the onboarding product analytics team is working on refactoring the core model for this view

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [legal_entity_id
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

  measure: total_entities {
    type: count_distinct
    sql: ${legal_entity_id} ;;
    drill_fields: [detail*]
  }

  measure: total_gp_onboarded_entities {
    type: count_distinct
    sql: ${legal_entity_id} ;;
    filters: [is_global_payroll_completed: "yes"]
    drill_fields: [detail*]
  }

  measure: total_peo_onboarded_entities {
    type: count_distinct
    sql: ${legal_entity_id} ;;
    filters: [is_peo_post_activation_completed: "yes"]
    drill_fields: [detail*]
  }

##### SIGNUP Metrics #####

##### ONBOARDING METRICS #####


## Base Metrics

  measure: count_entity_gp_onboarding_completions {
    label: "Count Entity Onboarding completions"
    type: count_distinct
    sql:  case when ${global_payroll_completed_at_raw} is not null then ${legal_entity_id} end ;;
  }

  measure: AVG_days_in_onboarding_entity {
    type: average
    value_format: "0.00"
    sql: ${minutes_in_global_payroll}/1440 ;;
  }

  measure: median_days_in_onboarding_entity {
    type: median
    value_format: "0.00"
    sql: ${minutes_in_global_payroll}/1440 ;;
  }

  measure: AVG_days_in_peo_entity {
    type: average
    value_format: "0.00"
    sql: ${minutes_in_peo_post_activation}/1440 ;;
  }

  measure: median_days_in_peo_entity {
    type: median
    value_format: "0.00"
    sql: ${minutes_in_peo_post_activation}/1440 ;;
  }

}
