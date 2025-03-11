include: ../base/gross_to_net_payroll_reports.view.lkml
view: +gross_to_net_payroll_reports {

#########################
#---CUSTOM DIMENSIONS---#
#########################


#########################
#---CUSTOM MEASURES---#
#########################

  measure: count_active_g2n {
    type: count
    label: "Count Active G2N"
    description: "Number of G2N report without blocking error or has not been deleted. It is the payroll cycle final G2N"
    filters: [has_blocking_errors: "no", deleted_at_date: "NULL"]
    drill_fields: [detail*]
  }

  measure: count_g2n_blocking_error {
    type: count
    label: "Count G2N with Blocking Error"
    description: "Number of G2N reports with blocking error (has_blocking_errors = yes)"
    filters: [has_blocking_errors: "yes"]
    drill_fields: [detail*]
  }

  measure: count_g2n_error {
    type: count
    label: "Count G2N with Error"
    description: "Number of G2N reports with error. The error could be or not a block error"
    filters: [number_of_errors: ">0"]
    drill_fields: [detail*]
  }

  measure: g2n_total_cost {
    type: sum
    value_format_name: decimal_2
    sql: ${total_cost} ;;
    label: "Employer Cost"
    description: "Total employer cost for G2Ns without blocking error and not deleted"
    filters: [has_blocking_errors: "no", deleted_at_date: "NULL"]
    drill_fields: [detail*]
  }

  measure: g2n_liabilities {
    type: sum
    value_format_name: decimal_2
    sql: ${liabilities} ;;
    label: "Liabilities"
    description: "Liabilities for G2Ns without blocking error and not deleted"
    filters: [has_blocking_errors: "no", deleted_at_date: "NULL"]
    drill_fields: [detail*]
  }

  measure: g2n_net_salaries {
    type: sum
    value_format_name: decimal_2
    sql: ${net_salaries} ;;
    label: "Net Salaries"
    description: "Net Salaries for G2Ns without blocking error and not deleted"
    filters: [has_blocking_errors: "no", deleted_at_date: "NULL"]
    drill_fields: [detail*]
  }

  measure: g2n_total_paid_through_deel {
    type: sum
    value_format_name: decimal_2
    sql: ${total_paid_through_deel} ;;
    label: "Total Paid Through Deel"
    description: "Total Paid Through Deel for G2Ns without blocking error and not deleted"
    filters: [has_blocking_errors: "no", deleted_at_date: "NULL"]
    drill_fields: [detail*]
  }

  measure: g2n_total_employees {
    type: sum
    value_format_name: decimal_0
    sql: ${total_employees}  ;;
    label: "Count of G2N Contracts"
    description: "Total contracts present in the G2N report"
    drill_fields: [detail*]
  }

  measure: count_deleted_g2n {
    type: count_distinct
    label: "Count Deleted G2N"
    sql: ${g2n_report_id} ;;
    description: "Number of G2N reports that have been deleted"
    filters: [deleted_at_date: "-NULL"]
    drill_fields: [detail*]
  }

  measure: max_created_date {
    type: date
    sql: max(${TABLE}.g2n_created_at) ;;
    description: "Last date when G2N have been created"
    drill_fields: [detail*]
  }

  measure: min_created_date {
    type: date
    sql: min(${TABLE}.g2n_created_at) ;;
    description: "First date when G2N have been created"
    drill_fields: [detail*]
  }

}
