view: dim_signup_and_onboarding_organizations {
  sql_table_name:
   -- if dev -- dev_analytics.onboarding.dim_signup_and_onboarding_organizations
   -- if prod -- analytics.onboarding.dim_signup_and_onboarding_organizations
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:06/18/24;;
## Updated date:06/18/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "References public.organization.id.
    When invoice's org is null, uses the root invoice org or the invoice team org or the root invoice team org."
  }

  dimension: profile_type {
    type: string
    sql: ${TABLE}.profile_type ;;
    description: "The profile type - organization"
  }

  dimension_group: organization_created_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.organization_created_at ;;
    description: "Timestamp of when the organization was created"
  }

  dimension_group: signup_completed_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.signup_completed_at ;;
    description: "Timestamp of when the signup process was completed"
  }

  dimension_group: onboarding_completed_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.onboarding_completed_at ;;
    description: "Timestamp of when the onboarding process was completed"
  }

  dimension_group: deel_hr_onboarding_completed_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.deel_hr_completed_at ;;
    description: "Timestamp of when the deel hr onboarding process was completed"
  }

  dimension_group: first_paid_invoice_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.first_paid_invoice_at ;;
    description: "Step completed at"
  }

  dimension: minutes_in_onboarding {
    type: number
    sql: ${TABLE}.minutes_in_onboarding ;;
    description: "Total minutes spent in the onboarding process"
  }

  dimension: is_activation_email_ab_test {
    type: yesno
    sql: ${TABLE}.is_activation_email_ab_test ;;
    description: "Boolean which indicates if the organization is part of the email AB test"
  }

  dimension: activation_email_test_group {
    type: string
    sql: ${TABLE}.activation_email_test_group ;;
    description: "Flag for which group the organization belongs to in the email AB test"
  }

  dimension: is_basic_onboarding_completed {
    type: yesno
    sql: ${TABLE}.is_onboarding_completed ;;
    description: "Boolean which indicates if the organization has completed all the onboarding steps"
  }

  dimension: is_signup_completed {
    type: yesno
    sql: ${TABLE}.is_signup_completed ;;
    description: "Boolean which indiciates if the organization has completed all the signup steps"
  }

  dimension: is_deel_hr_onboarding_completed {
    type: yesno
    sql: ${TABLE}.is_deel_hr_onboarding_completed ;;
    description: "Boolean which indicates if the organization has completed all the Deel HR activation steps"
  }

  dimension: activated_30days_after_onboarding {
    type: string
    sql: ${TABLE}.activated_30days_after_onboarding ;;
    description: "Indicates if the organization was activated within 30 days after onboarding"
  }

  dimension: activated_60days_after_onboarding {
    type: string
    sql: ${TABLE}.activated_60days_after_onboarding ;;
    description: "Indicates if the organization was activated within 60 days after onboarding"
  }

  dimension_group: create_client_account_step_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.create_client_account_step_at ;;
    description: "Step completed at"
  }

  dimension_group: first_user_verified_step_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.first_user_verified_step_at ;;
    description: "Step completed at"
  }

  dimension_group: first_team_created_step_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.first_team_created_step_at ;;
    description: "Step completed at"
  }

  dimension_group: provide_your_company_details_step_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.provide_your_company_details_step_at ;;
    description: "Step completed at"
  }

  dimension_group: first_profile_completed_step_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.first_profile_completed_step_at ;;
    description: "Step completed at"
  }

  dimension_group: add_your_people_step_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.add_your_people_step_at ;;
    description: "Step completed at"
  }

  dimension_group: create_a_time_off_policy_step_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.create_a_time_off_policy_step_at ;;
    description: "Step completed at"
  }

  dimension_group: set_up_a_payment_method_step_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.set_up_a_payment_method_step_at ;;
    description: "Step completed at"
  }

  dimension_group: link_your_services_step_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.link_your_services_step_at ;;
    description: "Step completed at"
  }

  dimension_group: first_personal_details_completed_step_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.first_personal_details_completed_step_at ;;
    description: "Step completed at"
  }

  dimension_group: set_up_your_organization_step_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.set_up_your_organization_step_at ;;
    description: "Step completed at"
  }

  dimension: is_create_client_account_step_completed {
    type: yesno
    sql: ${TABLE}.is_create_client_account_step_completed ;;
    description: "Indicates if create client account step was completed"
  }

  dimension: is_first_user_verified_step_completed {
    type: yesno
    sql: ${TABLE}.is_first_user_verified_step_completed ;;
    description: "Indicates if first user verified step was completed"
  }

  dimension: is_first_team_created_step_completed {
    type: yesno
    sql: ${TABLE}.is_first_team_created_step_completed ;;
    description: "Indicates if first team created step was completed"
  }

  dimension: is_provide_your_company_details_step_completed {
    type: yesno
    sql: ${TABLE}.is_provide_your_company_details_step_completed ;;
    description: "Indicates if provide your company details step was completed"
  }

  dimension: is_first_profile_completed_step_completed {
    type: yesno
    sql: ${TABLE}.is_first_profile_completed_step_completed ;;
    description: "Indicates if first profile completed step was completed"
  }

  dimension: is_add_your_people_step_completed {
    type: yesno
    sql: ${TABLE}.is_add_your_people_step_completed ;;
    description: "Indicates if add your people step was completed"
  }

  dimension: is_create_a_time_off_policy_step_completed {
    type: yesno
    sql: ${TABLE}.is_create_a_time_off_policy_step_completed ;;
    description: "Indicates if create a time off policy step was completed"
  }

  dimension: is_set_up_a_payment_method_step_completed {
    type: yesno
    sql: ${TABLE}.is_set_up_a_payment_method_step_completed ;;
    description: "Indicates if set up a payment method step was completed"
  }

  dimension: is_connect_integrations_step_completed {
    type: yesno
    sql: ${TABLE}.is_connect_integrations_step_completed ;;
    description: "Indicates if connect integrations step was completed"
  }

  dimension: is_first_personal_details_completed_step_completed {
    type: yesno
    sql: ${TABLE}.is_first_personal_details_completed_step_completed ;;
    description: "Indicates if first personal details completed step was completed"
  }

  dimension: is_set_up_your_organization_step_completed {
    type: yesno
    sql: ${TABLE}.is_set_up_your_organization_step_completed ;;
    description: "Indicates if set up your organization step was completed"
  }

  dimension: is_onboarded_using_new_framework {
    type: yesno
    sql: ${TABLE}.is_onboarded_using_new_framework ;;
    description: "Boolean for user going through Deel HR activation using the new framework"
  }

  dimension: is_deel_hr_onboarded_using_new_framework {
    type: yesno
    sql: ${TABLE}.is_deel_hr_onboarded_using_new_framework ;;
    description: "Boolean for user going through onboarding using the new framework"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
