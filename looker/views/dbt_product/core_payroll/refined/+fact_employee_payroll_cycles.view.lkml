include: "/looker/views/dbt_product/core_payroll/base/fact_employee_payroll_cycles.view.lkml"
view: +fact_employee_payroll_cycles {

  measure: average_time_to_process_payroll_days {
    description: "Average time from first payroll submission to first payment request created"
    type: average
    value_format_name: decimal_1
    sql: DATEDIFF(day, ${TABLE}."FIRST_PAYROLL_SUBMITTED_AT", ${TABLE}."PAYMENT_REQUEST_CREATED_AT");;
  }
  
}