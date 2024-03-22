view: fact_resources_ats {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.fact_resources_ats
    -- if prod -- analytics.dbt_product.fact_resources_ats
    ;;

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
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

  dimension: draft_contract_id {
    type: string
    sql: ${TABLE}."DRAFT_CONTRACT_ID" ;;
  }

  dimension: draft_contract_status {
    type: string
    sql: ${TABLE}."DRAFT_CONTRACT_STATUS" ;;
  }

  dimension: draft_contract_type {
    type: string
    sql: ${TABLE}."DRAFT_CONTRACT_TYPE" ;;
  }

  dimension: integration_type {
    type: string
    sql: ${TABLE}."INTEGRATION_TYPE" ;;
  }

  dimension: is_deleted {
    type: yesno
    sql: ${TABLE}."IS_DELETED" ;;
  }

  dimension: is_synced_first {
    type: yesno
    sql: ${TABLE}."IS_SYNCED_FIRST" ;;
  }

  dimension: is_synced_now {
    type: yesno
    sql: ${TABLE}."IS_SYNCED_NOW" ;;
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: resource_id {
    type: number
    sql: ${TABLE}."RESOURCE_ID" ;;
  }

  dimension: resource_type {
    type: string
    sql: ${TABLE}."RESOURCE_TYPE" ;;
  }

  dimension_group: synced {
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
    sql: CAST(${TABLE}."SYNCED_AT" AS TIMESTAMP_NTZ) ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
