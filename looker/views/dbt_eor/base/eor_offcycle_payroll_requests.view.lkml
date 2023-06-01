view: eor_offcycle_payroll_requests {
  sql_table_name: "DBT_DEEL_EOR_EXPERIENCE"."EOR_OFFCYCLE_PAYROLL_REQUESTS"
    ;;

  dimension: adjustment_request_id {
    type: string
    sql: ${TABLE}."ADJUSTMENT_REQUEST_ID" ;;
  }

  dimension: anytime_payroll_fee_usd {
    type: number
    sql: ${TABLE}."ANYTIME_PAYROLL_FEE_USD" ;;
  }

  dimension_group: created {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension_group: deel_reviewed {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."DEEL_REVIEWED_AT" ;;
  }

  dimension: employment_country {
    type: string
    sql: ${TABLE}."EMPLOYMENT_COUNTRY" ;;
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
  }

  dimension_group: estimated_payday {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."ESTIMATED_PAYDAY" ;;
  }

  dimension: hours_to_close {
    type: number
    sql: ${TABLE}."HOURS_TO_CLOSE" ;;
  }

  dimension: invoice_id {
    type: number
    sql: ${TABLE}."INVOICE_ID" ;;
  }

  dimension: is_active {
    type: yesno
    sql: ${TABLE}."IS_ACTIVE" ;;
  }

  dimension: one_off_payment_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."ONE_OFF_PAYMENT_ID" ;;
  }

  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}."PAYROLL_EVENT_ID" ;;
  }

  dimension: payroll_event_state {
    type: string
    sql: ${TABLE}."PAYROLL_EVENT_STATE" ;;
  }

  dimension_group: request_closed {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."REQUEST_CLOSED_AT" ;;
  }

  dimension: request_sla_hours {
    type: number
    sql: ${TABLE}."REQUEST_SLA_HOURS" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension_group: submitted {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."SUBMITTED_AT" ;;
  }

  dimension: submitted_by_profile_id {
    type: number
    sql: ${TABLE}."SUBMITTED_BY_PROFILE_ID" ;;
  }

  dimension_group: updated {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."UPDATED_AT" ;;
  }

  ############## CUSTOM DIMENSIONS ###################

  dimension: is_rejected {
    type: yesno
    sql: case when ${status} = "REJECTED" then 1 else 0 end;;
  }

  dimension: has_met_pmt_buffer_sla {
    type: yesno
    sql: case when ${payroll_event_state} = 'CLOSED' and  ${hours_to_close} >= ${request_sla_hours} then 1 else 0 end;;
  }

  dimension: has_missed_pmt_buffer_sla {
    type: yesno
    sql: case when ${payroll_event_state} = 'CLOSED' and  ${hours_to_close} <= ${request_sla_hours} then 1 else 0 end;;
  }

  dimension: hours_open {
    type: number
    sql:
      case
        when ${payroll_event_state} != 'CLOSED' then timestampdiff(hour, ${submitted_raw}, CURRENT_TIMESTAMP() )
        else ${request_sla_hours}
      end;;
  }

  dimension: hours_until_pmt_buffer_sla_breach {
    type: number
    sql: case when ${payroll_event_state} != 'CLOSED' then ${request_sla_hours} - ${hours_open} else 0 end ;;
  }

  ############## MEASURES ###################

  measure: count {
    type: count
    drill_fields: [drill_set*]
  }

  measure: count_payroll_closed {
    type: count
    description: "A filtered count of records with a payroll event state of Closed"
    filters: [payroll_event_state: "CLOSED"]
    drill_fields: [drill_set*]
  }

  measure: count_one_off_rejected {
    type: count
    description: "A filtered count of records with a one_off_payment status of Rejected"
    filters: [status: "REJECTED"]
    drill_fields: [drill_set*]
  }

  measure: count_one_off_approved {
    type: count
    description: "A filtered count of records with a one_off_payment status of Approved"
    filters: [status: "APPROVED"]
    drill_fields: [drill_set*]
  }

  measure: count_met_pmt_buffer_sla {
    type: count
    description: "A filtered count of records with that have met the PMT Buffer SLA"
    filters: [has_met_pmt_buffer_sla: "1"]
    drill_fields: [drill_set*]
  }

  measure: count_missed_pmt_buffer_sla {
    type: count
    description: "A filtered count of records with that have met the PMT Buffer SLA"
    filters: [has_missed_pmt_buffer_sla: "1"]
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

  measure: pct_met_pmt_buffer_sla {
    type: number
    description: "The percentage of one off payment requests that met the Payment Buffer SLA."
    sql: sum(${has_met_pmt_buffer_sla} / ${count}) ;;
  }

  measure: time_until_sla_breach {
    type: number
    description: "The percentage of one off payment requests that met the Payment Buffer SLA."
    sql:  ;;
}

############## SETS ###################

set:  drill_set {
  fields: [one_off_payment_id, status, payroll_event_state, employment_country, request_sla_hours, hours_to_close, submitted_date, request_closed_date]
}
}
