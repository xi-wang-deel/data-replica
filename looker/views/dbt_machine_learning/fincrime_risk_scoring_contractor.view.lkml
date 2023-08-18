view: fincrime_risk_scoring_contractor {
  sql_table_name: "DBT_MACHINE_LEARNING"."FINCRIME_RISK_SCORING_CONTRACTOR" ;;

  dimension: account_verification_normalized_risk_score {
    type: number
    sql: ${TABLE}."ACCOUNT_VERIFICATION_NORMALIZED_RISK_SCORE" ;;
  }
  dimension: basic_identity_normalized_risk_score {
    type: number
    value_format_name: id
    sql: ${TABLE}."BASIC_IDENTITY_NORMALIZED_RISK_SCORE" ;;
  }
  dimension: client_payments_normalized_risk_score {
    type: number
    sql: ${TABLE}."CLIENT_PAYMENTS_NORMALIZED_RISK_SCORE" ;;
  }
  dimension: contracts_normalized_risk_score {
    type: number
    sql: ${TABLE}."CONTRACTS_NORMALIZED_RISK_SCORE" ;;
  }
  dimension: deel_advance_normalized_risk_score {
    type: number
    sql: ${TABLE}."DEEL_ADVANCE_NORMALIZED_RISK_SCORE" ;;
  }
  dimension: deel_card_normalized_risk_score {
    type: number
    sql: ${TABLE}."DEEL_CARD_NORMALIZED_RISK_SCORE" ;;
  }
  dimension: identity_normalized_risk_score {
    type: number
    sql: ${TABLE}."IDENTITY_NORMALIZED_RISK_SCORE" ;;
  }
  dimension: is_blocked {
    type: yesno
    sql: ${TABLE}."IS_BLOCKED" ;;
  }
  dimension: normalized_risk_score {
    type: number
    sql: ${TABLE}."NORMALIZED_RISK_SCORE" ;;
  }
  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }
  dimension: score_aborted_payments {
    type: number
    sql: ${TABLE}."SCORE_ABORTED_PAYMENTS" ;;
  }
  dimension: score_address_country {
    type: number
    sql: ${TABLE}."SCORE_ADDRESS_COUNTRY" ;;
  }
  dimension: score_admin_tag {
    type: number
    sql: ${TABLE}."SCORE_ADMIN_TAG" ;;
  }
  dimension: score_auto_approve_withdrawal {
    type: number
    sql: ${TABLE}."SCORE_AUTO_APPROVE_WITHDRAWAL" ;;
  }
  dimension: score_beneficiary_name {
    type: number
    sql: ${TABLE}."SCORE_BENEFICIARY_NAME" ;;
  }
  dimension: score_card_eligibility {
    type: number
    sql: ${TABLE}."SCORE_CARD_ELIGIBILITY" ;;
  }
  dimension: score_changed_email {
    type: number
    sql: ${TABLE}."SCORE_CHANGED_EMAIL" ;;
  }
  dimension: score_changed_name_after_kyc {
    type: number
    sql: ${TABLE}."SCORE_CHANGED_NAME_AFTER_KYC" ;;
  }
  dimension: score_changed_password {
    type: number
    sql: ${TABLE}."SCORE_CHANGED_PASSWORD" ;;
  }
  dimension: score_citizen_country {
    type: number
    sql: ${TABLE}."SCORE_CITIZEN_COUNTRY" ;;
  }
  dimension: score_client_exists {
    type: number
    sql: ${TABLE}."SCORE_CLIENT_EXISTS" ;;
  }
  dimension: score_client_kyc {
    type: number
    sql: ${TABLE}."SCORE_CLIENT_KYC" ;;
  }
  dimension: score_contract_scope {
    type: number
    sql: ${TABLE}."SCORE_CONTRACT_SCOPE" ;;
  }
  dimension: score_contract_status {
    type: number
    sql: ${TABLE}."SCORE_CONTRACT_STATUS" ;;
  }
  dimension: score_contract_type {
    type: number
    sql: ${TABLE}."SCORE_CONTRACT_TYPE" ;;
  }
  dimension: score_duplicate_client {
    type: number
    sql: ${TABLE}."SCORE_DUPLICATE_CLIENT" ;;
  }
  dimension: score_duplicate_eor {
    type: number
    sql: ${TABLE}."SCORE_DUPLICATE_EOR" ;;
  }
  dimension: score_duplicate_ic {
    type: number
    sql: ${TABLE}."SCORE_DUPLICATE_IC" ;;
  }
  dimension: score_early_withdrawal {
    type: number
    sql: ${TABLE}."SCORE_EARLY_WITHDRAWAL" ;;
  }
  dimension: score_ever_blocked {
    type: number
    sql: ${TABLE}."SCORE_EVER_BLOCKED" ;;
  }
  dimension: score_failed_charge_back {
    type: number
    sql: ${TABLE}."SCORE_FAILED_CHARGE_BACK" ;;
  }
  dimension: score_kyc_doc_expiration {
    type: number
    sql: ${TABLE}."SCORE_KYC_DOC_EXPIRATION" ;;
  }
  dimension: score_kyc_doc_type {
    type: number
    sql: ${TABLE}."SCORE_KYC_DOC_TYPE" ;;
  }
  dimension: score_kyc_status {
    type: number
    sql: ${TABLE}."SCORE_KYC_STATUS" ;;
  }
  dimension: score_legal_status {
    type: number
    sql: ${TABLE}."SCORE_LEGAL_STATUS" ;;
  }
  dimension: score_login_recent {
    type: number
    sql: ${TABLE}."SCORE_LOGIN_RECENT" ;;
  }
  dimension: score_many_withdrawal_methods {
    type: number
    sql: ${TABLE}."SCORE_MANY_WITHDRAWAL_METHODS" ;;
  }
  dimension: score_negative_balance {
    type: number
    sql: ${TABLE}."SCORE_NEGATIVE_BALANCE" ;;
  }
  dimension: score_number_of_active_contracts {
    type: number
    sql: ${TABLE}."SCORE_NUMBER_OF_ACTIVE_CONTRACTS" ;;
  }
  dimension: score_off_cycles {
    type: number
    sql: ${TABLE}."SCORE_OFF_CYCLES" ;;
  }
  dimension: score_onboarding_completed {
    type: number
    sql: ${TABLE}."SCORE_ONBOARDING_COMPLETED" ;;
  }
  dimension: score_overdue_advances {
    type: number
    sql: ${TABLE}."SCORE_OVERDUE_ADVANCES" ;;
  }
  dimension: score_payment_cycles {
    type: number
    sql: ${TABLE}."SCORE_PAYMENT_CYCLES" ;;
  }
  dimension: score_recent {
    type: number
    sql: ${TABLE}."SCORE_RECENT" ;;
  }
  dimension: score_recent_contract {
    type: number
    sql: ${TABLE}."SCORE_RECENT_CONTRACT" ;;
  }
  dimension: score_rfi {
    type: number
    sql: ${TABLE}."SCORE_RFI" ;;
  }
  dimension: score_risky_payment_method_used {
    type: number
    sql: ${TABLE}."SCORE_RISKY_PAYMENT_METHOD_USED" ;;
  }
  dimension: score_risky_withdrawal_method_added {
    type: number
    sql: ${TABLE}."SCORE_RISKY_WITHDRAWAL_METHOD_ADDED" ;;
  }
  dimension: score_risky_withdrawal_method_used {
    type: number
    sql: ${TABLE}."SCORE_RISKY_WITHDRAWAL_METHOD_USED" ;;
  }
  dimension: score_screening_sanctions {
    type: number
    sql: ${TABLE}."SCORE_SCREENING_SANCTIONS" ;;
  }
  dimension: score_screening_type {
    type: number
    sql: ${TABLE}."SCORE_SCREENING_TYPE" ;;
  }
  dimension: score_successful_withdrawals {
    type: number
    sql: ${TABLE}."SCORE_SUCCESSFUL_WITHDRAWALS" ;;
  }
  dimension: score_tax_residence_country {
    type: number
    sql: ${TABLE}."SCORE_TAX_RESIDENCE_COUNTRY" ;;
  }
  dimension: score_user_verified {
    type: number
    sql: ${TABLE}."SCORE_USER_VERIFIED" ;;
  }
  dimension: withdrawals_normalized_risk_score {
    type: number
    sql: ${TABLE}."WITHDRAWALS_NORMALIZED_RISK_SCORE" ;;
  }
  measure: count {
    type: count
    drill_fields: [score_beneficiary_name]
  }
}
