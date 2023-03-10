include: "/looker/views/dbt_product/api/base/fact_external_api_logs.view.lkml"
view: +fact_external_api_logs {

  measure: organization_count {
    type: count_distinct
    sql: ${organization_id} ;;
  }

  measure: resource_count {
    type: count_distinct
    sql: ${resource_id} ;;
  }

  measure: sum_off_cycle_payment_amount{
    type: sum
    sql: ${resource_amount};;
    value_format: "0.00,,\" M\""
    filters: [resource: "off-cycle-payments", method: "post"]
  }

}
