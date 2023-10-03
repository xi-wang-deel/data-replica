include: "/looker/views/dbt_product/global_payroll/base/fact_gp_payroll_cycles.view.lkml"
view: +fact_gp_payroll_cycles {

  measure: count_cycle_biweekly {
    type: count
    label: "Count Cycle Biweekly"
    description: "Volume of payrolls events with BIWEEKLY cycle"
    filters: [cycle_type: "BIWEEKLY"]
  }

  measure: count_cycle_monthly {
    type: count
    label: "Count Cycle Monthly"
    description: "Volume of payrolls events with MONTHLY cycle"
    filters: [cycle_type: "MONTHLY"]
  }

  measure: count_cycle_bimonthly {
    type: count
    label: "Count Cycle Bimonthly"
    description: "Volume of payrolls events with BIMONTHLY cycle"
    filters: [cycle_type: "BIMONTHLY"]
  }

  measure: count_payroll_cycle {
    type: count_distinct
    sql: ${payroll_cycle_reference} ;;
    label: "Count Payroll Cycle"
    description: "Number of payroll cycles independent of the state"
  }

  measure: count_payroll_cycle_open {
    type: count_distinct
    sql: ${payroll_cycle_reference} ;;
    label: "Count Payroll Cycle Open"
    description: "Number of payroll cycles with state = OPEN"
    filters: [cycle_state: "OPEN"]
  }

  measure: count_payroll_cycle_closed {
    type: count_distinct
    sql: ${payroll_cycle_reference} ;;
    label: "Count Payroll Cycle Closed"
    description: "Number of payroll cycles with state = CLOSED"
    filters: [cycle_state: "CLOSED"]
  }

}
