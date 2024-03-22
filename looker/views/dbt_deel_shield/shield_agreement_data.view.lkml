view: shield_agreement_data {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_shield.shield_agreement_data
    -- if prod -- analytics.dbt_deel_shield.shield_agreement_data
    ;;

  dimension: agreement_id {
    type: number
    sql: ${TABLE}."AGREEMENT_ID" ;;
  }

  dimension: client_legal_entity_id {
    type: number
    sql: ${TABLE}."CLIENT_LEGAL_ENTITY_ID" ;;
  }

  dimension: client_organization_id {
    type: number
    sql: ${TABLE}."CLIENT_ORGANIZATION_ID" ;;
  }

  dimension_group: created {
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
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension: msa_contract_id {
    type: number
    sql: ${TABLE}."MSA_CONTRACT_ID" ;;
  }

  dimension: provider_id {
    type: number
    sql: ${TABLE}."PROVIDER_ID" ;;
  }

  dimension: provider_legal_entity_id {
    type: number
    sql: ${TABLE}."PROVIDER_LEGAL_ENTITY_ID" ;;
  }

  dimension: provider_organization_id {
    type: number
    sql: ${TABLE}."PROVIDER_ORGANIZATION_ID" ;;
  }

  dimension: shield_agreement_id {
    type: number
    sql: ${TABLE}."SHIELD_AGREEMENT_ID" ;;
  }

  dimension_group: updated {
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
    sql: ${TABLE}."UPDATED_AT" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
