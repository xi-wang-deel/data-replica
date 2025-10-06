view: fincrime_aml_risk_scoring_legal_entity {
  sql_table_name:
  -- if dev -- dev_analytics.dbt_machine_learning.fincrime_aml_risk_scoring_legal_entity
  -- if prod -- analytics.dbt_machine_learning.fincrime_aml_risk_scoring_legal_entity
  ;;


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
    sql: ${TABLE}.legal_entity_id ;;
  }
  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
  }
  dimension: client_normalized_risk_score {
    type: number
    sql: ${TABLE}.client_normalized_risk_score ;;
  }
  dimension: legal_entity_normalized_risk_score {
    type: number
    sql: ${TABLE}.legal_entity_normalized_risk_score ;;
  }
  dimension: organization_normalized_risk_score {
    type: number
    sql: ${TABLE}.organization_normalized_risk_score ;;
  }
  dimension: normalized_risk_score {
    type: number
    sql: ${TABLE}.normalized_risk_score ;;
  }
  dimension: risk_score {
    type: number
    sql: ${TABLE}.risk_score ;;
  }
  dimension: score_active_monitoring {
    type: number
    sql: ${TABLE}.score_active_monitoring ;;
  }
  dimension: score_active_products {
    type: number
    sql: ${TABLE}.score_active_products ;;
  }
  dimension: score_adverse_media {
    type: number
    sql: ${TABLE}.score_adverse_media ;;
  }
  dimension: score_client_payments_per_contract {
    type: number
    sql: ${TABLE}.score_client_payments_per_contract ;;
  }
  dimension: score_high_risk_industry {
    type: number
    sql: ${TABLE}.score_high_risk_industry ;;
  }
  dimension: score_legal_entity_operation_country_risk {
    type: number
    sql: ${TABLE}.score_legal_entity_operation_country_risk ;;
  }
  dimension: score_legal_entity_registration_country_risk {
    type: number
    sql: ${TABLE}.score_legal_entity_registration_country_risk ;;
  }
  dimension: score_recently_incrorporated {
    type: number
    sql: ${TABLE}.score_recently_incrorporated ;;
  }
  dimension: score_ubo_citizenship_country {
    type: number
    sql: ${TABLE}.score_ubo_citizenship_country ;;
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
