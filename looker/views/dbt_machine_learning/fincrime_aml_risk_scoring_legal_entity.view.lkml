view: fincrime_aml_risk_scoring_legal_entity {
  sql_table_name: "DBT_MACHINE_LEARNING"."FINCRIME_AML_RISK_SCORING_LEGAL_ENTITY" ;;

  ##################
  #---VIEW ADMIN---#
  ##################

  ## Owner: Thomas Chan
  ## Created date: 2024-02-22
  ## Updated date: 2024-02-22
  ## Description: View to compare actual revenues and revenue targets, by month and revenue stream.

  ############
  #---SETS---#
  ############

  #{
  #}

  ##################
  #---DIMENSIONS---#
  ##################

  #{
  dimension: legal_entity_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."LEGAL_ENTITY_ID" ;;
  }
  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  dimension: client_normalized_risk_score {
    type: number
    sql: ${TABLE}."CLIENT_NORMALIZED_RISK_SCORE" ;;
  }
  dimension: legal_entity_normalized_risk_score {
    type: number
    sql: ${TABLE}."LEGAL_ENTITY_NORMALIZED_RISK_SCORE" ;;
  }
  dimension: organization_normalized_risk_score {
    type: number
    sql: ${TABLE}."ORGANIZATION_NORMALIZED_RISK_SCORE" ;;
  }
  dimension: normalized_risk_score {
    type: number
    sql: ${TABLE}."NORMALIZED_RISK_SCORE" ;;
  }
  dimension: risk_score {
    type: number
    sql: ${TABLE}."RISK_SCORE" ;;
  }
  dimension: score_active_monitoring {
    type: number
    sql: ${TABLE}."SCORE_ACTIVE_MONITORING" ;;
  }
  dimension: score_active_products {
    type: number
    sql: ${TABLE}."SCORE_ACTIVE_PRODUCTS" ;;
  }
  dimension: score_adverse_media {
    type: number
    sql: ${TABLE}."SCORE_ADVERSE_MEDIA" ;;
  }
  dimension: score_client_payments_per_contract {
    type: number
    sql: ${TABLE}."SCORE_CLIENT_PAYMENTS_PER_CONTRACT" ;;
  }
  dimension: score_high_risk_industry {
    type: number
    sql: ${TABLE}."SCORE_HIGH_RISK_INDUSTRY" ;;
  }
  dimension: score_legal_entity_operation_country_risk {
    type: number
    sql: ${TABLE}."SCORE_LEGAL_ENTITY_OPERATION_COUNTRY_RISK" ;;
  }
  dimension: score_legal_entity_registration_country_risk {
    type: number
    sql: ${TABLE}."SCORE_LEGAL_ENTITY_REGISTRATION_COUNTRY_RISK" ;;
  }
  dimension: score_recently_incrorporated {
    type: number
    sql: ${TABLE}."SCORE_RECENTLY_INCRORPORATED" ;;
  }
  dimension: score_ubo_citizenship_country {
    type: number
    sql: ${TABLE}."SCORE_UBO_CITIZENSHIP_COUNTRY" ;;
  }
  #}

  ##################
  #--- MEASURES ---#
  ##################

  #{
  measure: count {
    type: count
  }
  #}

}
