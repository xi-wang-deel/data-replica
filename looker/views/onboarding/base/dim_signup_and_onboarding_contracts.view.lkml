view: dim_signup_and_onboarding_contracts {
  sql_table_name:
   -- if dev -- dev_analytics.onboarding.dim_signup_and_onboarding_contracts
   -- if prod -- analytics.onboarding.dim_signup_and_onboarding_contracts
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:01/17/25;;
## Updated date:01/17/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    primary_key: yes
    description: "Hashed ID for the contract, used on Deel Platform.Unique identifier of the contract and FK to other tables."
  }

  dimension: profile_type {
    type: string
    sql: ${TABLE}.profile_type ;;
    description: "Profile type of the record"
  }

  dimension_group: contract_created_at {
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
    sql: ${TABLE}.contract_created_at ;;
    description: "Timestamp of contract creation"
  }

  dimension: is_migrated {
    type: yesno
    sql: ${TABLE}.is_migrated ;;
    description: "Boolean for the record being migrated from the previous onboarding db"
  }

  dimension_group: invitation_sent_at {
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
    sql: ${TABLE}.invitation_sent_at ;;
    description: "Timestamp when the worker received an invitation email to onboard"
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
    description: "Timestamp when the onboarding process was completed (either contractor, HRIS direct employee, or PEO employee onboarding)"
  }

  dimension_group: contractor_onboarding_completed_at {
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
    sql: ${TABLE}.contractor_onboarding_completed_at ;;
    group_label: "IC onboarding"
    description: "timestamp of checklist completion"
  }

  dimension_group: hris_direct_employee_onboarding_completed_at {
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
    sql: ${TABLE}.hris_direct_employee_onboarding_completed_at ;;
    group_label: "HRIS onboarding"
    description: "timestamp of checklist completion"
  }

  dimension_group: peo_employee_onboarding_completed_at {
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
    sql: ${TABLE}.peo_employee_onboarding_completed_at ;;
    group_label: "PEO onboarding"
    description: "timestamp of checklist completion"
  }

  dimension: is_onboarding_completed {
    type: yesno
    sql: ${TABLE}.is_onboarding_completed ;;
    description: "Boolean for the onboarding being completed for the contract"
  }

  dimension: is_contractor_onboarding_completed {
    type: yesno
    sql: ${TABLE}.is_contractor_onboarding_completed ;;
    group_label: "IC onboarding"
    description: "Boolean for checklist completion"
  }

  dimension: is_hris_direct_employee_onboarding_completed {
    type: yesno
    sql: ${TABLE}.is_hris_direct_employee_onboarding_completed ;;
    group_label: "HRIS onboarding"
    description: "Boolean for checklist completion"
  }

  dimension: is_peo_employee_onboarding_completed {
    type: yesno
    sql: ${TABLE}.is_peo_employee_onboarding_completed ;;
    group_label: "PEO onboarding"
    description: "Boolean for checklist completion"
  }

  dimension_group: contractor_sign_up_to_deel_step_at {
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
    sql: ${TABLE}.contractor_sign_up_to_deel_step_at ;;
    group_label: "IC onboarding"
    description: "timestamp of step completion"
  }

  dimension_group: contractor_sign_your_contract_step_at {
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
    sql: ${TABLE}.contractor_sign_your_contract_step_at ;;
    group_label: "IC onboarding"
    description: "timestamp of step completion"
  }

  dimension_group: contractor_verify_your_identity_step_at {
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
    sql: ${TABLE}.contractor_verify_your_identity_step_at ;;
    group_label: "IC onboarding"
    description: "timestamp of step completion"
  }

  dimension_group: contractor_upload_compliance_documents_step_at {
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
    sql: ${TABLE}.contractor_upload_compliance_documents_step_at ;;
    group_label: "IC onboarding"
    description: "timestamp of step completion"
  }

  dimension_group: contractor_submit_additional_details_step_at {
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
    sql: ${TABLE}.contractor_submit_additional_details_step_at ;;
    group_label: "IC onboarding"
    description: "timestamp of step completion"
  }

  dimension_group: contractor_sign_contractor_wallet_agreement_step_at {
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
    sql: ${TABLE}.contractor_sign_contractor_wallet_agreement_step_at ;;
    group_label: "IC onboarding"
    description: "timestamp of step completion"
  }

  dimension_group: contractor_create_a_contract_step_at {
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
    sql: ${TABLE}.contractor_create_a_contract_step_at ;;
    group_label: "IC onboarding"
    description: "timestamp of step completion"
  }

  dimension_group: contractor_verify_your_shareholders_step_at {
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
    sql: ${TABLE}.contractor_verify_your_shareholders_step_at ;;
    group_label: "IC onboarding"
    description: "timestamp of step completion"
  }

  dimension_group: hris_direct_employee_create_employee_account_step_at {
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
    sql: ${TABLE}.hris_direct_employee_create_employee_account_step_at ;;
    group_label: "HRIS onboarding"
    description: "timestamp of step completion"
  }

  dimension_group: hris_direct_employee_submit_additional_details_step_at {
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
    sql: ${TABLE}.hris_direct_employee_submit_additional_details_step_at ;;
    group_label: "HRIS onboarding"
    description: "timestamp of step completion"
  }

  dimension_group: hris_direct_employee_upload_required_compliance_documents_step_at {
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
    sql: ${TABLE}.hris_direct_employee_upload_required_compliance_documents_step_at ;;
    group_label: "HRIS onboarding"
    description: "timestamp of step completion"
  }

  dimension_group: hris_direct_employee_onboarding_todos_step_at {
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
    sql: ${TABLE}.hris_direct_employee_onboarding_todos_step_at ;;
    group_label: "HRIS onboarding"
    description: "timestamp of step completion"
  }

  dimension_group: hris_direct_employee_complete_custom_fields_step_at {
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
    sql: ${TABLE}.hris_direct_employee_complete_custom_fields_step_at ;;
    group_label: "HRIS onboarding"
    description: "timestamp of step completion"
  }

  dimension_group: hris_direct_employee_identity_verification_step_at {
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
    sql: ${TABLE}.hris_direct_employee_identity_verification_step_at ;;
    group_label: "HRIS onboarding"
    description: "timestamp of step completion"
  }

  dimension_group: hris_direct_employee_sign_your_agreement_step_at {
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
    sql: ${TABLE}.hris_direct_employee_sign_your_agreement_step_at ;;
    group_label: "HRIS onboarding"
    description: "timestamp of step completion"
  }

  dimension_group: contractor_complete_custom_fields_step_at {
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
    sql: ${TABLE}.contractor_complete_custom_fields_step_at ;;
    group_label: "IC onboarding"
    description: "timestamp of step completion"
  }

  dimension_group: contractor_complete_your_background_check_step_at {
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
    sql: ${TABLE}.contractor_complete_your_background_check_step_at ;;
    group_label: "IC onboarding"
    description: "timestamp of step completion"
  }

  dimension_group: contractor_onboarding_todos_step_at {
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
    sql: ${TABLE}.contractor_onboarding_todos_step_at ;;
    group_label: "IC onboarding"
    description: "timestamp of step completion"
  }

  dimension_group: peo_employee_upload_required_compliance_documents_step_at {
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
    sql: ${TABLE}.peo_employee_upload_required_compliance_documents_step_at ;;
    group_label: "PEO onboarding"
    description: "timestamp of step completion"
  }

  dimension_group: peo_employee_submit_additional_details_step_at {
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
    sql: ${TABLE}.peo_employee_submit_additional_details_step_at ;;
    group_label: "PEO onboarding"
    description: "timestamp of step completion"
  }

  dimension_group: peo_employee_create_employee_account_step_at {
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
    sql: ${TABLE}.peo_employee_create_employee_account_step_at ;;
    group_label: "PEO onboarding"
    description: "timestamp of step completion"
  }

  dimension_group: peo_employee_add_bank_details_step_at {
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
    sql: ${TABLE}.peo_employee_add_bank_details_step_at ;;
    group_label: "PEO onboarding"
    description: "timestamp of step completion"
  }

  dimension_group: peo_employee_onboarding_todos_step_at {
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
    sql: ${TABLE}.peo_employee_onboarding_todos_step_at ;;
    group_label: "PEO onboarding"
    description: "timestamp of step completion"
  }

  dimension: is_contractor_sign_up_to_deel_step_completed {
    type: yesno
    sql: ${TABLE}.is_contractor_sign_up_to_deel_step_completed ;;
    group_label: "IC onboarding"
    description: "Boolean for step completion"
  }

  dimension: is_contractor_sign_your_contract_step_completed {
    type: yesno
    sql: ${TABLE}.is_contractor_sign_your_contract_step_completed ;;
    group_label: "IC onboarding"
    description: "Boolean for step completion"
  }

  dimension: is_contractor_verify_your_identity_step_completed {
    type: yesno
    sql: ${TABLE}.is_contractor_verify_your_identity_step_completed ;;
    group_label: "IC onboarding"
    description: "Boolean for step completion"
  }

  dimension: is_contractor_upload_compliance_documents_step_completed {
    type: yesno
    sql: ${TABLE}.is_contractor_upload_compliance_documents_step_completed ;;
    group_label: "IC onboarding"
    description: "Boolean for step completion"
  }

  dimension: is_contractor_submit_additional_details_step_completed {
    type: yesno
    sql: ${TABLE}.is_contractor_submit_additional_details_step_completed ;;
    group_label: "IC onboarding"
    description: "Boolean for step completion"
  }

  dimension: is_contractor_sign_contractor_wallet_agreement_step_completed {
    type: yesno
    sql: ${TABLE}.is_contractor_sign_contractor_wallet_agreement_step_completed ;;
    group_label: "IC onboarding"
    description: "Boolean for step completion"
  }

  dimension: is_contractor_create_a_contract_step_completed {
    type: yesno
    sql: ${TABLE}.is_contractor_create_a_contract_step_completed ;;
    group_label: "IC onboarding"
    description: "Boolean for step completion"
  }

  dimension: is_contractor_verify_your_shareholders_step_completed {
    type: yesno
    sql: ${TABLE}.is_contractor_verify_your_shareholders_step_completed ;;
    group_label: "IC onboarding"
    description: "Boolean for step completion"
  }

  dimension: is_hris_direct_employee_create_employee_account_step_completed {
    type: yesno
    sql: ${TABLE}.is_hris_direct_employee_create_employee_account_step_completed ;;
    group_label: "HRIS onboarding"
    description: "Boolean for step completion"
  }

  dimension: is_hris_direct_employee_submit_additional_details_step_completed {
    type: yesno
    sql: ${TABLE}.is_hris_direct_employee_submit_additional_details_step_completed ;;
    group_label: "HRIS onboarding"
    description: "Boolean for step completion"
  }

  dimension: is_hris_direct_employee_upload_required_compliance_documents_step_completed {
    type: yesno
    sql: ${TABLE}.is_hris_direct_employee_upload_required_compliance_documents_step_completed ;;
    group_label: "HRIS onboarding"
    description: "Boolean for step completion"
  }

  dimension: is_hris_direct_employee_onboarding_todos_step_completed {
    type: yesno
    sql: ${TABLE}.is_hris_direct_employee_onboarding_todos_step_completed ;;
    group_label: "HRIS onboarding"
    description: "Boolean for step completion"
  }

  dimension: is_hris_direct_employee_complete_custom_fields_step_completed {
    type: yesno
    sql: ${TABLE}.is_hris_direct_employee_complete_custom_fields_step_completed ;;
    group_label: "HRIS onboarding"
    description: "Boolean for step completion"
  }

  dimension: is_hris_direct_employee_sign_your_agreement_step_completed {
    type: yesno
    sql: ${TABLE}.is_hris_direct_employee_sign_your_agreement_step_completed ;;
    group_label: "HRIS onboarding"
    description: "Boolean for step completion"
  }

  dimension: is_hris_direct_employee_identity_verification_step_completed {
    type: yesno
    sql: ${TABLE}.is_hris_direct_employee_identity_verification_step_completed ;;
    group_label: "HRIS onboarding"
    description: "Boolean for step completion"
  }

  dimension: is_contractor_complete_custom_fields_step_completed {
    type: yesno
    sql: ${TABLE}.is_contractor_complete_custom_fields_step_completed ;;
    group_label: "IC onboarding"
    description: "Boolean for step completion"
  }

  dimension: is_contractor_complete_your_background_check_step_completed {
    type: yesno
    sql: ${TABLE}.is_contractor_complete_your_background_check_step_completed ;;
    group_label: "IC onboarding"
    description: "Boolean for step completion"
  }

  dimension: is_contractor_onboarding_todos_step_completed {
    type: yesno
    sql: ${TABLE}.is_contractor_onboarding_todos_step_completed ;;
    group_label: "IC onboarding"
    description: "Boolean for step completion"
  }

  dimension: is_peo_employee_upload_required_compliance_documents_step_completed {
    type: yesno
    sql: ${TABLE}.is_peo_employee_upload_required_compliance_documents_step_completed ;;
    group_label: "PEO onboarding"
    description: "Boolean for step completion"
  }

  dimension: is_peo_employee_submit_additional_details_step_completed {
    type: yesno
    sql: ${TABLE}.is_peo_employee_submit_additional_details_step_completed ;;
    group_label: "PEO onboarding"
    description: "Boolean for step completion"
  }

  dimension: is_peo_employee_create_employee_account_step_completed {
    type: yesno
    sql: ${TABLE}.is_peo_employee_create_employee_account_step_completed ;;
    group_label: "PEO onboarding"
    description: "Boolean for step completion"
  }

  dimension: is_peo_employee_add_bank_details_step_completed {
    type: yesno
    sql: ${TABLE}.is_peo_employee_add_bank_details_step_completed ;;
    group_label: "PEO onboarding"
    description: "Boolean for step completion"
  }

  dimension: is_peo_employee_onboarding_todos_step_completed {
    type: yesno
    sql: ${TABLE}.is_peo_employee_onboarding_todos_step_completed ;;
    group_label: "PEO onboarding"
    description: "Boolean for step completion"
  }

  dimension: minutes_in_onboarding {
    type: number
    sql: ${TABLE}.minutes_in_onboarding ;;
    description: "minutes to complete checklist"
  }

  dimension: invitation_to_signup_minutes {
    type: number
    sql: ${TABLE}.invitation_to_signup_minutes ;;
    description: "Time in minutes from when the invitation email was sent to when the worker signed up to Deel"
  }

  dimension: invitation_to_onboarding_completed_minutes {
    type: number
    sql: ${TABLE}.invitation_to_onboarding_completed_minutes ;;
    description: "Time in minutes from when the invitation email was sent to when the onboarding process was completed"
  }

#}

}