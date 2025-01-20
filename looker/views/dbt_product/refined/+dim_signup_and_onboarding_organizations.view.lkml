include: "/looker/views/dbt_product/base/dim_signup_and_onboarding_organizations.view.lkml"
view: +dim_signup_and_onboarding_organizations {

#### There are many commentted out metrics as the onboarding product analytics team is working on refactoring the core model for this view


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

  dimension: days_to_deel_hr {
    type: number
    sql: datediff('days', ${organization_created_at_raw}, ${hris_completed_at_raw}) ;;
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

## Base Metrics

  measure: count_signup_completions {
    label: "Count Signup completions"
    type: count_distinct
    sql:  case when ${signup_completed_at_date} is not null then ${organization_id} end ;;
  }

  measure: count_signup_completions_30day_after_creation {
    label: "Count Signup Completions - 30 days after Creation"
    type: count_distinct
    sql:  case when datediff(minute,${organization_created_at_raw},${signup_completed_at_raw}) > 0 and datediff(minute,${organization_created_at_raw},${signup_completed_at_raw}) <= 43200 then ${organization_id} end ;;
  }

  measure: count_signup_completions_60day_after_creation {
    label: "Count Signup Completions - 60 days after Creation"
    type: count_distinct
    sql:  case when datediff(minute,${organization_created_at_raw},${signup_completed_at_raw}) > 0 and datediff(minute,${organization_created_at_raw},${signup_completed_at_raw}) <= 86400 then ${organization_id} end ;;
  }

## Ratio Metrics

  measure: total_signedup__out_of_total_created {
    label: "Total Signed-up over Total Created Orgs"
    type: number
    value_format_name: percent_0
    sql:  ${count_signup_completions} / nullif(${total_organizations},0);;
  }

  measure: total_signedup_30days_out_total_created {
    label: "Total Signed up in 30 days over Total Created Orgs"
    type: number
    value_format_name: percent_0
    sql:  ${count_signup_completions_30day_after_creation} / nullif(${total_organizations},0);;
  }

  measure: total_signedup_60days_out_total_created {
    label: "Total Signed up in 60 days over Total Created Orgs"
    type: number
    value_format_name: percent_0
    sql:  ${count_signup_completions_60day_after_creation} / nullif(${total_organizations},0);;
  }

##### ONBOARDING METRICS #####


## Base Metrics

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


  measure: onboarded_in_30_days_avg_days {
    label: "Onboarded in 30 days - AVG Onboarding Days"
    type: average
    value_format: "0.0"
    sql:  (case when ${onboarding_completed_at_date} is not null and ${minutes_in_onboarding} <=43200 then ${minutes_in_onboarding} end)/1440 ;;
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

  measure: onboarded_in_30_days {
    label: "Onboarded in 30 days"
    type: count_distinct
    sql:  case when ${onboarding_completed_at_date} is not null and ${minutes_in_onboarding} <=43200 then ${organization_id} end ;;
  }

  measure: count_onboarded_completions_30day_after_creation {
    label: "Count Onboarding completions - 30 days after Creation"
    type: count_distinct
    sql:  case when datediff(minute,${organization_created_at_raw},${onboarding_completed_at_raw}) > 0 and datediff(minute,${organization_created_at_raw},${onboarding_completed_at_raw}) <= 43200 then ${organization_id} end ;;
  }

  measure: count_onboarded_completions_60day_after_creation {
    label: "Count Onboarding completions - 60 days after Creation"
    type: count_distinct
    sql:  case when datediff(minute,${organization_created_at_raw},${onboarding_completed_at_raw}) > 0 and datediff(minute,${organization_created_at_raw},${onboarding_completed_at_raw}) <= 86400 then ${organization_id} end ;;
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

  measure: onboarded_in_30_days_out_total_signed_up {
    label: "Onboarded in 30 days over Total Signed up"
    type: number
    value_format_name: percent_0
    sql:  ${onboarded_in_30_days} / nullif(${count_signup_completions},0);;
  }

  measure: Onboarding_completed__out_of_total_signup_completions {
    label: "Completed Onboarding over Total Signup Completions"
    type: number
    value_format_name: percent_0
    sql:  ${count_onboarding_completions} / nullif(${count_signup_completions},0);;
  }

  measure: onboarded_in_30_days_out_total_signed_up_completions {
    label: "Onboarded in 30 days over Total Signedup Completions"
    type: number
    value_format_name: percent_0
    sql:  ${onboarded_in_30_days} / nullif(${count_signup_completions},0);;
  }

  measure: total_onboarded_30days_out_total_created {
    label: "Total Onboarded in 30 days over Total Created Orgs"
    type: number
    value_format_name: percent_0
    sql:  ${count_onboarded_completions_30day_after_creation} / nullif(${total_organizations},0);;
  }

  measure: total_onboarded_60days_out_total_created {
    label: "Total Onboarded in 60 days over Total Created Orgs"
    type: number
    value_format_name: percent_0
    sql:  ${count_onboarded_completions_60day_after_creation} / nullif(${total_organizations},0);;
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

  measure: count_activated_30days_after_onboarding {
    label: "Count Activated in 30 days after Onboarding"
    type: count_distinct
    sql:  case when ${is_activated_30days_after_onboarding} = 'yes' then ${organization_id} end ;;
  }

  measure: count_activated_60days_after_onboarding {
    label: "Count Activated in 60 days after Onboarding"
    type: count_distinct
    sql:  case when ${is_activated_60days_after_onboarding} = 'yes' then ${organization_id} end ;;
  }

  measure: count_activated_30day_after_creation {
    label: "Count Activation completions - 30 days after Creation"
    type: count_distinct
    sql:  case when datediff(minute,${organization_created_at_raw},${first_paid_invoice_at_raw}) > 0 and datediff(minute,${organization_created_at_raw},${first_paid_invoice_at_raw}) <= 43200 then ${organization_id} end ;;
  }

  measure: count_activated_60day_after_creation {
    label: "Count Activation completions - 60 days after Creation"
    type: count_distinct
    sql:  case when datediff(minute,${organization_created_at_raw},${first_paid_invoice_at_raw}) > 0 and datediff(minute,${organization_created_at_raw},${first_paid_invoice_at_raw}) <= 86400 then ${organization_id} end ;;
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

  measure: total_activated_30days_out_total_created {
    label: "Total Activated in 30 days over Total Created Orgs"
    type: number
    value_format_name: percent_0
    sql:  ${count_activated_30day_after_creation} / nullif(${total_organizations},0);;
  }

  measure: total_activated_60days_out_total_created {
    label: "Total Activated in 60 days over Total Created Orgs"
    type: number
    value_format_name: percent_0
    sql:  ${count_activated_60day_after_creation} / nullif(${total_organizations},0);;
  }

  measure: total_activated_30days__out_of_total_onboarded {
    label: "Total Activated in 30 days over Total Onboarded"
    type: number
    value_format_name: percent_0
    sql:  ${count_activated_30days_after_onboarding} / nullif(${count_onboarding_completions},0);;
  }

  measure: total_activated_60days__out_of_total_onboarded {
    label: "Total Activated in 60 days over Total Onboarded"
    type: number
    value_format_name: percent_0
    sql:  ${count_activated_60days_after_onboarding} / nullif(${count_onboarding_completions},0);;
  }

  ##### DEEL HR METRICS #####


## Base Metrics

  measure: count_deel_hr_onboarding_completions {
    label: "Count Deel HR Onboarding completions"
    type: count_distinct
    sql:  case when ${hris_completed_at_raw} is not null then ${organization_id} end ;;
  }

  measure: count_deel_hr_activation_completions {
    label: "Count Deel HR Activation completions"
    type: count_distinct
    sql:  case when ${hris_activation_list_completed_at_raw} is not null then ${organization_id} end ;;
  }

  measure: AVG_days_to_deel_hr {
    type: average
    value_format: "0.00"
    sql: ${days_to_deel_hr} ;;
  }

  measure: median_days_to_deel_hr {
    type: median
    value_format: "0.00"
    sql: ${days_to_deel_hr} ;;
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
