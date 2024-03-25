view: fincrime_risk_scoring_client {
  sql_table_name: "DBT_MACHINE_LEARNING"."FINCRIME_RISK_SCORING_CLIENT" ;;

  dimension: account_verification_normalized_risk_score {
    type: number
    sql: ${TABLE}."ACCOUNT_VERIFICATION_NORMALIZED_RISK_SCORE" ;;
  }
  dimension: client_payments_normalized_risk_score {
    type: number
    sql: ${TABLE}."CLIENT_PAYMENTS_NORMALIZED_RISK_SCORE" ;;
  }
  dimension: contracts_normalized_risk_score {
    type: number
    sql: ${TABLE}."CONTRACTS_NORMALIZED_RISK_SCORE" ;;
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
  dimension: score_aborted_contracts {
    type: number
    sql: ${TABLE}."SCORE_ABORTED_CONTRACTS" ;;
  }
  dimension: score_aborted_contracts_rate {
    type: number
    sql: ${TABLE}."SCORE_ABORTED_CONTRACTS_RATE" ;;
  }
  dimension: score_admin_tag {
    type: number
    sql: ${TABLE}."SCORE_ADMIN_TAG" ;;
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
  dimension: score_client_kyc {
    type: number
    sql: ${TABLE}."SCORE_CLIENT_KYC" ;;
  }
  dimension: score_due_payments_rate {
    type: number
    sql: ${TABLE}."SCORE_DUE_PAYMENTS_RATE" ;;
  }
  dimension: score_duplicate_eor {
    type: number
    sql: ${TABLE}."SCORE_DUPLICATE_EOR" ;;
  }
  dimension: score_duplicate_ic {
    type: number
    sql: ${TABLE}."SCORE_DUPLICATE_IC" ;;
  }
  dimension: score_edd1_status {
    alias: [score_cdd1_status]
    type: number
    sql: ${TABLE}."SCORE_CDD1_STATUS" ;;
  }
  dimension: score_edd2_status {
    alias: [score_cdd2_status]
    type: number
    sql: ${TABLE}."SCORE_CDD2_STATUS" ;;
  }
  dimension: score_ever_blocked {
    type: number
    sql: ${TABLE}."SCORE_EVER_BLOCKED" ;;
  }
  dimension: score_failed_charge_back {
    type: number
    sql: ${TABLE}."SCORE_FAILED_CHARGE_BACK" ;;
  }
  dimension: score_failed_payments_rate {
    type: number
    sql: ${TABLE}."SCORE_FAILED_PAYMENTS_RATE" ;;
  }
  dimension: score_first_invoice_review {
    type: number
    sql: ${TABLE}."SCORE_FIRST_INVOICE_REVIEW" ;;
  }
  dimension: score_first_successful_payment {
    type: number
    sql: ${TABLE}."SCORE_FIRST_SUCCESSFUL_PAYMENT" ;;
  }
  dimension: score_has_chargebacks {
    type: number
    sql: ${TABLE}."SCORE_HAS_CHARGEBACKS" ;;
  }
  dimension: score_kyc_status {
    type: number
    sql: ${TABLE}."SCORE_KYC_STATUS" ;;
  }
  dimension: score_large_offcycles_rate {
    type: number
    sql: ${TABLE}."SCORE_LARGE_OFFCYCLES_RATE" ;;
  }
  dimension: score_last_month_payment {
    type: number
    sql: ${TABLE}."SCORE_LAST_MONTH_PAYMENT" ;;
  }
  dimension: score_login_recent {
    type: number
    sql: ${TABLE}."SCORE_LOGIN_RECENT" ;;
  }
  dimension: score_number_of_active_contracts {
    type: number
    sql: ${TABLE}."SCORE_NUMBER_OF_ACTIVE_CONTRACTS" ;;
  }
  dimension: score_number_of_payment_methods {
    type: number
    sql: ${TABLE}."SCORE_NUMBER_OF_PAYMENT_METHODS" ;;
  }
  dimension: score_onboarding_completed {
    type: number
    sql: ${TABLE}."SCORE_ONBOARDING_COMPLETED" ;;
  }
  dimension: score_paid_invoices {
    type: number
    sql: ${TABLE}."SCORE_PAID_INVOICES" ;;
  }
  dimension: score_periodic_automation_rule {
    type: number
    sql: ${TABLE}."SCORE_PERIODIC_AUTOMATION_RULE" ;;
  }
  dimension: score_periodic_canceled_invoices {
    type: number
    sql: ${TABLE}."SCORE_PERIODIC_CANCELED_INVOICES" ;;
  }
  dimension: score_periodic_failed_invoices {
    type: number
    sql: ${TABLE}."SCORE_PERIODIC_FAILED_INVOICES" ;;
  }
  dimension: score_recent {
    type: number
    sql: ${TABLE}."SCORE_RECENT" ;;
  }
  dimension: score_risky_payment_method_used {
    type: number
    sql: ${TABLE}."SCORE_RISKY_PAYMENT_METHOD_USED" ;;
  }
  dimension: score_successful_payments_contract_ratio {
    type: number
    sql: ${TABLE}."SCORE_SUCCESSFUL_PAYMENTS_CONTRACT_RATIO" ;;
  }
  dimension: score_user_verified {
    type: number
    sql: ${TABLE}."SCORE_USER_VERIFIED" ;;
  }
  measure: count {
    type: count
  }
}
