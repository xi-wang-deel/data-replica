view: fincrime_risk_scoring_organization {
  sql_table_name: "DBT_MACHINE_LEARNING"."FINCRIME_RISK_SCORING_ORGANIZATION" ;;

  dimension: account_verification_normalized_risk_score {
    type: number
    sql: ${TABLE}."ACCOUNT_VERIFICATION_NORMALIZED_RISK_SCORE" ;;
  }
  dimension: client_aggregation_normalized_risk_score {
    type: number
    sql: ${TABLE}."CLIENT_AGGREGATION_NORMALIZED_RISK_SCORE" ;;
  }
  dimension: client_payments_normalized_risk_score {
    type: number
    sql: ${TABLE}."CLIENT_PAYMENTS_NORMALIZED_RISK_SCORE" ;;
  }
  dimension: kyb_normalized_risk_score {
    type: number
    sql: ${TABLE}."KYB_NORMALIZED_RISK_SCORE" ;;
  }
  dimension: normalized_risk_score {
    type: number
    sql: ${TABLE}."NORMALIZED_RISK_SCORE" ;;
  }
  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  dimension: organization_normalized_risk_score {
    type: number
    sql: ${TABLE}."ORGANIZATION_NORMALIZED_RISK_SCORE" ;;
  }
  dimension: sales_trust_normalized_risk_score {
    type: number
    sql: ${TABLE}."SALES_TRUST_NORMALIZED_RISK_SCORE" ;;
  }
  dimension: score_admin_blocked {
    type: number
    sql: ${TABLE}."SCORE_ADMIN_BLOCKED" ;;
  }
  dimension: score_arr_amount {
    type: number
    sql: ${TABLE}."SCORE_ARR_AMOUNT" ;;
  }
  dimension: score_client_avg_account_verification {
    type: number
    sql: ${TABLE}."SCORE_CLIENT_AVG_ACCOUNT_VERIFICATION" ;;
  }
  dimension: score_client_avg_contracts {
    type: number
    sql: ${TABLE}."SCORE_CLIENT_AVG_CONTRACTS" ;;
  }
  dimension: score_client_avg_identity {
    type: number
    value_format_name: id
    sql: ${TABLE}."SCORE_CLIENT_AVG_IDENTITY" ;;
  }
  dimension: score_client_avg_payments {
    type: number
    sql: ${TABLE}."SCORE_CLIENT_AVG_PAYMENTS" ;;
  }
  dimension: score_company_linkedin_url_provided {
    type: number
    sql: ${TABLE}."SCORE_COMPANY_LINKEDIN_URL_PROVIDED" ;;
  }
  dimension: score_company_tier {
    type: number
    sql: ${TABLE}."SCORE_COMPANY_TIER" ;;
  }
  dimension: score_company_website_url_provided {
    type: number
    sql: ${TABLE}."SCORE_COMPANY_WEBSITE_URL_PROVIDED" ;;
  }
  dimension: score_edd1_review_status {
    alias: [score_cdd1_review_status]
    type: number
    sql: ${TABLE}."SCORE_CDD1_REVIEW_STATUS" ;;
  }
  dimension: score_edd2_review_status {
    alias: [score_cdd2_review_status]
    type: number
    sql: ${TABLE}."SCORE_CDD2_REVIEW_STATUS" ;;
  }
  dimension: score_has_account_onboarding_manager {
    type: number
    sql: ${TABLE}."SCORE_HAS_ACCOUNT_ONBOARDING_MANAGER" ;;
  }
  dimension: score_has_account_owner {
    type: number
    sql: ${TABLE}."SCORE_HAS_ACCOUNT_OWNER" ;;
  }
  dimension: score_has_csm {
    type: number
    sql: ${TABLE}."SCORE_HAS_CSM" ;;
  }
  dimension: score_has_early_invoice_processing {
    type: number
    sql: ${TABLE}."SCORE_HAS_EARLY_INVOICE_PROCESSING" ;;
  }
  dimension: score_has_salesforce_account {
    type: number
    sql: ${TABLE}."SCORE_HAS_SALESFORCE_ACCOUNT" ;;
  }
  dimension: score_hq_country {
    type: number
    sql: ${TABLE}."SCORE_HQ_COUNTRY" ;;
  }
  dimension: score_industry {
    type: number
    sql: ${TABLE}."SCORE_INDUSTRY" ;;
  }
  dimension: score_linked_legal_entities {
    type: number
    sql: ${TABLE}."SCORE_LINKED_LEGAL_ENTITIES" ;;
  }
  dimension: score_number_of_admins {
    type: number
    sql: ${TABLE}."SCORE_NUMBER_OF_ADMINS" ;;
  }
  dimension: score_number_of_teams {
    type: number
    sql: ${TABLE}."SCORE_NUMBER_OF_TEAMS" ;;
  }
  dimension: score_personal_linkedin_url_provided {
    type: number
    sql: ${TABLE}."SCORE_PERSONAL_LINKEDIN_URL_PROVIDED" ;;
  }
  dimension: score_recent_new_admin {
    type: number
    sql: ${TABLE}."SCORE_RECENT_NEW_ADMIN" ;;
  }
  dimension: score_screening_status {
    type: number
    sql: ${TABLE}."SCORE_SCREENING_STATUS" ;;
  }
  measure: count {
    type: count
  }
}
