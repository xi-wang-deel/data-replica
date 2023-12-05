include: "/looker/views/dbt_payroll/global_payroll/base/fact_gp_offcycle_payroll_requests.view.lkml"
view: +fact_gp_offcycle_payroll_requests {

  ############## CUSTOM DIMENSIONS ###################

  dimension: is_prm_calculation_sla_met {
    type: yesno
    sql: ${published_date} is not null and ${hours_open_prm_calculation} <= 24 ;;
  }

  dimension: is_prm_calculation_sla_missed {
    type: yesno
    sql:  ${hours_open_prm_calculation} > 24;;
  }

  dimension: is_prm_processing_sla_met {
    type: yesno
    sql: ${approved_date} is not null and ${hours_open_prm_processing} <= 24 ;;
  }

  dimension: is_prm_processing_sla_missed {
    type: yesno
    sql:  ${hours_open_prm_processing} > 24;;
  }

  dimension: is_payment_sla_met {
    type: yesno
    sql: ${is_payment_completed} = true and ${hours_open_payment} <= 24 ;;
  }

  dimension: is_payment_sla_missed {
    type: yesno
    sql:${hours_open_payment} > 24;;
  }

  dimension: hours_until_prm_calculation_sla_breach {
    type: number
    sql: case when ${published_date} is not null then 24 - ${hours_open_prm_calculation} else 0 end ;;
  }

  dimension: hours_until_prm_processing_sla_breach {
    type: number
    sql: case when ${approved_date} is not null then 24 - ${hours_open_prm_processing} else 0 end ;;
  }

  dimension: hours_until_payment_sla_breach {
    type: number
    sql: case when ${is_payment_completed} = false then  24 - ${hours_open_payment} else 0 end ;;
  }

  ############## MEASURES ###################

  measure: count {
    type: count
    drill_fields: [drill_set*]
  }

  measure: count_payroll_cycles {
    type: count_distinct
    description: "Distinct count of Offcycles defined by unique occurence of the payroll event id"
    sql: ${payroll_event_id} ;;
    drill_fields: [drill_set*]
  }

  measure: count_closed_payroll_cycles {
    type: count_distinct
    description: "A filtered distinct count of Offcycles defined by unique occurence of the payroll event id with a payroll event state of Closed"
    sql: ${payroll_event_id} ;;
    filters: [payroll_event_state: "CLOSED"]
    drill_fields: [drill_set*]
  }

  measure: count_request_payroll_closed {
    type: count
    description: "A filtered count of records with a payroll event state of Closed"
    filters: [payroll_event_state: "CLOSED"]
    drill_fields: [drill_set*]
  }

  measure: count_payment_completed {
    type: count
    description: "A filtered count of records with payment request completed"
    filters: [payment_completed_date: "not null"]
    drill_fields: [drill_set*]
  }

  measure: count_met_prm_calculation_sla {
    type: count
    description: "A filtered count of records that have met the PRM Package Calculation SLA"
    filters: [is_prm_calculation_sla_met: "yes"]
    drill_fields: [drill_set*]
  }

  measure: count_missed_prm_calculation_sla {
    type: count
    description: "A filtered count of records that have missed the PRM Package Calculation SLA"
    filters: [is_prm_calculation_sla_missed: "yes"]
    drill_fields: [drill_set*]
  }

  measure: count_met_prm_processing_sla {
    type: count
    description: "A filtered count of records that have met the PRM Package Processing SLA"
    filters: [is_prm_processing_sla_met: "yes"]
    drill_fields: [drill_set*]
  }

  measure: count_missed_prm_processing_sla {
    type: count
    description: "A filtered count of records that have missed the PRM Package Processing SLA"
    filters: [is_prm_processing_sla_missed: "yes"]
    drill_fields: [drill_set*]
  }

  measure: count_met_payment_sla {
    type: count
    description: "A filtered count of records with that have met the payment ops Buffer SLA"
    filters: [is_payment_sla_met: "yes"]
    drill_fields: [drill_set*]
  }

  measure: count_missed_payment_sla {
    type: count
    description: "A filtered count of records with that have met the payment ops Buffer SLA"
    filters: [is_payment_sla_missed: "yes"]
    drill_fields: [drill_set*]
  }

  measure: pct_met_prm_calculation_sla {
    type: number
    description: "The percentage of GP Off-cycle requests that met the PRM Package Calculation SLA."
    sql: ${count_met_prm_calculation_sla} / ${count} ;;
    value_format: "0.00%"
  }

  measure: pct_met_prm_processing_sla {
    type: number
    description: "The percentage of GP Off-cycle requests that met the PRM Package Processing SLA."
    sql: ${count_met_prm_processing_sla} / ${count} ;;
    value_format: "0.00%"
  }

  measure: pct_met_payment_sla {
    type: number
    description: "The percentage of one off payment requests that met the Payment Buffer SLA."
    sql:${count_met_payment_sla} / ${count} ;;
    value_format: "0.00%"
  }

  measure: average_request_processed_per_cycle {
    type: number
    description: "For requests that are in a closed cycle, average number of requests per cycle"
    sql: iff(${count_closed_payroll_cycles} = 0, null, ${count_request_payroll_closed}/${count_closed_payroll_cycles}) ;;
    drill_fields: [count_request_payroll_closed, count_closed_payroll_cycles]
    value_format: "0"
  }

############## SETS ###################

  set:  drill_set {
    fields: [payroll_event_id, payroll_event_state, cycle_closed_time, report_submitted_time, published_time, approved_time,  payment_request_status, payment_created_time, payment_completed_time]
  }

}
