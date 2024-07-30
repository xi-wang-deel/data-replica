view: fact_gp_offcycle_payroll_requests {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_payroll.fact_gp_offcycle_payroll_requests
    -- if prod -- analytics.dbt_payroll.fact_gp_offcycle_payroll_requests
    ;;

  dimension_group: approved {
    type: time
    datatype: timestamp
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."APPROVED_AT" ;;
  }

  dimension: client_team_id {
    type: string
    sql: ${TABLE}."CLIENT_TEAM_ID" ;;
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
  }

  dimension: payroll_event_status {
    type: string
    sql: ${TABLE}."CYCLE_ACTION_STATE" ;;
  }

  dimension_group: cycle_end {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."CYCLE_END_DATE" ;;
  }

  dimension_group: cycle_start {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."CYCLE_START_DATE" ;;
  }

  dimension: employee_status {
    type: string
    sql: ${TABLE}."EMPLOYEE_STATUS" ;;
  }

  dimension: employment_id {
    type: string
    sql: ${TABLE}."EMPLOYMENT_ID" ;;
  }
  dimension: employment_payroll_event_id {
    type: number
    sql: ${TABLE}."EMPLOYMENT_PAYROLL_EVENT_ID" ;;
  }

  dimension: gp_contract_id {
    type: string
    sql: ${TABLE}."GP_CONTRACT_ID" ;;
  }

  dimension: hours_open_payment {
    type: number
    sql: ${TABLE}."HOURS_OPEN_PAYMENT" ;;
  }

  dimension: hours_open_prm_calculation {
    type: number
    sql: ${TABLE}."HOURS_OPEN_PRM_CALCULATION" ;;
  }

  dimension: hours_open_prm_processing {
    type: number
    sql: ${TABLE}."HOURS_OPEN_PRM_PROCESSING" ;;
  }

  dimension: hours_open_total {
    type: number
    sql: ${TABLE}."HOURS_OPEN_TOTAL" ;;
  }

  dimension: icp_id {
    type: string
    sql: ${TABLE}."ICP_ID" ;;
  }

  dimension: is_created_by_admin {
    type: yesno
    sql: ${TABLE}."IS_CREATED_BY_ADMIN" ;;
  }

  dimension: is_payment_completed {
    type: yesno
    sql: ${TABLE}."IS_PAYMENT_COMPLETED" ;;
  }

  dimension: is_payroll_cycle_closed {
    type: yesno
    sql: ${TABLE}."IS_PAYROLL_CYCLE_CLOSED" ;;
  }

  dimension_group: payment_completed {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."PAYMENT_COMPLETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: payment_created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."PAYMENT_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: payment_request_id {
    type: string
    sql: ${TABLE}."PAYMENT_REQUEST_ID" ;;
  }

  dimension: payment_request_status {
    type: string
    sql: ${TABLE}."PAYMENT_REQUEST_STATUS" ;;
  }

  dimension: payroll_cycle_reference {
    type: string
    sql: ${TABLE}."PAYROLL_CYCLE_REFERENCE" ;;
  }

  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}."PAYROLL_EVENT_ID" ;;
    link: {
      label: "Go to Admin"
      url: "https://admin.deel.network/payroll/gp/cycles/{{value}}"
    }
  }

  dimension: payroll_event_state {
    type: string
    sql: ${TABLE}."CYCLE_STATE" ;;
  }
  dimension: payroll_legal_entity_id {
    type: number
    sql: ${TABLE}."PAYROLL_LEGAL_ENTITY_ID" ;;
  }

  dimension_group: published {
    type: time
    datatype: timestamp
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."PUBLISHED_AT" ;;
  }

  dimension_group: report_submitted {
    type: time
    datatype: timestamp
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."REPORT_SUBMITTED_AT" ;;
  }

  dimension_group: payment_request_issued_at {
    type: time
    datatype: timestamp
    timeframes: [raw, time, date, week, month, quarter, year]
    description: "Date the off-cycle payroll cycle moved to deel-payment or self payment state "
    sql: ${TABLE}."PAYMENT_REQUEST_ISSUED_AT" ;;
  }

  dimension_group: cycle_closed {
    type: time
    datatype: date
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."CYCLE_CLOSED_AT" ;;
  }

  measure: count {
    type: count
  }
}
