view: fact_resources_slack {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.fact_resources_slack
    -- if prod -- analytics.dbt_product.fact_resources_slack
    ;;

  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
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
  dimension: is_synced_now {
    type: yesno
    sql: ${TABLE}."IS_SYNCED_NOW" ;;
  }
  dimension: is_worker_synced {
    type: yesno
    sql: ${TABLE}."IS_WORKER_SYNCED" ;;
  }
  dimension: organization_id {
    type: string
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  dimension: resource_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."RESOURCE_ID" ;;
  }
  dimension: resource_type {
    type: string
    sql: ${TABLE}."RESOURCE_TYPE" ;;
  }
  measure: count {
    type: count
  }

  measure: count_workers_synced {
    type: count
    filters: [is_worker_synced: "true"]
  }
}
