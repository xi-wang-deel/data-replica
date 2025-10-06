include: "../base/dim_signup_and_onboarding_organizations.view.lkml"
view: +dim_signup_and_onboarding_organizations {

#### There are many commented out metrics as the onboarding product analytics team is working on refactoring the core model for this view


##################
#------SETS------#
##################

#{
  set: detail {
    fields: [organization_id,
      onboarding_completed_at_date,
      first_paid_invoice_at_date
    ]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{

  dimension: days_to_activate {
    type: number
    sql: datediff('days', ${organization_created_at_raw}, ${first_paid_invoice_at_raw}) ;;
  }

  dimension: days_to_deel_hr_activation {
    type: number
    sql: datediff('days', ${organization_created_at_raw}, ${hris_activation_list_completed_at_raw}) ;;
  }

  dimension: days_to_onboarding {
    type: number
    sql: datediff('days', ${organization_created_at_raw}, ${onboarding_completed_at_raw}) ;;
  }

  dimension: is_signup_completed {
    type: yesno
    sql: ${signup_completed_at_date} is not null ;;
  }

#}

#######################
#  CUSTOM MEASURES  #
#######################

  measure: total_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
  }

##### SIGNUP Metrics #####

  measure: count_signup_completions {
    label: "Count Signup completions"
    type: count_distinct
    sql:  case when ${signup_completed_at_date} is not null then ${organization_id} end ;;
  }

  measure: total_signedup__out_of_total_created {
    label: "Total Signed-up over Total Created Orgs"
    type: number
    value_format_name: percent_0
    sql:  ${count_signup_completions} / nullif(${total_organizations},0);;
  }

##### ONBOARDING METRICS #####

  measure: count_onboarding_completions {
    label: "Count Onboarding completions"
    type: count_distinct
    sql:  case when ${onboarding_completed_at_date} is not null then ${organization_id} end ;;
  }

  measure: count_perfect_onboarding_completions {
    label: "Count Perfect Onboarding completions"
    type: count_distinct
    sql:  case when ${onboarding_completed_at_date} is not null and ${has_perfect_onboarding} then ${organization_id} end ;;
  }

  measure: AVG_days_in_onboarding {
    type: average
    value_format: "0.00"
    sql: ${minutes_in_onboarding}/1440 ;;
  }

  measure: median_days_in_onboarding {
    type: median
    value_format: "0.00"
    sql: ${minutes_in_onboarding}/1440 ;;
  }

## Ratio Metrics

  measure: total_onboarded_out_of_total_created {
    label: "Total Onboarded over Total Created Orgs"
    type: number
    value_format_name: percent_0
    sql:  ${count_onboarding_completions} / nullif(${total_organizations},0);;
  }

  measure: total_onboarded_out_of_total_signed_up {
    label: "Total Onboarded over Total Signed up"
    type: number
    value_format_name: percent_0
    sql:  ${count_onboarding_completions} / nullif(${count_signup_completions},0);;
  }

##### ACTIVATION Metrics #####

## Base Metrics

  measure: count_activation_completions {
    label: "Count Activation Completions"
    type: count_distinct
    sql:  case when ${first_paid_invoice_at_date} is not null then ${organization_id} end ;;
  }

  measure: AVG_days_to_activate {
    type: average
    value_format: "0.00"
    sql: ${days_to_activate} ;;
  }

  measure: median_days_to_activate {
    type: median
    value_format: "0.00"
    sql: ${days_to_activate} ;;
  }

## Ratio Metrics

  measure: total_activated_out_of_total_created {
    label: "Total Activated over Total Created Orgs"
    type: number
    value_format_name: percent_0
    sql:  ${count_activation_completions} / nullif(${total_organizations},0);;
  }

  measure: total_activatedd__out_total_onboarded_completions {
    label: "Total Activated over Total Onboarded Completions"
    type: number
    value_format_name: percent_0
    sql:  ${count_activation_completions} / nullif(${count_onboarding_completions},0);;
  }

  ##### DEEL HR METRICS #####


## Base Metrics

  measure: count_deel_hr_activation_completions {
    label: "Count Deel HR Activation completions"
    type: count_distinct
    sql:  case when ${hris_activation_list_completed_at_raw} is not null then ${organization_id} end ;;
  }

  measure: AVG_days_to_deel_hr_activation {
    type: average
    value_format: "0.00"
    sql: ${days_to_deel_hr_activation} ;;
  }

  measure: median_days_to_deel_hr_activation {
    type: median
    value_format: "0.00"
    sql: ${days_to_deel_hr_activation} ;;
  }

}
