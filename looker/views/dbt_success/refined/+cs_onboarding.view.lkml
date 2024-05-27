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

  measure: sum_days_onboarding_completion {
    group_label: "SP Onboarding Measures"
    type: sum
    sql: ${TABLE}.days_onboarding_completion ;;
    description: "Sum of the number of days between the actual start date and closed date of a success plan"
    drill_fields: [detail*]
  }

}
