view: fincrime_risk_scoring_client {
  sql_table_name:
  -- if dev -- dev_analytics.dbt_machine_learning.fincrime_risk_scoring_client
  -- if prod -- analytics.dbt_machine_learning.fincrime_risk_scoring_client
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

  dimension: score_aborted_contracts {
    type: number
    sql: ${TABLE}.score_aborted_contracts ;;
  }

  dimension: score_aborted_contracts_rate {
    type: number
    sql: ${TABLE}.score_aborted_contracts_rate ;;
  }

  dimension: score_admin_tag {
    type: number
    sql: ${TABLE}.score_admin_tag ;;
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

  dimension: score_client_kyc {
    type: number
    sql: ${TABLE}.score_client_kyc ;;
  }

  dimension: score_due_payments_rate {
    type: number
    sql: ${TABLE}.score_due_payments_rate ;;
  }

  dimension: score_duplicate_eor {
    type: number
    sql: ${TABLE}.score_duplicate_eor ;;
  }

  dimension: score_duplicate_ic {
    type: number
    sql: ${TABLE}.score_duplicate_ic ;;
  }

  dimension: score_cdd1_status {
    type: number
    sql: ${TABLE}.score_cdd1_status ;;
  }

  dimension: score_cdd2_status {
    type: number
    sql: ${TABLE}.score_cdd2_status ;;
  }

  dimension: score_ever_blocked {
    type: number
    sql: ${TABLE}.score_ever_blocked ;;
  }

  dimension: score_failed_charge_back {
    type: number
    sql: ${TABLE}.score_failed_charge_back ;;
  }

  dimension: score_failed_payments_rate {
    type: number
    sql: ${TABLE}.score_failed_payments_rate ;;
  }

  dimension: score_first_invoice_review {
    type: number
    sql: ${TABLE}.score_first_invoice_review ;;
  }

  dimension: score_first_successful_payment {
    type: number
    sql: ${TABLE}.score_first_successful_payment ;;
  }

  dimension: score_has_chargebacks {
    type: number
    sql: ${TABLE}.score_has_chargebacks ;;
  }

  dimension: score_kyc_status {
    type: number
    sql: ${TABLE}.score_kyc_status ;;
  }

  dimension: score_large_offcycles_rate {
    type: number
    sql: ${TABLE}.score_large_offcycles_rate ;;
  }

  dimension: score_last_month_payment {
    type: number
    sql: ${TABLE}.score_last_month_payment ;;
  }

  dimension: score_login_recent {
    type: number
    sql: ${TABLE}.score_login_recent ;;
  }

  dimension: score_number_of_active_contracts {
    type: number
    sql: ${TABLE}.score_number_of_active_contracts ;;
  }

  dimension: score_number_of_payment_methods {
    type: number
    sql: ${TABLE}.score_number_of_payment_methods ;;
  }

  dimension: score_onboarding_completed {
    type: number
    sql: ${TABLE}.score_onboarding_completed ;;
  }

  dimension: score_paid_invoices {
    type: number
    sql: ${TABLE}.score_paid_invoices ;;
  }

  dimension: score_periodic_automation_rule {
    type: number
    sql: ${TABLE}.score_periodic_automation_rule ;;
  }

  dimension: score_periodic_canceled_invoices {
    type: number
    sql: ${TABLE}.score_periodic_canceled_invoices ;;
  }

  dimension: score_periodic_failed_invoices {
    type: number
    sql: ${TABLE}.score_periodic_failed_invoices ;;
  }

  dimension: score_recent {
    type: number
    sql: ${TABLE}.score_recent ;;
  }

  dimension: score_risky_payment_method_used {
    type: number
    sql: ${TABLE}.score_risky_payment_method_used ;;
  }

  dimension: score_successful_payments_contract_ratio {
    type: number
    sql: ${TABLE}.score_successful_payments_contract_ratio ;;
  }

  dimension: score_user_verified {
    type: number
    sql: ${TABLE}.score_user_verified ;;
  }

  #}

##################
#---MEASURES  ---#
##################

  measure: count {
    type: count
  }
}
