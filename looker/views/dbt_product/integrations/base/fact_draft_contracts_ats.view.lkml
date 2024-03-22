view: fact_draft_contracts_ats {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.fact_draft_contracts_ats
    -- if prod -- analytics.dbt_product.fact_draft_contracts_ats
    ;;

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}."CONTRACT_TYPE" ;;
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: deleted {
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
    sql: CAST(${TABLE}."DELETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: draft_contract_id {
    type: number
    sql: ${TABLE}."DRAFT_CONTRACT_ID" ;;
  }

  dimension: has_active_ats_integration {
    type: yesno
    sql: ${TABLE}."HAS_ACTIVE_ATS_INTEGRATION" ;;
  }

  dimension: is_via_integration {
    type: yesno
    sql: ${TABLE}."IS_VIA_INTEGRATION" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
