view: gross_to_net_payroll_reports {
  sql_table_name: "DBT_CORE_PAYROLL"."GROSS_TO_NET_PAYROLL_REPORTS" ;;

  dimension: g2n_report_id {
    primary_key: yes
    type: string
    sql: ${TABLE}."G2N_REPORT_ID" ;;
  }

  dimension: payroll_event_id {
    type: string
    label: "Payroll Event ID"
    sql: ${TABLE}."PAYROLL_EVENT_EXTERNAL_ID" ;;
  }

  dimension: client_legal_entity_id {
    type: number
    sql: ${TABLE}."CLIENT_LEGAL_ENTITY_ID" ;;
  }
  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension_group: deleted {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."DELETED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: has_blocking_errors {
    type: yesno
    sql: ${TABLE}."HAS_BLOCKING_ERRORS" ;;
  }
  dimension: icp_country_id {
    type: number
    sql: ${TABLE}."ICP_COUNTRY_ID" ;;
  }
  dimension: liabilities {
    type: number
    sql: ${TABLE}."LIABILITIES" ;;
  }
  dimension: net_salaries {
    type: number
    sql: ${TABLE}."NET_SALARIES" ;;
  }
  dimension: number_of_errors {
    type: number
    sql: ${TABLE}."NUMBER_OF_ERRORS" ;;
  }
  dimension: number_of_validations {
    type: number
    sql: ${TABLE}."NUMBER_OF_VALIDATIONS" ;;
  }
  dimension_group: pay {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."PAY_DATE" AS TIMESTAMP_NTZ) ;;
  }
  dimension: total_cost {
    type: number
    sql: ${TABLE}."TOTAL_COST" ;;
  }
  dimension: total_paid_through_deel {
    type: number
    sql: ${TABLE}."TOTAL_PAID_THROUGH_DEEL" ;;
  }
  dimension_group: updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: updater_id {
    type: number
    sql: ${TABLE}."UPDATER_ID" ;;
  }
  dimension_group: work_cycle_end {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."WORK_CYCLE_END" AS TIMESTAMP_NTZ) ;;
  }
  dimension_group: work_cycle_start {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."WORK_CYCLE_START" AS TIMESTAMP_NTZ) ;;
  }

  measure: count_deel_g2n {
    label: "Count of Deel G2N"
    type: count
  }
}
