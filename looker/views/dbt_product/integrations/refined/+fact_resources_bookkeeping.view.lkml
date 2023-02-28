include: "/looker/views/dbt_product/integrations/base/fact_resources_bookkeeping.view.lkml"
view: +fact_resources_bookkeeping {
  ### custom dimension ###
  dimension: error_message {
    type: string
    sql: coalesce(${deel_error_message}, ${provider_error_message}) ;;
  }

  ### custom measures ###
  measure: count_sync_error {
    type: count_distinct
    sql: ${resource_id} ;;
    filters: [is_first_sync_failure: "yes"]
  }

  measure: error_rate {
    type: number
    value_format: "0.00%"
    sql: ${count_sync_error}/${count} ;;
  }

  measure: count_synced_invoice {
    type: count_distinct
    sql: ${invoice_id} ;;
    filters: [is_synced: "yes", plugin_module: "bill_sync"]
  }
}
