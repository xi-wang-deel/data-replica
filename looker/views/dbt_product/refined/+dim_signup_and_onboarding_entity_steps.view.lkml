include: "/looker/views/dbt_product/base/dim_signup_and_onboarding_entity_steps.view.lkml"
view: +dim_signup_and_onboarding_entity_steps {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [organization_id,
      entity_id,
      profile_type,
      previous_step,
      checklist_type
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

  measure: avg_minutes_spent_at_each_step {
    type: average
    value_format: "0"
    sql: ${minutes_spent_at_each_step};;
  }

  measure: median_minutes_spent_at_each_step {
    type: median
    value_format: "0"
    sql: ${minutes_spent_at_each_step};;
  }

  measure: total_minutes_spent_in_the_funnel {
    type: sum
    value_format: "0"
    sql: ${total_time_spent_on_all_steps};;
  }

  measure: avg_minutes_spent_in_the_funnel {
    type: number
    value_format: "0"
    sql: (sum(${minutes_spent_at_each_step})/count(distinct ${organization_id}));;
  }

  measure: Total_organizations{
    type: count_distinct
    sql: ${organization_id} ;;
  }

  measure: Total_entities{
    type: count_distinct
    sql: ${entity_id} ;;
  }

}
