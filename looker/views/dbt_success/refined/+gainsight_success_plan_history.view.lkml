include: "/looker/views/dbt_success/base/gainsight_success_plan_history.view.lkml"

view: +gainsight_success_plan_history {

# #####################
# MEASURES
# #####################

#{

  measure: count_success_plan {
    group_label: "Success Plan Measures"
    type: count_distinct
    sql: ${success_plan_id};;
    description: "Count distinct success plans"
    drill_fields: [success_plan_id]
  }

}
