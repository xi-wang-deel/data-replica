view: fincrime_risk_scoring_contractor {
  sql_table_name:
  -- if dev -- dev_analytics.dbt_machine_learning.fincrime_risk_scoring_contractor
  -- if prod -- analytics.dbt_machine_learning.fincrime_risk_scoring_contractor
  ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'' ;;
## Created date:;;
## Updated date:;;
## Description:' '.;;

#}


##################
#------SETS------#
##################

#{



#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: account_verification_normalized_risk_score {
    type: number
    sql: ${TABLE}.account_verification_normalized_risk_score ;;
  }

  dimension: client_payments_normalized_risk_score {
    type: number
    sql: ${TABLE}.client_payments_normalized_risk_score ;;
  }

  dimension: contracts_normalized_risk_score {
    type: number
    sql: ${TABLE}.contracts_normalized_risk_score ;;
  }

  dimension: deel_advance_normalized_risk_score {
    type: number
    sql: ${TABLE}.deel_advance_normalized_risk_score ;;
  }

  dimension: deel_card_normalized_risk_score {
    type: number
    sql: ${TABLE}.deel_card_normalized_risk_score ;;
  }

  dimension: identity_normalized_risk_score {
    type: number
    sql: ${TABLE}.identity_normalized_risk_score ;;
  }

  dimension: is_blocked {
    type: yesno
    sql: ${TABLE}.is_blocked ;;
  }

  dimension: normalized_risk_score {
    type: number
    sql: ${TABLE}.normalized_risk_score ;;
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}.profile_id ;;
  }

  dimension: score_aborted_payments {
    type: number
    sql: ${TABLE}.score_aborted_payments ;;
  }

  dimension: score_address_country {
    type: number
    sql: ${TABLE}.score_address_country ;;
  }

  dimension: score_admin_tag {
    type: number
    sql: ${TABLE}.score_admin_tag ;;
  }

  dimension: score_auto_approve_withdrawal {
    type: number
    sql: ${TABLE}.score_auto_approve_withdrawal ;;
  }

  dimension: score_beneficiary_name {
    type: number
    sql: ${TABLE}.score_beneficiary_name ;;
  }

  dimension: score_card_eligibility {
    type: number
    sql: ${TABLE}.score_card_eligibility ;;
  }

  dimension: score_changed_email {
    type: number
    sql: ${TABLE}.score_changed_email ;;
  }

  dimension: score_changed_name_after_kyc {
    type: number
    sql: ${TABLE}.score_changed_name_after_kyc ;;
  }

  dimension: score_changed_password {
    type: number
    sql: ${TABLE}.score_changed_password ;;
  }

  dimension: score_citizen_country {
    type: number
    sql: ${TABLE}.score_citizen_country ;;
  }

  dimension: score_client_exists {
    type: number
    sql: ${TABLE}.score_client_exists ;;
  }

  dimension: score_client_kyc {
    type: number
    sql: ${TABLE}.score_client_kyc ;;
  }

  dimension: score_contract_scope {
    type: number
    sql: ${TABLE}.score_contract_scope ;;
  }

  dimension: score_contract_status {
    type: number
    sql: ${TABLE}.score_contract_status ;;
  }

  dimension: score_contract_type {
    type: number
    sql: ${TABLE}.score_contract_type ;;
  }

  dimension: score_duplicate_client {
    type: number
    sql: ${TABLE}.score_duplicate_client ;;
  }

  dimension: score_duplicate_eor {
    type: number
    sql: ${TABLE}.score_duplicate_eor ;;
  }

  dimension: score_duplicate_ic {
    type: number
    sql: ${TABLE}.score_duplicate_ic ;;
  }

  dimension: score_early_withdrawal {
    type: number
    sql: ${TABLE}.score_early_withdrawal ;;
  }

  dimension: score_ever_blocked {
    type: number
    sql: ${TABLE}.score_ever_blocked ;;
  }

  dimension: score_failed_charge_back {
    type: number
    sql: ${TABLE}.score_failed_charge_back ;;
  }

  dimension: score_kyc_doc_expiration {
    type: number
    sql: ${TABLE}.score_kyc_doc_expiration ;;
  }

  dimension: score_kyc_doc_type {
    type: number
    sql: ${TABLE}.score_kyc_doc_type ;;
  }

  dimension: score_kyc_status {
    type: number
    sql: ${TABLE}.score_kyc_status ;;
  }

  dimension: score_legal_status {
    type: number
    sql: ${TABLE}.score_legal_status ;;
  }

  dimension: score_login_recent {
    type: number
    sql: ${TABLE}.score_login_recent ;;
  }

  dimension: score_many_withdrawal_methods {
    type: number
    sql: ${TABLE}.score_many_withdrawal_methods ;;
  }

  dimension: score_negative_balance {
    type: number
    sql: ${TABLE}.score_negative_balance ;;
  }

  dimension: score_number_of_active_contracts {
    type: number
    sql: ${TABLE}.score_number_of_active_contracts ;;
  }

  dimension: score_off_cycles {
    type: number
    sql: ${TABLE}.score_off_cycles ;;
  }

  dimension: score_onboarding_completed {
    type: number
    sql: ${TABLE}.score_onboarding_completed ;;
  }

  dimension: score_overdue_advances {
    type: number
    sql: ${TABLE}.score_overdue_advances ;;
  }

  dimension: score_payment_cycles {
    type: number
    sql: ${TABLE}.score_payment_cycles ;;
  }

  dimension: score_recent {
    type: number
    sql: ${TABLE}.score_recent ;;
  }

  dimension: score_recent_contract {
    type: number
    sql: ${TABLE}.score_recent_contract ;;
  }

  dimension: score_rfi {
    type: number
    sql: ${TABLE}.score_rfi ;;
  }

  dimension: score_risky_payment_method_used {
    type: number
    sql: ${TABLE}.score_risky_payment_method_used ;;
  }

  dimension: score_risky_withdrawal_method_added {
    type: number
    sql: ${TABLE}.score_risky_withdrawal_method_added ;;
  }

  dimension: score_risky_withdrawal_method_used {
    type: number
    sql: ${TABLE}.score_risky_withdrawal_method_used ;;
  }

  dimension: score_screening_sanctions {
    type: number
    sql: ${TABLE}.score_screening_sanctions ;;
  }

  dimension: score_screening_type {
    type: number
    sql: ${TABLE}.score_screening_type ;;
  }

  dimension: score_successful_withdrawals {
    type: number
    sql: ${TABLE}.score_successful_withdrawals ;;
  }

  dimension: score_tax_residence_country {
    type: number
    sql: ${TABLE}.score_tax_residence_country ;;
  }

  dimension: score_user_verified {
    type: number
    sql: ${TABLE}.score_user_verified ;;
  }

  dimension: withdrawals_normalized_risk_score {
    type: number
    sql: ${TABLE}.withdrawals_normalized_risk_score ;;
  }

  #}

##################
#---MEASURES  ---#
##################

  measure: count {
    type: count
    drill_fields: [score_beneficiary_name]
  }
}
