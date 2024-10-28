include: "/looker/views/dbt_success/base/payspace_professional_services.view.lkml"

view: +payspace_professional_services {

# #####################
# MEASURES
# #####################

#{

  measure: count_cases {
    group_label: "Payspace Professional Services Measures"
    type: count_distinct
    sql: ${case_number};;
    description: "Count distinct Payspace Professional Services cases."
  }

  measure: sum_mrr_in_usd {
    group_label: "Payspace Professional Services Measures"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}.mrr_in_usd ;;
    description: "Sum of Payspace Professional Services MRR in USD."
  }

  measure: avg_days_implementation_duration {
    group_label: "Payspace Professional Services Measures"
    type: average
    sql: ${TABLE}.days_implementation_duration ;;
    description: "AVG Date difference between start and close date."
  }

}
