include: "/looker/views/dbt_product/integrations/base/fact_resources_bookkeeping.view.lkml"
view: +fact_resources_bookkeeping {
  ### custom measures ###
  measure: count_sync_error {
    type: count_distinct
    sql: ${resource_id} ;;
    filters: [is_synced_first: "no"]
  }

  measure: error_rate {
    type: number
    value_format: "0.00%"
    sql: ${count_sync_error}/${count} ;;
  }

  measure: count_synced_invoice {
    type: count_distinct
    sql: ${invoice_id} ;;
    filters: [is_synced_now: "yes", plugin_module: "bill_sync"]
  }
}
