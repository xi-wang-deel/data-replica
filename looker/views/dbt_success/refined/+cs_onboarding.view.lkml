include: "/looker/views/dbt_success/base/cs_onboarding.view.lkml"

view:  +cs_onboarding {

# #####################
# MEASURES
# #####################

#{

  measure: sum_sales_expected_total_quantity {
    group_label: "SP Sales Measures"
    type: sum
    sql: ${TABLE}.sales_expected_total_quantity ;;
    description: "Sum of the total expected sales quantity"
    drill_fields: [detail*]
  }

  measure: sum_sales_price_cpq {
    group_label: "SP Sales Measures"
    type: sum
    sql: ${TABLE}.sales_price_cpq ;;
    description: "Sum of sales price"
    drill_fields: [detail*]
  }

  measure: sum_employees_onboarded {
    group_label: "SP Onboarding Measures"
    type: sum
    sql: ${TABLE}.employees_onboarded ;;
    description: "Sum of employees onboarded"
    drill_fields: [detail*]
  }

  measure: sum_activated_contracts {
    group_label: "SP Contract Measures"
    type: sum
    sql: ${TABLE}.activated_contracts ;;
    description: "Sum of activated contracts within the success plan scope"
    drill_fields: [detail*]
  }

  measure: avg_days_onboarding_completion {
    group_label: "SP Onboarding Measures"
    type: average
    sql: ${TABLE}.days_onboarding_completion ;;
    description: "AVG of the number of days between the actual start date and closed date of a success plan"
    drill_fields: [detail*]
  }

  measure: sum_sales_expected_first_pay_cycle_quantity {
    group_label: "SP Sales Measures"
    type: sum
    sql: ${TABLE}.sales_expected_first_pay_cycle_quantity ;;
    description: "Sum of the first pay-cycle expected sales quantity"
    drill_fields: [detail*]
  }

  measure: sum_initial_mrr_sales {
    group_label: "SP Sales Measures"
    type: sum
    sql: ${TABLE}.initial_mrr_sales ;;
    description: "Sum of the intitial MRR from sales perspective"
    drill_fields: [detail*]
  }

  measure: sum_initial_mrr_obm {
    group_label: "SP Onboarding Measures"
    type: sum
    sql: ${TABLE}.initial_mrr_obm ;;
    description: "Sum of the intitial MRR from OBM perspective"
    drill_fields: [detail*]
  }

  measure: sum_realized_mrr {
    group_label: "SP Contract Measures"
    type: sum
    sql: ${TABLE}.realized_mrr ;;
    description: "Sum of the realized MRR"
    drill_fields: [detail*]
  }

  measure: count_success_plan {
    group_label: "SP Measures"
    type: count_distinct
    sql: ${TABLE}.success_plan_id ;;
    description: "Count distinct success plans"
    drill_fields: [detail*]
  }

}
