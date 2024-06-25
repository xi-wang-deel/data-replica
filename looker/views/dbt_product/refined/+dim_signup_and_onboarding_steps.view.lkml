include: "/looker/views/dbt_product/base/dim_signup_and_onboarding_steps.view.lkml"
view: +dim_signup_and_onboarding_steps {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [profile_id,
            profile_type,
            current_step,
            current_step_completed_datetime_raw,
            previous_step_completed_datetime_raw,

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



measure: count {
  type: count
  drill_fields: []
}

measure: avg_minutes_spent_at_each_step {
  type: average
  value_format: "0"
  sql: ifnull(${minutes_spent_at_each_step},0);;
  drill_fields: [detail*]
}

measure: median_minutes_spent_at_each_step {
  type: median
  value_format: "0"
  sql: ifnull(${minutes_spent_at_each_step},0);;
  drill_fields: [detail*]
}

measure: total_minutes_spent_in_the_funnel {
  type: sum
  value_format: "0"
  sql: ifnull(${minutes_spent_at_each_step},0);;
  drill_fields: [detail*]
}

measure: avg_minutes_spent_in_the_funnel {
  type: number
  value_format: "0"
  sql: ifnull((sum(${minutes_spent_at_each_step})/count(distinct ${profile_id})),0);;
  drill_fields: [detail*]
}

measure: Total_profiles{
  type: count_distinct
  sql: ${profile_id} ;;
  drill_fields: [detail*]
}

measure: profiles_completed_signup{
  type: count_distinct
  sql: case when ${current_step} = 'PROFILE_COMPLETED' then ${profile_id} end ;;
  drill_fields: [detail*]
}

measure: profiles_completed_onboarding{
  type: count_distinct
  sql: case when ${current_step} = 'ONBOARDING_COMPLETED' then ${profile_id} end ;;
  drill_fields: [detail*]
}

measure: profiles_completed_onboarding_ratio{
  type: number
  value_format: "0.0%"
  sql: ${profiles_completed_onboarding} / nullif(${Total_profiles},0) ;;
  drill_fields: [detail*]
}

measure: profiles_completed_signup_ratio{
  type: number
  value_format: "0.0%"
  sql: ${profiles_completed_signup} / nullif(${Total_profiles},0) ;;
  drill_fields: [detail*]
}

}
