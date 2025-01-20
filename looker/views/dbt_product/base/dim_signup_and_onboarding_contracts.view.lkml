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
    description: "timestamp of checklist completion"
  }

  dimension: is_contractor_onboarding_completed {
    type: yesno
    sql: ${TABLE}.is_contractor_onboarding_completed ;;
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
    description: "timestamp of step completion"
  }

  dimension: is_contractor_sign_up_to_deel_step_completed {
    type: yesno
    sql: ${TABLE}.is_contractor_sign_up_to_deel_step_completed ;;
    description: "Boolean for step completion"
  }

  dimension: is_contractor_sign_your_contract_step_completed {
    type: yesno
    sql: ${TABLE}.is_contractor_sign_your_contract_step_completed ;;
    description: "Boolean for step completion"
  }

  dimension: is_contractor_verify_your_identity_step_completed {
    type: yesno
    sql: ${TABLE}.is_contractor_verify_your_identity_step_completed ;;
    description: "Boolean for step completion"
  }

  dimension: is_contractor_upload_compliance_documents_step_completed {
    type: yesno
    sql: ${TABLE}.is_contractor_upload_compliance_documents_step_completed ;;
    description: "Boolean for step completion"
  }

  dimension: is_contractor_submit_additional_details_step_completed {
    type: yesno
    sql: ${TABLE}.is_contractor_submit_additional_details_step_completed ;;
    description: "Boolean for step completion"
  }

  dimension: is_contractor_sign_contractor_wallet_agreement_step_completed {
    type: yesno
    sql: ${TABLE}.is_contractor_sign_contractor_wallet_agreement_step_completed ;;
    description: "Boolean for step completion"
  }

  dimension: is_contractor_create_a_contract_step_completed {
    type: yesno
    sql: ${TABLE}.is_contractor_create_a_contract_step_completed ;;
    description: "Boolean for step completion"
  }

  dimension: is_contractor_verify_your_shareholders_step_completed {
    type: yesno
    sql: ${TABLE}.is_contractor_verify_your_shareholders_step_completed ;;
    description: "Boolean for step completion"
  }

  dimension: is_contractor_complete_custom_fields_step_completed {
    type: yesno
    sql: ${TABLE}.is_contractor_complete_custom_fields_step_completed ;;
    description: "Boolean for step completion"
  }

  dimension: is_contractor_complete_your_background_check_step_completed {
    type: yesno
    sql: ${TABLE}.is_contractor_complete_your_background_check_step_completed ;;
    description: "Boolean for step completion"
  }

  dimension: minutes_in_contractor_onboarding {
    type: number
    sql: ${TABLE}.minutes_in_contractor_onboarding ;;
    description: "minutes to complete checklist"
  }

#}

}
