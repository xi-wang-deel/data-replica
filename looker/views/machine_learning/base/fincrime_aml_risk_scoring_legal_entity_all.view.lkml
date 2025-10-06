view: fincrime_aml_risk_scoring_legal_entity_all {
  sql_table_name:
  -- if dev -- dev_analytics.dbt_machine_learning.fincrime_aml_risk_scoring_legal_entity_all
  -- if prod -- analytics.dbt_machine_learning.fincrime_aml_risk_scoring_legal_entity_all
  ;;


  ##################
  #---VIEW ADMIN---#
  ##################

  ## Owner: Panayiotis Kattides
  ## Created date: 2025-05-08
  ## Updated date: 2025-05-26
  ## Description: View to showcase the calculated financial crime risk scoring for legal entities (full means not based on new cdd flow - includes all entities).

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
  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}.legal_entity_name ;;
  }
  dimension: legal_company_name {
    type: string
    sql: ${TABLE}.legal_company_name ;;
  }
  dimension: normalized_risk_score {
    type: number
    sql: ${TABLE}.normalized_risk_score ;;
  }
  dimension: risk_score {
    type: number
    sql: ${TABLE}.risk_score ;;
  }
  dimension: score_registration_country {
    type: number
    description: "Risk score associated with the legal entity's registration country."
    sql: ${TABLE}.score_registration_country ;;
  }
  dimension: score_operation_country {
    type: number
    description: "Risk score associated with the legal entity's operation country."
    sql: ${TABLE}.score_operation_country ;;
  }
  dimension: score_industry {
    type: number
    description: "Risk score associated with the legal entity's industry."
    sql: ${TABLE}.score_industry ;;
  }
  dimension: score_has_active_ic_contract {
    type: number
    description: "Risk score if the legal entity has active IC contracts."
    sql: ${TABLE}.score_has_active_ic_contract ;;
  }
  
  dimension: legal_entity_registration_country_code {
    type: string
    description: "Country code where the legal entity is registered."
    sql: ${TABLE}.legal_entity_registration_country_code ;;
  }
  
  dimension: legal_entity_operation_country_code {
    type: string
    description: "Country code where the legal entity operates."
    sql: ${TABLE}.legal_entity_operation_country_code ;;
  }
  
  dimension: legal_entity_industry {
    type: string
    description: "The industry of the legal entity."
    sql: ${TABLE}.legal_entity_industry ;;
  }
  
  dimension: has_active_ic_contract {
    type: yesno
    description: "Whether the legal entity has any active IC contracts."
    sql: ${TABLE}.has_active_ic_contract ;;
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
