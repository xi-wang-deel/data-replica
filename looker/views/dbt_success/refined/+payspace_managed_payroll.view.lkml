include: "/looker/views/dbt_success/base/payspace_managed_payroll.view.lkml"

view: +payspace_managed_payroll {

# #####################
# MEASURES
# #####################

#{

  measure: count_cases {
    group_label: "Payspace Managed Payroll Measures"
    type: count_distinct
    sql: ${unique_key};;
    description: "Count distinct Payspace Managed Payroll cases."
  }

  measure: sum_mrr_in_usd {
    group_label: "Payspace Managed Payroll Measures"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}.mrr_in_usd ;;
    description: "Sum of Payspace Managed Payroll MRR in USD."
  }

  measure: avg_days_implementation_duration {
    group_label: "Payspace Managed Payroll Measures"
    type: average
    sql: ${TABLE}.days_implementation_duration ;;
    description: "AVG Date difference between case created and expected go live."
  }

}
