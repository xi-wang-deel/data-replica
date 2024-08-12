include: "/looker/views/dbt_payroll/payroll/base/fact_payslips.view.lkml"
view: +fact_payslips {

  measure: count_uploaded_5_days_before_cycle_end {
    type: count
    filters: [is_uploaded_5_days_before_cycle_end: "yes"]
    drill_fields: [contract.admin_payslip_link, payslip_id, payslip_created_date, cycle_start_date, cycle_end_date, payslip_status]
  }

  measure: pct_uploaded_5_days_before_cycle_end {
    type: number
    sql: ${count_uploaded_5_days_before_cycle_end} /  ${count};;
    value_format_name: percent_1
    drill_fields: [contract.admin_payslip_link, payslip_id, payslip_created_date, cycle_start_date, cycle_end_date, payslip_status]
  }

  measure: max_updated_date {
    type: date
    sql: max(${payslip_updated_date});;
    drill_fields: [contract.admin_payslip_link, payslip_id, payslip_created_date, cycle_start_date, cycle_end_date, payslip_status]
  }

  measure: count_payslip_packages {
    type: count_distinct
    sql: ${payroll_package_id} ;;
    description: "Number of distinct payslip package"
    drill_fields: [contract.admin_payslip_link, payslip_id, payslip_created_date, cycle_start_date, cycle_end_date, payslip_status]
  }

  measure: count_payslips {
    type: count_distinct
    sql: ${payslip_id} ;;
    description: "Number of distinct payslips"
    drill_fields: [contract.admin_payslip_link, payslip_id, payslip_created_date, cycle_start_date, cycle_end_date, payslip_status]
  }

}
