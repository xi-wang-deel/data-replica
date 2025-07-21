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
## Created date:01/16/25;;
## Updated date:01/16/25;;
## Description:None;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    primary_key: yes
    description: "unique key"
  }

  dimension: is_no_prospect_no_owner_onboarding {
    type: yesno
    sql: ${TABLE}.is_no_prospect_no_owner_onboarding ;;
    group_label: "Other Onboarding Metrics"
    description: "Boolean for the organization self-serving during onboarding, the current definition is the account either did not have a prospect or an account attached before the organization completed onboarding

Take into account that there is an issue with account duplications, where some prospects are attached to a different account (same company) while onboarding and this might skew results"
  }

  dimension: is_no_prospect_onboarding {
    type: yesno
    sql: ${TABLE}.is_no_prospect_onboarding ;;
    group_label: "Other Onboarding Metrics"
    description: "If the organization (account) did not have any prospects (leads, contacts or opportunities) attached to it before completing the onboarding process.

Take into account that there is an issue with account duplications, where some prospects are attached to a different account (same company) while onboarding and this might skew results"
  }

  dimension: is_no_account_owner_onboarding {
    type: yesno
    sql: ${TABLE}.is_no_account_owner_onboarding ;;
    group_label: "Other Onboarding Metrics"
    description: "If the organization (account) did not have an account owner attached to it before completing the onboarding process.

Take into account that there is an issue with account duplications, where some prospects are attached to a different account (same company) while onboarding and this might skew results"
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

  dimension: profile_type {
    type: string
    sql: ${TABLE}.profile_type ;;
    description: "profile type of the record"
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
    group_label: "Signup"
    description: "Signup completion Timestamp"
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
    group_label: "Onboarding"
    description: "Timestamp for Activation"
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
    sql: ${TABLE}.setup_basic_completed_at ;;
    group_label: "Onboarding"
    description: "Checklist completion Timestamp"
  }

  dimension_group: hris_activation_list_completed_at {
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
    sql: ${TABLE}.hris_activation_list_completed_at ;;
    group_label: "HRIS Activation"
    description: "Checklist completion Timestamp"
  }

  dimension: is_onboarding_completed {
    type: yesno
    sql: ${TABLE}.is_setup_basic_completed ;;
    group_label: "Onboarding"
    description: "Checklist completion Boolean"
  }

  dimension: is_hris_activation_list_completed {
    type: yesno
    sql: ${TABLE}.is_hris_activation_list_completed ;;
    group_label: "HRIS Activation"
    description: "Checklist completion Boolean"
  }

  dimension_group: basic_create_client_account_step_at {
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
    sql: ${TABLE}.basic_create_client_account_step_at ;;
    group_label: "Onboarding"
    description: "Step completion Timestamp"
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
    group_label: "Signup"
    description: "Step completion Timestamp"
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
    group_label: "Signup"
    description: "Step completion Timestamp"
  }

  dimension_group: basic_company_details_step_at {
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
    sql: ${TABLE}.basic_company_details_step_at ;;
    group_label: "Onboarding"
    description: "Step completion Timestamp"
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
    group_label: "Signup"
    description: "Step completion Timestamp"
  }

  dimension_group: basic_add_people_step_at {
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
    sql: ${TABLE}.basic_add_people_step_at ;;
    group_label: "Onboarding"
    description: "Step completion Timestamp"
  }

  dimension_group: basic_setup_payment_step_at {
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
    sql: ${TABLE}.basic_setup_payment_step_at ;;
    group_label: "Onboarding"
    description: "Step completion Timestamp"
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
    group_label: "Signup"
    description: "Step completion Timestamp"
  }

  dimension_group: hris_activation_setup_time_off_step_at {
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
    sql: ${TABLE}.hris_activation_setup_time_off_step_at ;;
    group_label: "HRIS Activation"
    description: "Step completion Timestamp"
  }

  dimension_group: hris_activation_add_more_people_step_at {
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
    sql: ${TABLE}.hris_activation_add_more_people_step_at ;;
    group_label: "HRIS Activation"
    description: "Step completion Timestamp"
  }

  dimension_group: hris_activation_create_workflow_step_at {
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
    sql: ${TABLE}.hris_activation_create_workflow_step_at ;;
    group_label: "HRIS Activation"
    description: "Step completion Timestamp"
  }

  dimension_group: hris_activation_customize_worker_data_step_at {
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
    sql: ${TABLE}.hris_activation_customize_worker_data_step_at ;;
    group_label: "HRIS Activation"
    description: "Step completion Timestamp"
  }

  dimension: is_basic_create_client_account_step_completed {
    type: yesno
    sql: ${TABLE}.is_basic_create_client_account_step_completed ;;
    group_label: "Onboarding"
    description: "Step completion Boolean"
  }

  dimension: is_first_user_verified_step_completed {
    type: yesno
    sql: ${TABLE}.is_first_user_verified_step_completed ;;
    group_label: "Signup"
    description: "Step completion Boolean"
  }

  dimension: is_first_team_created_step_completed {
    type: yesno
    sql: ${TABLE}.is_first_team_created_step_completed ;;
    group_label: "Signup"
    description: "Step completion Boolean"
  }

  dimension: is_basic_company_details_step_completed {
    type: yesno
    sql: ${TABLE}.is_basic_company_details_step_completed ;;
    group_label: "Onboarding"
    description: "Step completion Boolean"
  }

  dimension: is_first_profile_completed_step_completed {
    type: yesno
    sql: ${TABLE}.is_first_profile_completed_step_completed ;;
    group_label: "Signup"
    description: "Step completion Boolean"
  }

  dimension: is_basic_add_people_step_completed {
    type: yesno
    sql: ${TABLE}.is_basic_add_people_step_completed ;;
    group_label: "Onboarding"
    description: "Step completion Boolean"
  }

  dimension: is_basic_setup_payment_step_completed {
    type: yesno
    sql: ${TABLE}.is_basic_setup_payment_step_completed ;;
    group_label: "Onboarding"
    description: "Step completion Boolean"
  }

  dimension: is_first_personal_details_completed_step_completed {
    type: yesno
    sql: ${TABLE}.is_first_personal_details_completed_step_completed ;;
    group_label: "Signup"
    description: "Step completion Boolean"
  }

  dimension: is_hris_activation_setup_time_off_step_completed {
    type: yesno
    sql: ${TABLE}.is_hris_activation_setup_time_off_step_completed ;;
    group_label: "HRIS Activation"
    description: "Step completion Boolean"
  }

  dimension: is_hris_activation_add_more_people_step_completed {
    type: yesno
    sql: ${TABLE}.is_hris_activation_add_more_people_step_completed ;;
    group_label: "HRIS Activation"
    description: "Step completion Boolean"
  }

  dimension: is_hris_activation_create_workflow_step_completed {
    type: yesno
    sql: ${TABLE}.is_hris_activation_create_workflow_step_completed ;;
    group_label: "HRIS Activation"
    description: "Step completion Boolean"
  }

  dimension: is_hris_activation_customize_worker_data_step_completed {
    type: yesno
    sql: ${TABLE}.is_hris_activation_customize_worker_data_step_completed ;;
    group_label: "HRIS Activation"
    description: "Step completion Boolean"
  }

  dimension: minutes_in_onboarding {
    type: number
    sql: ${TABLE}.minutes_in_onboarding ;;
    group_label: "Onboarding"
    description: "Time spent in checklist onboarding"
  }

  dimension: is_activated_30days_after_onboarding {
    type: yesno
    sql: ${TABLE}.is_activated_30days_after_onboarding ;;
    group_label: "Onboarding"
    description: "Has the organization paid their invoice 30 days after onboarding"
  }

  dimension: is_activated_60days_after_onboarding {
    type: yesno
    sql: ${TABLE}.is_activated_60days_after_onboarding ;;
    group_label: "Onboarding"
    description: "Has the organization paid their invoice 60 days after onboarding"
  }

  dimension: has_perfect_onboarding {
    type: yesno
    sql: ${TABLE}.has_perfect_onboarding ;;
    group_label: "Other Onboarding Metrics"
    description: "Boolean for the organization having no issues during onboarding"
  }

  dimension: has_support_ticket {
    type: yesno
    sql: ${TABLE}.has_support_ticket ;;
    group_label: "Other Onboarding Metrics"
    description: "Issue boolean"
  }

  dimension: has_bad_csat_review {
    type: yesno
    sql: ${TABLE}.has_bad_csat_review ;;
    group_label: "Other Onboarding Metrics"
    description: "Issue boolean"
  }

  dimension: has_risk {
    type: yesno
    sql: ${TABLE}.has_risk ;;
    group_label: "Other Onboarding Metrics"
    description: "Issue boolean"
  }

  dimension: has_escalation {
    type: yesno
    sql: ${TABLE}.has_escalation ;;
    group_label: "Other Onboarding Metrics"
    description: "Issue boolean"
  }

  dimension: has_contact_support {
    type: yesno
    sql: ${TABLE}.has_contact_support ;;
    group_label: "Other Onboarding Metrics"
    description: "Issue boolean"
  }

  dimension: interest_products {
    type: string
    sql: ${TABLE}.interest_products ;;
    group_label: "Other Onboarding Metrics"
    description: "What products the client is interested in, excluding HRIS"
  }

  dimension: is_eor_ic_onboarding {
    type: yesno
    sql: ${TABLE}.is_eor_ic_onboarding ;;
    group_label: "Other Onboarding Metrics"
    description: "Is the onboarding tailored just for IC or EOR products"
  }

#}

}
