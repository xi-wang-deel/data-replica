include: "/looker/views/dbt_product/integrations/base/fact_resources_hris.view.lkml"
view: +fact_resources_hris {

measure: sum_time_off_amount {
  type: sum
  sql: ${time_off_amount} ;;
}

}
