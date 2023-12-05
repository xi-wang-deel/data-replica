include: "/looker/views/dbt_payroll/global_payroll/base/fact_gp_payroll_cycles.view.lkml"
view: +fact_gp_payroll_cycles {

  measure: count_payroll_cycle {
    type: count_distinct
    sql: ${payroll_cycle_reference} ;;
    label: "Count Payroll Cycle References"
    description: "Number of payroll cycle references independent of the state"
  }

  measure: count_parallel_payroll_cycle {
    type: count
    filters: [is_parallel_payroll: "Yes"]
    label: "Count parallel Payroll"
    description: "Number of payroll events with PARALLEL payroll type"
  }

  measure: count_cycle_biweekly {
    type: count
    label: "Count Cycle Biweekly"
    group_label: "Metrics for payroll cycle frequency"
    description: "Volume of payrolls events with BIWEEKLY cycle"
    filters: [cycle_type: "BIWEEKLY"]
  }

  measure: count_cycle_monthly {
    type: count
    label: "Count Cycle Monthly"
    group_label: "Metrics for payroll cycle frequency"
    description: "Volume of payrolls events with MONTHLY cycle"
    filters: [cycle_type: "MONTHLY"]
  }

  measure: count_cycle_bimonthly {
    type: count
    label: "Count Cycle Bimonthly"
    group_label: "Metrics for payroll cycle frequency"
    description: "Volume of payrolls events with BIMONTHLY cycle"
    filters: [cycle_type: "BIMONTHLY"]
  }

  measure: count_payroll_open {
    type: count
    label: "Count Payroll Open"
    group_label: "Metrics for payroll cycle status"
    description: "Number of payroll with state = OPEN"
    filters: [cycle_state: "OPEN"]
  }

  measure: count_payroll_closed {
    type: count
    label: "Count Payroll Closed"
    group_label: "Metrics for payroll cycle status"
    description: "Number of payroll with state = CLOSED"
    filters: [cycle_state: "CLOSED"]
  }

  measure: count_payroll_locked {
    type: count
    label: "Count Payroll Locked"
    group_label: "Metrics for payroll cycle status"
    description: "Number of payroll with state = LOCKED"
    filters: [cycle_state: "LOCKED"]
  }

  measure: count_payroll_submitted {
    type: count
    label: "Count Payroll Submitted"
    group_label: "Metrics for payroll status"
    description: "Volume of payroll events with status submitted by client"
    filters: [is_payroll_submitted: "yes"]
  }

  measure: count_payroll_published {
    type: count
    label: "Count Payroll Published"
    group_label: "Metrics for payroll status"
    description: "Volume of payroll events with status published by PRM"
    filters: [is_payroll_published: "yes"]
  }

  measure: count_payroll_approved {
    type: count
    label: "Count Payroll Approved"
    group_label: "Metrics for payroll status"
    description: "Volume of payroll events with status APPROVED by client"
    filters: [is_payroll_approved: "yes"]
  }

  measure: count_payroll_re_submission {
    type: count
    label: "Count Payroll with re-Submission"
    group_label: "Metrics for payroll status"
    description: "Number of payroll event with at least 2 submission. Submission means payroll with action = SUBMIT_REPORT"
    filters: [last_payroll_submitted_date: "-NULL"]
  }

  measure: avg_hours_between_published_to_approved {
    type: average
    group_label: "Metrics for delta times"
    value_format_name: decimal_1
    description: "Average hours between a payroll being PUBLISHED by PRM and being APPROVED by client"
    sql: ${hours_between_published_to_approved} ;;
  }

  measure: avg_hours_between_submitted_to_approved {
    type: average
    group_label: "Metrics for delta times"
    value_format_name: decimal_1
    description: "Average hours between a payroll report being SUBMITTED by client and being APPROVED by client"
    sql: ${hours_between_submitted_to_approved} ;;
  }

  measure: avg_hours_between_submitted_to_prm_uploaded {
    type: average
    group_label: "Metrics for delta times"
    value_format_name: decimal_1
    description: "Average hours between a payroll report being SUBMITTED by client and G2N and Payslips being UPLOADED by PRM"
    sql: ${hours_between_submitted_to_prm_uploaded} ;;
  }

  measure: count_payroll_connect_entities {
    type: count_distinct
    label: "Count Payroll Connect Entities"
    description: "Number of entities with Payroll Connect featured enabled (is_soft_gp flag enabled)"
    sql: ${payroll_legal_entity_id} ;;
    filters: [is_soft_gp_enabled: "yes"]
  }

}
