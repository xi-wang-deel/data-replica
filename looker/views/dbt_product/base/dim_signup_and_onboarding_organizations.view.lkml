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
## Created date:01/13/25;;
## Updated date:01/13/25;;
## Description:'';;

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

  dimension_group: step_deel_hr_setup_time_off_title_step_at {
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
    sql: ${TABLE}.step_deel_hr_setup_time_off_title_step_at ;;
    description: ""
  }

  dimension_group: step_basic_create_client_account_title_step_at {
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
    sql: ${TABLE}.step_basic_create_client_account_title_step_at ;;
    description: ""
  }

  dimension_group: product_hris_completed_at {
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
    sql: ${TABLE}.product_hris_completed_at ;;
    description: ""
  }

  dimension_group: earliest_product_hris_step_completed_at {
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
    sql: ${TABLE}.earliest_product_hris_step_completed_at ;;
    description: ""
  }

  dimension_group: earliest_product_setup_basic_step_completed_at {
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
    sql: ${TABLE}.earliest_product_setup_basic_step_completed_at ;;
    description: ""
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

  dimension_group: connect_integrations_step_at {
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
    sql: ${TABLE}.connect_integrations_step_at ;;
    description: "Step completed at"
  }

  dimension_group: step_basic_company_details_title_step_at {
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
    sql: ${TABLE}.step_basic_company_details_title_step_at ;;
    description: ""
  }

  dimension_group: step_basic_setup_payment_title_step_at {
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
    sql: ${TABLE}.step_basic_setup_payment_title_step_at ;;
    description: ""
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

  dimension_group: set_your_org_structure_step_at {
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
    sql: ${TABLE}.set_your_org_structure_step_at ;;
    description: ""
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

  dimension: activation_email_test_group {
    type: string
    sql: ${TABLE}.activation_email_test_group ;;
    description: ""
  }

  dimension: is_activation_email_ab_test {
    type: yesno
    sql: ${TABLE}.is_activation_email_ab_test ;;
    description: ""
  }

  dimension: is_onboarded_using_new_framework {
    type: yesno
    sql: ${TABLE}.is_onboarded_using_new_framework ;;
    description: "Did the organization onboard using the new onboarding framework"
  }

  dimension: is_deel_hr_onboarded_using_new_framework {
    type: yesno
    sql: ${TABLE}.is_deel_hr_onboarded_using_new_framework ;;
    description: "Did the organization onboard to the Deel HR product using the new onboarding framework"
  }

  dimension: is_step_basic_add_people_title_step_completed {
    type: yesno
    sql: ${TABLE}.is_step_basic_add_people_title_step_completed ;;
    description: ""
  }

  dimension: is_step_deel_hr_setup_time_off_title_step_completed {
    type: yesno
    sql: ${TABLE}.is_step_deel_hr_setup_time_off_title_step_completed ;;
    description: ""
  }

  dimension: is_step_basic_create_client_account_title_step_completed {
    type: yesno
    sql: ${TABLE}.is_step_basic_create_client_account_title_step_completed ;;
    description: ""
  }

  dimension: is_product_hris_completed {
    type: yesno
    sql: ${TABLE}.is_product_hris_completed ;;
    description: ""
  }

  dimension: is_first_personal_details_completed_step_completed {
    type: yesno
    sql: ${TABLE}.is_first_personal_details_completed_step_completed ;;
    description: "Indicates if first personal details completed step was completed"
  }

  dimension: is_first_profile_completed_step_completed {
    type: yesno
    sql: ${TABLE}.is_first_profile_completed_step_completed ;;
    description: "Indicates if first profile completed step was completed"
  }

  dimension: is_first_team_created_step_completed {
    type: yesno
    sql: ${TABLE}.is_first_team_created_step_completed ;;
    description: "Indicates if first team created step was completed"
  }

  dimension: is_first_user_verified_step_completed {
    type: yesno
    sql: ${TABLE}.is_first_user_verified_step_completed ;;
    description: "Indicates if first user verified step was completed"
  }

  dimension: is_connect_integrations_step_completed {
    type: yesno
    sql: ${TABLE}.is_connect_integrations_step_completed ;;
    description: "Indicates if link your services step was completed"
  }

  dimension: is_step_basic_company_details_title_step_completed {
    type: yesno
    sql: ${TABLE}.is_step_basic_company_details_title_step_completed ;;
    description: ""
  }

  dimension: is_step_basic_setup_payment_title_step_completed {
    type: yesno
    sql: ${TABLE}.is_step_basic_setup_payment_title_step_completed ;;
    description: ""
  }

  dimension: is_onboarding_completed {
    type: yesno
    sql: ${TABLE}.is_onboarding_completed ;;
    description: "Boolean which indiciates if the organization has completed all the onboarding steps"
  }

  dimension: is_set_your_org_structure_step_completed {
    type: yesno
    sql: ${TABLE}.is_set_your_org_structure_step_completed ;;
    description: ""
  }

  dimension: minutes_in_onboarding {
    type: number
    sql: ${TABLE}.minutes_in_onboarding ;;
    description: "Total minutes spent in the onboarding process"
  }

  dimension: minutes_in_deel_hr {
    type: number
    sql: ${TABLE}.minutes_in_deel_hr ;;
    description: ""
  }

  dimension: is_activated_30days_after_onboarding {
    type: yesno
    sql: ${TABLE}.is_activated_30days_after_onboarding ;;
    description: ""
  }

  dimension: is_activated_60days_after_onboarding {
    type: yesno
    sql: ${TABLE}.is_activated_60days_after_onboarding ;;
    description: ""
  }

#}

}
