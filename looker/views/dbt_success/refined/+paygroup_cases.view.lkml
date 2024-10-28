include: "/looker/views/dbt_success/base/paygroup_cases.view.lkml"

view: +paygroup_cases {

# #####################
# MEASURES
# #####################

#{

  measure: count_cases {
    group_label: "Paygroup Case Measures"
    type: count_distinct
    sql: ${case_number};;
    description: "Count distinct Paygroup cases."
  }

  measure: sum_headcount_per_month {
    group_label: "Paygroup Case Measures"
    type: sum
    sql: ${TABLE}.headcount_per_month ;;
    description: "Sum of Paygroup headcount per month."
  }

  measure: sum_headcount_from_sales {
    group_label: "Paygroup Case Measures"
    type: sum
    sql: ${TABLE}.headcount_from_sales ;;
    description: "Sum of Paygroup headcount from sales."
  }

  measure: sum_estimated_mrr_in_usd {
    group_label: "Paygroup Case Measures"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}.estimated_mrr_in_usd ;;
    description: "Sum of Paygroup estimated MRR in USD. It's based on the headcount from sales."
  }

  measure: sum_estimated_hc_mrr_in_usd {
    group_label: "Paygroup Case Measures"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}.estimated_hc_mrr_in_usd ;;
    description: "SUM of Paygroup estimated headcount MRR in USD"
  }

  measure: sum_processing_fee_in_usd {
    group_label: "Paygroup Case Measures"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}.min_processing_fee_in_usd ;;
    description: "Sum of Paygroup processing fee in USD."
  }

  measure: sum_estimated_implementation_setup_fee_in_usd {
    group_label: "Paygroup Case Measures"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}.estimated_implementation_setup_fee_in_usd ;;
    description: "Sum of Paygroup estimated implementation setup fee in USD."
  }

  measure: sum_charge_per_employee_per_month_in_usd {
    group_label: "Paygroup Case Measures"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}.charge_per_employee_per_month_in_usd ;;
    description: "Sum of Paygroup charge per employee per month (PEPM) in USD."
  }

}
