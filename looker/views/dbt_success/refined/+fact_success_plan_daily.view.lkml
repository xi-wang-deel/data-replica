include: "/looker/views/dbt_success/base/fact_success_plan_daily.view.lkml"

view: +fact_success_plan_daily {

# #####################
# MEASURES
# #####################

#{

  measure: count_success_plan {
    group_label: "SP Measures"
    type: count_distinct
    sql: ${success_plan_id};;
    description: "Count distinct success plans"
  }

}
