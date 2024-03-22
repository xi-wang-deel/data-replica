view: fact_resources_bookkeeping {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.fact_resources_bookkeeping
    -- if prod -- analytics.dbt_product.fact_resources_bookkeeping
    ;;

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

  dimension: deel_error_message {
    type: string
    sql: ${TABLE}."DEEL_ERROR_MESSAGE" ;;
  }

  dimension: integration_type {
    type: string
    sql: ${TABLE}."INTEGRATION_TYPE" ;;
  }

  dimension: invoice_id {
    type: string
    sql: ${TABLE}."INVOICE_ID" ;;
  }

  dimension: is_deleted {
    type: yesno
    sql: ${TABLE}."IS_DELETED" ;;
  }

  dimension: is_first_sync_failure {
    type: yesno
    sql: ${TABLE}."IS_FIRST_SYNC_FAILURE" ;;
  }

  dimension: is_synced {
    type: yesno
    sql: ${TABLE}."IS_SYNCED" ;;
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: plugin_module {
    type: string
    sql: ${TABLE}."PLUGIN_MODULE" ;;
  }

  dimension: resource_id {
    type: number
    sql: ${TABLE}."RESOURCE_ID" ;;
  }

  dimension: resource_status {
    type: string
    sql: ${TABLE}."RESOURCE_STATUS" ;;
  }

  dimension: provider_error_message {
    type: string
    sql: ${TABLE}."PROVIDER_ERROR_MESSAGE" ;;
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
