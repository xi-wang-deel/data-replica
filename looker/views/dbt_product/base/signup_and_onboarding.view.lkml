view: signup_and_onboarding {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.dim_signup_and_onboarding_profiles
    -- if prod -- analytics.dbt_product.dim_signup_and_onboarding_profiles
    ;;
##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:01/16/24;;
## Updated date:01/16/24;;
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

  dimension: profile_id {
    type: number
    sql: ${TABLE}.profile_id ;;
    description: "The id associated with one of the users' profiles which can only be associated
    with a single user_id. This id is only used in the back-end of the app"
  }

  dimension_group: add_bank_details {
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
    sql: ${TABLE}.add_bank_details ;;
    description: "onboarding or signup step"
  }

  dimension_group: additional_details {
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
    sql: ${TABLE}.additional_details ;;
    description: "onboarding or signup step"
  }

  dimension_group: bank_details {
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
    sql: ${TABLE}.bank_details ;;
    description: "onboarding or signup step"
  }

  dimension_group: company_address_updated {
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
    sql: ${TABLE}.company_address_updated ;;
    description: "onboarding or signup step"
  }

  dimension_group: company_created {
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
    sql: ${TABLE}.company_created ;;
    description: "onboarding or signup step"
  }

  dimension_group: compliance_docs {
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
    sql: ${TABLE}.compliance_docs ;;
    description: "onboarding or signup step"
  }

  dimension_group: configure_your_organization {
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
    sql: ${TABLE}.configure_your_organization ;;
    description: "onboarding or signup step"
  }

  dimension_group: create_a_contract {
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
    sql: ${TABLE}.create_a_contract ;;
    description: "onboarding or signup step"
  }

  dimension_group: create_employee_account {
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
    sql: ${TABLE}.create_employee_account ;;
    description: "onboarding or signup step"
  }

  dimension_group: create_time_off_policy {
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
    sql: ${TABLE}.create_time_off_policy ;;
    description: "onboarding or signup step"
  }

  dimension: onboarding_minutes_start_to_finish {
    type: number
    sql: ${TABLE}.onboarding_minutes_start_to_finish ;;
    description: "how many minutes it took to complete the onboarding funnel"
  }

  dimension: signup_minutes_start_to_finish {
    type: number
    sql: ${TABLE}.signup_minutes_start_to_finish ;;
    description: "how many minutes it took to complete the signup funnel"
  }

  dimension_group: first_legal_entity_address_updated {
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
    sql: ${TABLE}.first_legal_entity_address_updated ;;
    description: "onboarding or signup step"
  }

  dimension_group: first_legal_entity_created {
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
    sql: ${TABLE}.first_legal_entity_created ;;
    description: "onboarding or signup step"
  }

  dimension_group: first_team_created {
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
    sql: ${TABLE}.first_team_created ;;
    description: "onboarding or signup step"
  }

  dimension_group: onboarding_completed_datetime {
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
    sql: ${TABLE}.onboarding_completed ;;
    description: "onboarding or signup step"
  }

  dimension_group: payroll_additional_info {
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
    sql: ${TABLE}.payroll_additional_info ;;
    description: "onboarding or signup step"
  }

  dimension_group: payroll_and_compliance_info {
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
    sql: ${TABLE}.payroll_and_compliance_info ;;
    description: "onboarding or signup step"
  }

  dimension_group: personal_address_updated {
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
    sql: ${TABLE}.personal_address_updated ;;
    description: "onboarding or signup step"
  }

  dimension_group: personal_details_completed {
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
    sql: ${TABLE}.personal_details_completed ;;
    description: "onboarding or signup step"
  }

  dimension_group: personal_general_updated {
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
    sql: ${TABLE}.personal_general_updated ;;
    description: "onboarding or signup step"
  }

  dimension_group: profile_completed {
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
    sql: ${TABLE}.profile_completed ;;
    description: "onboarding or signup step"
  }

  dimension_group: profile_type_chosen {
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
    sql: ${TABLE}.profile_type_chosen ;;
    description: "onboarding or signup step"
  }

  dimension_group: provide_your_company_details {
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
    sql: ${TABLE}.provide_your_company_details ;;
    description: "onboarding or signup step"
  }

  dimension_group: set_a_withdrawal_method {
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
    sql: ${TABLE}.set_a_withdrawal_method ;;
    description: "onboarding or signup step"
  }

  dimension_group: set_up_a_payment_method {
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
    sql: ${TABLE}.set_up_a_payment_method ;;
    description: "onboarding or signup step"
  }

  dimension_group: sexual_harassment_training {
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
    sql: ${TABLE}.sexual_harassment_training ;;
    description: "onboarding or signup step"
  }

  dimension_group: sign_your_agreement {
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
    sql: ${TABLE}.sign_your_agreement ;;
    description: "onboarding or signup step"
  }

  dimension_group: sign_your_contract {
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
    sql: ${TABLE}.sign_your_contract ;;
    description: "onboarding or signup step"
  }

  dimension_group: submit_additional_details {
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
    sql: ${TABLE}.submit_additional_details ;;
    description: "onboarding or signup step"
  }

  dimension_group: sync_employee_and_job_information {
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
    sql: ${TABLE}.sync_employee_and_job_information ;;
    description: "onboarding or signup step"
  }

  dimension_group: compliance_documents_datetime {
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
    sql: ${TABLE}.upload_compliance_documents ;;
    description: "onboarding or signup step"
  }

  dimension_group: user_registered {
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
    sql: ${TABLE}.user_registered ;;
    description: "onboarding or signup step"
  }

  dimension_group: user_verified {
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
    sql: ${TABLE}.user_verified ;;
    description: "onboarding or signup step"
  }

  dimension_group: verify_your_identity {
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
    sql: ${TABLE}.verify_your_identity ;;
    description: "onboarding or signup step"
  }

  dimension_group: verify_your_shareholders {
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
    sql: ${TABLE}.verify_your_shareholders ;;
    description: "onboarding or signup step"
  }

  dimension_group: visa_assessment_information {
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
    sql: ${TABLE}.visa_assessment_information ;;
    description: "onboarding or signup step"
  }

  dimension_group: visa_assessment_information_additional_questions {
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
    sql: ${TABLE}.visa_assessment_information_additional_questions ;;
    description: "onboarding or signup step"
  }

  dimension: profile_type {
    type: string
    sql: ${TABLE}.profile_type ;;
    description: "profile type of the profile"
  }

  dimension: current_onboarding_step {
    type: string
    sql: ${TABLE}.current_step ;;
    description: "the step the user is currently on"
  }

  dimension_group: current_onboarding_step_date {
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
    sql: ${TABLE}.current_step_completed_at ;;
    description: "what time was the current step completed at"
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    description: ""
  }

  dimension_group: first_invoice_paid_at {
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
    sql: ${TABLE}.first_invoice_paid_at ;;
    description: "timestamp at which the first invoice was paid at"
  }

  dimension_group: first_contract_effective_date {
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
    sql: ${TABLE}.first_contract_effective_date ;;
    description: "Timestamp of the first contract created for this profile"
  }

  dimension_group: first_contract_client_signed_at {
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
    sql: ${TABLE}.first_contract_client_signed_at ;;
    description: "Timestamp of the signature from the client side for the first contract of the profile"
  }

  dimension_group: first_contract_contractor_signed_at {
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
    sql: ${TABLE}.first_contract_contractor_signed_at ;;
    description: "Timestamp of the signature from the contractor/eor side for the first contract of the profile"
  }

  dimension_group: first_contract_created_at {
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
    sql: ${TABLE}.first_contract_created_at ;;
    description: "Timestamp of the creation of the first contract for the profile"
  }

  dimension_group: first_contract_updated_at {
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
    sql: ${TABLE}.first_contract_updated_at ;;
    description: "Timestamp of the update of the first contract for the profile"
  }

  dimension: first_contract_status {
    type: string
    sql: ${TABLE}.first_contract_status ;;
    description: "what is the status of the first created contract for the user"
  }

  dimension: onboarding_csat_review_id {
    type: number
    sql: ${TABLE}.onboarding_csat_review_id ;;
    description: "what is the id of the feedback the user gave"
  }

  dimension: is_signup_completed {
    type: yesno
    sql: ${TABLE}.is_signup_completed ;;
    description: "Boolean that indicates if the profile has been activated after signing up"
  }

  dimension: is_onboarding_completed {
    type: yesno
    sql: ${TABLE}.is_onboarding_completed ;;
    description: "Boolean that indicates if the profile completed the final onboarding step"
  }

  dimension_group: client_first_paid_invoice_at {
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
    sql: ${TABLE}.client_first_paid_invoice_at ;;
    description: ""
  }

  dimension_group: contractor_first_paid_invoice_at {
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
    sql: ${TABLE}.contractor_first_paid_invoice_at ;;
    description: ""
  }

  dimension_group: eor_first_paid_invoice_at {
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
    sql: ${TABLE}.eor_first_paid_invoice_at ;;
    description: ""
  }

  dimension: is_activation_completed {
    type: yesno
    sql: ${TABLE}.is_activation_completed ;;
    description: "has the profile been activated"
  }

  dimension: zd_ticket_in_30day_activation {
    type: yesno
    sql: ${TABLE}.is_zd_ticket_activated_in_30_days ;;
    description: "boolean for has the user created a zd ticket in the first 30 days"
  }

  dimension: completed_signup_no_onboarding_started {
    type: yesno
    sql: ${TABLE}.completed_signup_but_no_onboarding_started ;;
    description: "Booolean for when a user has completed signup but not onboarding"
  }

  dimension: minutes_from_sign_up_end_to_contractor_signed {
    type: number
    sql: ${TABLE}.minutes_from_sign_up_end_to_contractor_signed ;;
    description: "how many minutes it took for the user to sign a contract after signup completion"
  }

  dimension: minutes_from_sign_up_start_to_first_invoice {
    type: number
    sql: ${TABLE}.minutes_from_sign_up_start_to_first_invoice ;;
    description: "how many minutes it took for the user to sign a contract after signup start"
  }

  dimension: minutes_from_sign_up_end_to_first_invoice {
    type: number
    sql: ${TABLE}.minutes_from_sign_up_end_to_first_invoice ;;
    description: "how many minutes it took for the user to create the first invoice after signup completion"
  }

  dimension: activated_30days_after_onboarding {
    type: yesno
    sql: ${TABLE}.is_activated_30_days_after_onboarding ;;
    description: ""
  }

  dimension: activated_60days_after_onboarding {
    type: yesno
    sql: ${TABLE}.is_activated_60_days_after_onboarding ;;
    description: ""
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
