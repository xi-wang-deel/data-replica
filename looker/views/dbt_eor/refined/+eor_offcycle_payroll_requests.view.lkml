include: "/looker/views/dbt_eor/base/eor_offcycle_payroll_requests.view.lkml"
view: +eor_offcycle_payroll_requests {

  ############## CUSTOM DIMENSIONS ###################

  dimension: is_rejected {
    type: yesno
    sql: case when ${request_status} = "REJECTED" then 1 else 0 end;;
  }

  dimension: odp_total_processing_sla {
    type: number
    hidden: no
    sql: (${odp_payroll_processing_sla} + ${odp_payment_processing_sla}) ;;
    description: "On-demand Payroll total processing SLA (payroll + payment processing) in days"
  }

  dimension: odp_payroll_processing_sla_hours {
    type: number
    hidden: yes
    sql: ${odp_payroll_processing_sla} * 24;;
    description: "On-demand Payroll payroll processing time SLA in hours"
  }

  dimension: odp_payment_processing_sla_hours {
    type: number
    hidden: yes
    sql: ${odp_payment_processing_sla} * 24;;
    description: "On-demand Payroll payment processing time SLA in hours"
  }

  dimension: odp_total_processing_sla_hours {
    type: number
    hidden: yes
    sql: ${odp_total_processing_sla} * 24;;
    description: "On-demand Payroll total processing time SLA in hours"
  }

  dimension: is_prm_sla_met {
    type: yesno
    sql: ${is_payroll_cycle_closed} = true and ${hours_open_prm} <= ${odp_payroll_processing_sla_hours} ;;
  }

  dimension: is_prm_sla_missed {
    type: yesno
    sql:  ${hours_open_prm} > ${odp_payroll_processing_sla_hours} ;;
  }

  dimension: is_payment_sla_met {
    type: yesno
    sql: ${is_payment_completed} = true and ${hours_open_payment} <= ${odp_payment_processing_sla_hours} ;;
  }

  dimension: is_payment_sla_missed {
    type: yesno
    sql:${hours_open_payment} > ${odp_payment_processing_sla_hours} ;;
  }

  dimension: is_client_sla_met {
    type: yesno
    sql: ${is_payment_completed} = true and ${hours_open_total} <= ${odp_total_processing_sla_hours} ;;
  }

  dimension: is_client_sla_missed {
    type: yesno
    sql: ${hours_open_total} > ${odp_total_processing_sla_hours} ;;
  }

  dimension: hours_until_prm_sla_breach {
    type: number
    sql: case when ${is_payroll_cycle_closed} = false or ${payroll_event_state} is null then ${odp_payroll_processing_sla_hours} - ${hours_open_prm} else 0 end ;;
  }

  dimension: hours_until_payment_sla_breach {
    type: number
    sql: case when ${is_payment_completed} = false then  ${odp_payment_processing_sla_hours} - ${hours_open_payment} else 0 end ;;
  }

  dimension: hours_until_client_sla_breach {
    type: number
    sql: case when ${is_payment_completed} = false then  ${odp_total_processing_sla_hours} - ${hours_open_total} else 0 end ;;
  }

  dimension: odp_request_categories {
    type: string
    description: "Custom categories for ODP requests based on both status and payroll event state"
    sql:
      case
        when ${request_status} not in ('APPROVED', 'AWAITING_DEEL_PROCESSING') then 'Other'
        when ${request_status} = 'AWAITING_DEEL_PROCESSING' and ${payroll_event_id} is null then 'Pending'
        when ${request_status} = 'APPROVED' and ${payroll_event_state} != 'CLOSED' then 'Deel Processing'
        when ${request_status} = 'APPROVED' and ${payroll_event_state} = 'CLOSED' then 'Closed'
      end;;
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

  measure: count_one_off_rejected {
    type: count
    description: "A filtered count of records with a one_off_payment status of Rejected"
    filters: [request_status: "REJECTED"]
    drill_fields: [drill_set*]
  }

  measure: count_one_off_approved {
    type: count
    description: "A filtered count of records with a one_off_payment status of Approved"
    filters: [request_status: "APPROVED"]
    drill_fields: [drill_set*]
  }

  measure: count_met_prm_sla {
    type: count
    description: "A filtered count of records with that have met the PMT Buffer SLA"
    filters: [is_prm_sla_met: "yes"]
    drill_fields: [drill_set*]
  }

  measure: count_missed_prm_sla {
    type: count
    description: "A filtered count of records with that have met the PMT Buffer SLA"
    filters: [is_prm_sla_missed: "yes"]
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

  measure: count_met_client_sla {
    type: count
    description: "A filtered count of records with that have met the payment ops Buffer SLA"
    filters: [is_client_sla_met: "yes"]
    drill_fields: [drill_set*]
  }

  measure: count_missed_client_sla {
    type: count
    description: "A filtered count of records with that have met the payment ops Buffer SLA"
    filters: [is_client_sla_missed: "yes"]
    drill_fields: [drill_set*]
  }

  measure: pct_rejected {
    type: number
    description: "The percentage of one off payment requests with a Rejected status."
    sql: sum(${is_rejected} / ${count}) ;;
  }

  measure: revenue_anytime_payroll_fee_usd {
    type: sum
    description: "A sum of revenue from the anytime_payroll_fee invoice line item associated with each one off payment request"
    sql: ${anytime_payroll_fee_usd} ;;
  }

  measure: pct_met_prm_sla {
    type: number
    description: "The percentage of one off payment requests that met the PRM Buffer SLA."
    sql: ${count_met_prm_sla} / ${count} ;;
    value_format: "0.00%"
  }

  measure: pct_met_payment_sla {
    type: number
    description: "The percentage of one off payment requests that met the Payment Buffer SLA."
    sql:${count_met_payment_sla} / ${count} ;;
    value_format: "0.00%"
  }

  measure: pct_met_client_sla {
    type: number
    description: "The percentage of one off payment requests that met the Client Buffer SLA."
    sql:${count_met_client_sla} / ${count} ;;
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
    fields: [one_off_payment_id, request_status, employment_country, submitted_time, payroll_event_state, cycle_closed_time, payment_request_status, payment_completed_time, payroll_event_id]
  }
}
