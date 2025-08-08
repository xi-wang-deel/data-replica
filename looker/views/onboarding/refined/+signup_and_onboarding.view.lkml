include: "../base/signup_and_onboarding.view.lkml"
view: +signup_and_onboarding {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [profile_id,
             profile_type,
             onboarding_completed_datetime_raw,
             is_signup_completed,
             is_onboarding_completed,
             is_activation_completed
    ]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{

######## MEASURES #########

  measure: count {
    type: count
  }

  measure: total_profiles {
    type: count_distinct
    sql: ${profile_id} ;;
    drill_fields: [detail*]
  }

  measure: count_signup_completion {
    type: count_distinct
    sql:
      case
        when ${is_signup_completed} = true
          then ${profile_id} end;;
    drill_fields: [detail*]
  }

  measure: count_profiles_activation {
    type: count_distinct
    sql:
      case
      when ${is_activation_completed} = true
        then ${profile_id} end;;
    drill_fields: [detail*]
  }

#}

#######################
#  CUSTOM MEASURES  #
#######################

  measure: signup_completion_pctg {
    type: number
    description: "Percent of users who completed signup out of those who started the signup process"
    value_format_name: percent_2
    sql: div0(${count_signup_completion}, ${total_profiles}) ;;
  }

  measure: count_onboarding_csat {
    label: "Count Onboarding CSATs"
    type: count_distinct
    sql:  ${onboarding_csat_review_id} ;;
  }

  measure: count_onboarding_completions {
    label: "Count Onboarding completions"
    type: count_distinct
    sql:  case when ${onboarding_completed_datetime_date} is not null then ${profile_id} end ;;
  }

  measure: avg_days_in_onboarding {
    type: average
    value_format: "0.0"
    sql:  ${onboarding_minutes_start_to_finish}/1440 ;;
  }

  measure: median_days_in_onboarding {
    type: median
    value_format: "0.0"
    sql:  ${onboarding_minutes_start_to_finish}/1440 ;;
  }

  measure: avg_minutes_in_signup {
    type: average
    value_format: "0.0"
    sql:  ${signup_minutes_start_to_finish}/1440 ;;
  }

  measure: median_minutes_in_signup {
    type: average
    value_format: "0.0"
    sql:  ${signup_minutes_start_to_finish}/1440 ;;
  }

  measure: onboarding_completion_pctg {
    label: "Total Onboarded over Total Created"
    type: number
    value_format_name: percent_0
    sql:  div0(${count_onboarding_completions} , ${total_profiles});;
  }

  measure: count_completed_signup_not_started_onboarding{
    label: "Profiles which completed signup but not started the Onboarding"
    type: count_distinct
    sql: case when ${completed_signup_no_onboarding_started} = 'yes' then ${profile_id} end ;;
  }

}
