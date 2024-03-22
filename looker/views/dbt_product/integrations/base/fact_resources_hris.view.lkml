view: fact_resources_hris {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.fact_resources_hris
    -- if prod -- analytics.dbt_product.fact_resources_hris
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

  dimension: integration_id {
    type: string
    sql: ${TABLE}."INTEGRATION_ID" ;;
  }

  dimension: integration_type {
    type: string
    sql: ${TABLE}."INTEGRATION_TYPE" ;;
  }

  dimension: is_deleted {
    type: yesno
    sql: ${TABLE}."IS_DELETED" ;;
  }

  dimension: is_gp_resource {
    type: yesno
    sql: ${TABLE}."IS_GP_RESOURCE" ;;
  }

  dimension: is_synced_now {
    type: yesno
    sql: ${TABLE}."IS_SYNCED_NOW" ;;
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

  dimension: resource_type {
    type: string
    sql: ${TABLE}."RESOURCE_TYPE" ;;
  }

  dimension: time_off_amount {
    type: number
    sql: ${TABLE}."TIME_OFF_AMOUNT" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
