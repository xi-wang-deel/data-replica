include: "../base/payroll_packages.view.lkml"
view: +payroll_packages {

  measure: count_g2n_3rd_party_uploaded {
    label: "Count of 3rd Party G2N"
    type: count
    filters: [is_soft_gp_enabled: "yes", package_type: "G2N"]
    description: "Count of G2N from a 3rd party (Payroll Connect) uploaded"
    drill_fields: [detail_payroll*]
  }

  measure: count_g2n_uploaded {
    label: "Count of ICP G2N"
    description: "Count of total ICP G2N uploaded (client payroll report)"
    type: count
    filters: [package_type: "G2N"]
  }

  measure: number_of_employees {
    label: "Number of Employees"
    description: "The number of employees in the payroll package"
    type: sum
    sql: ${TABLE}."NUMBER_OF_EMPLOYEES" ;;
  }

  measure: number_of_payslips {
    label: "Number of Payslips"
    description: "The number of payslips in the payroll package"
    type: sum
    sql: ${TABLE}."NUMBER_OF_PAYSLIPS" ;;
  }

  measure: last_dl_payslip_created_date {
    description: "The last date of payslip payroll package creation"
    type: date
    sql: max(case when ${vendor} = 'PAYSPACE' then ${created_date} end) ;;
  }
}
