view: upselling_deel_shield {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.upselling_deel_shield
    -- if prod -- analytics.dbt_product.upselling_deel_shield
    ;;

  dimension_group: contractor_shielded_contract_created {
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
    sql: ${TABLE}."CONTRACTOR_SHIELDED_CONTRACT_CREATED_AT" ;;
  }

  dimension: contractor_shielded_contract_id {
    type: number
    sql: ${TABLE}."CONTRACTOR_SHIELDED_CONTRACT_ID" ;;
  }

  dimension: event_name {
    type: string
    sql: ${TABLE}."EVENT_NAME" ;;
  }

  dimension_group: event_timestamp {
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
    sql: ${TABLE}."EVENT_TIMESTAMP" ;;
  }

  dimension: global_parameter_account {
    type: string
    sql: ${TABLE}."GLOBAL_PARAMETER_ACCOUNT" ;;
  }

  dimension: global_parameter_profile_id {
    type: string
    sql: ${TABLE}."GLOBAL_PARAMETER_PROFILE_ID" ;;
  }

  dimension: global_parameter_user_id {
    type: string
    sql: ${TABLE}."GLOBAL_PARAMETER_USER_ID" ;;
  }

  dimension: heap_domain {
    type: string
    sql: ${TABLE}."HEAP_DOMAIN" ;;
  }

  dimension: heap_event_id {
    type: number
    sql: ${TABLE}."HEAP_EVENT_ID" ;;
  }

  dimension_group: msa_contract_created {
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
    sql: ${TABLE}."MSA_CONTRACT_CREATED_AT" ;;
  }

  dimension: msa_contract_id {
    type: number
    sql: ${TABLE}."MSA_CONTRACT_ID" ;;
  }

  dimension: parameter_slide_name {
    type: string
    sql: ${TABLE}."PARAMETER_SLIDE_NAME" ;;
  }

  dimension: shield_msa_contract_after_click {
    type: number
    sql: ${TABLE}."SHIELD_MSA_CONTRACT_AFTER_CLICK" ;;
  }


##### MEASURES #####


  measure: count {
    type: count
    drill_fields: [event_name, parameter_slide_name]
  }

  measure: unique_clicks_on_upselling {
    type: count_distinct
    sql: ${heap_event_id} ;;
    drill_fields: [parameter_slide_name, event_name]
  }

  measure: shield_contracts_from_upselling {
    type: count_distinct
    sql: ${shield_msa_contract_after_click} ;;
    drill_fields: [parameter_slide_name, event_name]
  }
}
