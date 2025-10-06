view: eor_offcycle_payroll_requests {
  sql_table_name:
    -- if dev -- dev_analytics.payroll.eor_offcycle_payroll_requests
    -- if prod -- analytics.payroll.eor_offcycle_payroll_requests
    ;;

  dimension: anytime_payroll_fee_usd {
    type: number
    sql: ${TABLE}."ANYTIME_PAYROLL_FEE_USD" ;;
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
  }

  dimension_group: created_at {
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

  dimension_group: cycle_closed {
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
    sql: ${TABLE}."CYCLE_CLOSED_AT" ;;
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
    sql: ${TABLE}."ESTIMATED_PAYDAY_AT" ;;
  }

  dimension: hours_open_payment {
    type: number
    sql: ${TABLE}."HOURS_OPEN_PAYMENT" ;;
    description: "Number of hours from On-demand payroll payment request created to payment request completed"
  }

  dimension: hours_open_prm {
    type: number
    sql: ${TABLE}."HOURS_OPEN_PRM" ;;
    description: "Number of hours from On-demand payroll request submitted to offcycle cycle closed"
  }

  dimension: hours_open_total {
    type: number
    sql: ${TABLE}."HOURS_OPEN_TOTAL" ;;
    description: "Number of hours from On-demand payroll request submitted to payment request completed"
  }

  dimension: hours_payroll_processing {
    type: number
    sql: ${TABLE}.hours_payroll_processing ;;
    description: "Hours, excluding weekends, between the ODP creation time and the payout request creation time"
  }

  dimension: invoice_id {
    type: number
    sql: ${TABLE}."INVOICE_ID" ;;
  }

  dimension: is_active {
    type: yesno
    sql: ${TABLE}."IS_ACTIVE" ;;
  }

  dimension: is_payment_completed {
    type: yesno
    sql: ${TABLE}."IS_PAYMENT_COMPLETED" ;;
  }

  dimension: is_payroll_cycle_closed {
    type: yesno
    sql: ${TABLE}."IS_PAYROLL_CYCLE_CLOSED" ;;
  }

  dimension: is_ongoing_termination {
    type: yesno
    sql: ${TABLE}.is_ongoing_termination ;;
  }

  dimension: one_off_payment_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."ON_DEMAND_PAYROLL_ID" ;;
  }

  dimension: one_off_payment_initiated_by {
    type: string
    sql: ${TABLE}."ONE_OFF_PAYMENT_INITIATED_BY" ;;
  }

  dimension_group: payment_completed {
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
    sql: CAST(${TABLE}."PAYMENT_COMPLETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: payment_created {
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
    sql: CAST(${TABLE}."PAYMENT_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: payment_request_id {
    type: number
    sql: ${TABLE}."PAYMENT_REQUEST_ID" ;;
  }

  dimension: payment_request_status {
    type: string
    sql: ${TABLE}."PAYMENT_REQUEST_STATUS" ;;
  }

  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}."PAYROLL_EVENT_ID" ;;
    link: {
      label: "Go to Admin"
      url: "https://admin.deel.network/payroll/eor/cycles/{{value}}"
    }
    description: "Payroll event id with the link to admin cycle page"
  }

  dimension: payroll_event_state {
    type: string
    sql: ${TABLE}."PAYROLL_EVENT_STATE" ;;
  }

  dimension: request_status {
    type: string
    sql: ${TABLE}."REQUEST_STATUS" ;;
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

  dimension_group: first_request_created {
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
    sql: ${TABLE}.first_request_created_at ;;
  }

  dimension: odp_payroll_processing_sla {
    type: number
    sql: ${TABLE}."ODP_PAYROLL_PROCESSING_SLA" ;;
    description: "On-demand payroll SLAs for processing payroll in specific country (# days: 1 = 24hrs)"
  }

  dimension: odp_payment_processing_sla {
    type: number
    sql: ${TABLE}."ODP_PAYMENT_PROCESSING_SLA" ;;
    description: "On-demand payroll SLAs for processing payment in specific country (# days: 1 = 24hrs)"
  }

  dimension: off_cycle_type {
    type: string
    sql: ${TABLE}.off_cycle_type ;;
    description: "The type of the cycle when it is Offcycle. E.g, ESTIMATED"
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
