include: "/looker/views/dbt_product/integrations/base/fact_resources_expense.view.lkml"
view: +fact_resources_expense {
  ### custom measures ###
  measure: count_sync_error {
    type: count_distinct
    sql: ${resource_id} ;;
    filters: [is_synced_first: "no"]
  }

  measure: error_rate {
    type: number
    value_format: "0.00\%"
    sql: ${count_sync_error}/${count} ;;
  }
}
