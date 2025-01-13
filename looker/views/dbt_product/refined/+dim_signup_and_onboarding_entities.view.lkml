include: "/looker/views/dbt_product/base/dim_signup_and_onboarding_entities.view.lkml"
view: +dim_signup_and_onboarding_entities {

#### There are many commentted out metrics as the onboarding product analytics team is working on refactoring the core model for this view

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [entity_id
    ]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{

  # dimension: minutes_in_onboarding_organization {
  #   type: number
  #   sql: datediff(minute,${organization_created_at_raw},${global_payroll_onboarding_completed_at_raw}) ;;
  #   description: "How many minutes it took the organization to complete the gp onboarding of the entity since org creation"
  # }

  dimension: minutes_in_onboarding_entity {
    type: number
    sql: datediff(minute,${product_payroll_activation_completed_at_raw},${product_global_payroll_completed_at_raw}) ;;
    description: "How many minutes it took the organization to complete the gp onboarding of the entity since global payroll was activated"
  }

#}

#######################
#  CUSTOM MEASURES  #
#######################

  # measure: total_organizations {
  #   type: count_distinct
  #   sql: ${organization_id} ;;
  #   drill_fields: [detail*]
  # }

  measure: total_entities {
    type: count_distinct
    sql: ${entity_id} ;;
    drill_fields: [detail*]
  }

##### SIGNUP Metrics #####

##### ONBOARDING METRICS #####


## Base Metrics

  # measure: count_organization_gp_onboarding_completions {
  #   label: "Count Organization Onboarding completions"
  #   type: count_distinct
  #   sql:  case when ${global_payroll_onboarding_completed_at_date} is not null then ${organization_id} end ;;
  # }

  measure: count_entity_gp_onboarding_completions {
    label: "Count Entity Onboarding completions"
    type: count_distinct
    sql:  case when ${product_global_payroll_completed_at_raw} is not null then ${entity_id} end ;;
  }

  # measure: AVG_days_in_onboarding_organization {
  #   type: average
  #   value_format: "0.00"
  #   sql: ${minutes_in_onboarding_organization}/1440 ;;
  # }

  # measure: median_days_in_onboarding_organization {
  #   type: median
  #   value_format: "0.00"
  #   sql: ${minutes_in_onboarding_organization}/1440 ;;
  # }

  measure: AVG_days_in_onboarding_entity {
    type: average
    value_format: "0.00"
    sql: ${minutes_in_onboarding_entity}/1440 ;;
  }

  measure: median_days_in_onboarding_entity {
    type: median
    value_format: "0.00"
    sql: ${minutes_in_onboarding_entity}/1440 ;;
  }

## Ratio Metrics

  # measure: organizations_total_onboarded_out_of_total_created {
  #   label: "Total Onboarded over Total Created Orgs"
  #   type: number
  #   value_format_name: percent_0
  #   sql:  ${count_organization_gp_onboarding_completions} / nullif(${total_organizations},0);;
  # }

  measure: entities_total_onboarded_out_of_total_created {
    label: "Total Onboarded over Total Created Entities"
    type: number
    value_format_name: percent_0
    sql:  ${count_entity_gp_onboarding_completions} / nullif(${total_entities},0);;
  }

}
