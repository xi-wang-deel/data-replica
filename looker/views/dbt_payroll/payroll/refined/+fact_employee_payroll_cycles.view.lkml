include: "/looker/views/dbt_payroll/payroll/base/fact_employee_payroll_cycles.view.lkml"
view: +fact_employee_payroll_cycles {

  dimension: payment_completed_ontime {
    description: "Boolean field indicates whether the payment was after due date or not"
    type: yesno
    sql: ${TABLE}."PAY_CYCLE_DUE_DATE" >= ${TABLE}."PAYMENT_REQUEST_COMPLETED_AT";;
  }

  measure: average_time_to_process_payroll_days {
    description: "Average time from first payroll submission to first payment request created"
    type: average
    value_format_name: decimal_1
    sql: DATEDIFF(day, ${TABLE}."FIRST_PAYROLL_SUBMITTED_AT", ${TABLE}."PAYMENT_REQUEST_CREATED_AT");;
  }

  measure: average_time_late_payment_due_days {
    description: "Average number of days payment was sent after the expected payment date"
    type: average
    value_format_name: decimal_1
    sql: DATEDIFF(day, ${TABLE}."PAY_CYCLE_DUE_DATE", ${TABLE}."PAYMENT_REQUEST_COMPLETED_AT");;
  }

  measure: count_employments_with_recurring_items {
    description: "Count of employments with recurring items"
    type: count
    filters: [has_employee_recurring_items: "yes"]
  }

  measure: sum_quantity_recurring_items {
    description: "Sum of the quantity of recurring items"
    type: sum
    value_format_name: decimal_0
    sql: ${active_employee_recurring_items} ;;
  }

  measure: sum_amount_recurring_items {
    description: "Sum of the value of recurring items"
    type: sum
    value_format_name: decimal_1
    sql: ${amount_recurring_items} ;;
  }

}
