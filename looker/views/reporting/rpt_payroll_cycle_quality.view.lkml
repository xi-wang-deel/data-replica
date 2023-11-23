view: rpt_payroll_cycle_quality {
  sql_table_name: "DBT_PAYROLL"."RPT_PAYROLL_CYCLE_QUALITY" ;;

  dimension: avg_tickets_per_payslip {
    type: number
    sql: ${TABLE}."AVG_TICKETS_PER_PAYSLIP" ;;
  }
  dimension: count_items_adjusted_on_payslip {
    type: number
    sql: ${TABLE}."COUNT_ITEMS_ADJUSTED_ON_PAYSLIP" ;;
  }
  dimension: count_messages_per_contract_per_cycle {
    type: number
    sql: ${TABLE}."COUNT_MESSAGES_PER_CONTRACT_PER_CYCLE" ;;
  }
  dimension: count_payslips {
    type: number
    sql: ${TABLE}."COUNT_PAYSLIPS" ;;
  }
  dimension: count_payslips_deleted_after_publishing {
    type: number
    sql: ${TABLE}."COUNT_PAYSLIPS_DELETED_AFTER_PUBLISHING" ;;
  }
  dimension: count_payslips_published_on_time {
    type: string
    sql: ${TABLE}."COUNT_PAYSLIPS_PUBLISHED_ON_TIME" ;;
  }
  dimension: count_payslips_with_items_adjusted_within_7_day_window {
    type: number
    sql: ${TABLE}."COUNT_PAYSLIPS_WITH_ITEMS_ADJUSTED_WITHIN_7_DAY_WINDOW" ;;
  }
  dimension: count_pcc_messages_per_cycle {
    type: number
    sql: ${TABLE}."COUNT_PCC_MESSAGES_PER_CYCLE" ;;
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
  dimension_group: last_payroll_approved {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."LAST_PAYROLL_APPROVED_AT" ;;
  }
  dimension_group: last_payroll_submitted {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."LAST_PAYROLL_SUBMITTED_AT" ;;
  }
  dimension: payroll_cycle_reference {
    type: string
    sql: ${TABLE}."PAYROLL_CYCLE_REFERENCE" ;;
  }
  dimension: payroll_event_id {
    type: string
    primary_key: yes
    sql: ${TABLE}."PAYROLL_EVENT_ID" ;;
  }

  measure: count {
    type: count
  }
}
