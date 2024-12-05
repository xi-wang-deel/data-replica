view: fincrime_risk_scoring_organization {
  sql_table_name:
  -- if dev -- dev_analytics.dbt_machine_learning.fincrime_risk_scoring_organization
  -- if prod -- analytics.dbt_machine_learning.fincrime_risk_scoring_organization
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

  dimension: client_aggregation_normalized_risk_score {
    type: number
    sql: ${TABLE}.client_aggregation_normalized_risk_score ;;
  }

  dimension: client_payments_normalized_risk_score {
    type: number
    sql: ${TABLE}.client_payments_normalized_risk_score ;;
  }

  dimension: kyb_normalized_risk_score {
    type: number
    sql: ${TABLE}.kyb_normalized_risk_score ;;
  }

  dimension: normalized_risk_score {
    type: number
    sql: ${TABLE}.normalized_risk_score ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
  }

  dimension: organization_normalized_risk_score {
    type: number
    sql: ${TABLE}.organization_normalized_risk_score ;;
  }

  dimension: sales_trust_normalized_risk_score {
    type: number
    sql: ${TABLE}.sales_trust_normalized_risk_score ;;
  }

  dimension: score_admin_blocked {
    type: number
    sql: ${TABLE}.score_admin_blocked ;;
  }

  dimension: score_arr_amount {
    type: number
    sql: ${TABLE}.score_arr_amount ;;
  }

  dimension: score_client_avg_account_verification {
    type: number
    sql: ${TABLE}.score_client_avg_account_verification ;;
  }

  dimension: score_client_avg_contracts {
    type: number
    sql: ${TABLE}.score_client_avg_contracts ;;
  }

  dimension: score_client_avg_identity {
    type: number
    value_format_name: id
    sql: ${TABLE}.score_client_avg_identity ;;
  }

  dimension: score_client_avg_payments {
    type: number
    sql: ${TABLE}.score_client_avg_payments ;;
  }

  dimension: score_company_linkedin_url_provided {
    type: number
    sql: ${TABLE}.score_company_linkedin_url_provided ;;
  }

  dimension: score_company_tier {
    type: number
    sql: ${TABLE}.score_company_tier ;;
  }

  dimension: score_company_website_url_provided {
    type: number
    sql: ${TABLE}.score_company_website_url_provided ;;
  }

  dimension: score_cdd1_review_status {
    type: number
    sql: ${TABLE}.score_cdd1_review_status ;;
  }

  dimension: score_cdd2_review_status {
    type: number
    sql: ${TABLE}.score_cdd2_review_status ;;
  }

  dimension: score_has_account_onboarding_manager {
    type: number
    sql: ${TABLE}.score_has_account_onboarding_manager ;;
  }

  dimension: score_has_account_owner {
    type: number
    sql: ${TABLE}.score_has_account_owner ;;
  }

  dimension: score_has_csm {
    type: number
    sql: ${TABLE}.score_has_csm ;;
  }

  dimension: score_has_early_invoice_processing {
    type: number
    sql: ${TABLE}.score_has_early_invoice_processing ;;
  }

  dimension: score_has_salesforce_account {
    type: number
    sql: ${TABLE}.score_has_salesforce_account ;;
  }

  dimension: score_hq_country {
    type: number
    sql: ${TABLE}.score_hq_country ;;
  }

  dimension: score_industry {
    type: number
    sql: ${TABLE}.score_industry ;;
  }

  dimension: score_linked_legal_entities {
    type: number
    sql: ${TABLE}.score_linked_legal_entities ;;
  }

  dimension: score_number_of_admins {
    type: number
    sql: ${TABLE}.score_number_of_admins ;;
  }

  dimension: score_number_of_teams {
    type: number
    sql: ${TABLE}.score_number_of_teams ;;
  }

  dimension: score_personal_linkedin_url_provided {
    type: number
    sql: ${TABLE}.score_personal_linkedin_url_provided ;;
  }

  dimension: score_recent_new_admin {
    type: number
    sql: ${TABLE}.score_recent_new_admin ;;
  }

  dimension: score_screening_status {
    type: number
    sql: ${TABLE}.score_screening_status ;;
  }

 #}

##################
#---MEASURES  ---#
##################

  measure: count {
    type: count
  }
}
