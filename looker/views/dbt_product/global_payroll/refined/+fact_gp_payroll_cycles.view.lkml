include: "/looker/views/dbt_product/global_payroll/base/fact_gp_payroll_cycles.view.lkml"
view: +fact_gp_payroll_cycles {

  measure: count_payroll_cycle {
    type: count_distinct
    sql: ${payroll_cycle_reference} ;;
    label: "Count Payroll Cycle"
    description: "Number of payroll cycles independent of the state"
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

  measure: count_payroll_cycle_open {
    type: count_distinct
    sql: ${payroll_cycle_reference} ;;
    label: "Count Payroll Cycle Open"
    group_label: "Metrics for payroll cycle status"
    description: "Number of payroll cycles with state = OPEN"
    filters: [cycle_state: "OPEN"]
  }

  measure: count_payroll_cycle_closed {
    type: count_distinct
    sql: ${payroll_cycle_reference} ;;
    label: "Count Payroll Cycle Closed"
    group_label: "Metrics for payroll cycle status"
    description: "Number of payroll cycles with state = CLOSED"
    filters: [cycle_state: "CLOSED"]
  }

  measure: count_payroll_submitted {
    type: count
    label: "Count Payroll Submitted"
    group_label: "Metrics for payroll status"
    description: "Volume of payrolls events with status = SUBMITTED. A submitted payroll is a payroll with action = SUBMIT_REPORT"
    filters: [is_payroll_submitted: "yes"]
  }

  measure: count_payroll_published {
    type: count
    label: "Count Payroll Published"
    group_label: "Metrics for payroll status"
    description: "Volume of payrolls events with status = PUBLISHED. A published payroll is a payroll with action = PUBLISH"
    filters: [is_payroll_published: "yes"]
  }

  measure: count_payroll_processed {
    type: count
    label: "Count Payroll Processed"
    group_label: "Metrics for payroll status"
    description: "Volume of payrolls events with status = PROCESSED. A processed payroll is a payroll with action = APPROVE"
    filters: [is_payroll_processed: "yes"]
  }
  measure: count_payroll_approved {
    type: count
    label: "Count Payroll Approved"
    group_label: "Metrics for payroll status"
    description: "Volume of payrolls events with status = APPROVED. An approved payroll is a payroll with action SELF_PAYMENT or DEEL_PAYMENT"
    filters: [is_payroll_approved: "yes"]
  }

  measure: count_payroll_re_submission {
    type: count
    label: "Count Payroll with re-Submission"
    group_label: "Metrics for payroll status"
    description: "Number of payroll event with at least 2 submission. Submission means payroll with action = SUBMIT_REPORT"
    filters: [last_payroll_submitted_date: "-NULL"]
  }

  measure: avg_hours_from_first_published_to_first_approved {
    type: average
    group_label: "Metrics for delta times"
    value_format_name: decimal_1
    description: "Average hours between a payroll being published and being approved"
    sql: ${hours_from_first_published_to_first_approved} ;;
  }

  measure: count_payroll_connect_entities {
    type: count_distinct
    label: "Count Payroll Connect Entities"
    description: "Number of entities with Payroll Connect featured enabled (is_soft_gp flag enabled)"
    sql: ${payroll_legal_entity_id} ;;
    filters: [is_soft_gp_enabled: "yes"]
  }

}
