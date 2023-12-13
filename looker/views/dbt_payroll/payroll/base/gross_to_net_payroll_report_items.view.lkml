view: gross_to_net_payroll_report_items {
  sql_table_name: "DBT_PAYROLL"."GROSS_TO_NET_PAYROLL_REPORT_ITEMS" ;;

  dimension: base_salary {
    type: string
    sql: ${TABLE}."BASE_SALARY" ;;
  }
  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }
  dimension: contract_oid {
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
  }
  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: employee_name {
    type: string
    sql: ${TABLE}."EMPLOYEE_NAME" ;;
  }
  dimension: employer_contribution {
    type: string
    sql: ${TABLE}."EMPLOYER_CONTRIBUTION" ;;
  }
  dimension: employer_cost {
    type: string
    sql: ${TABLE}."EMPLOYER_COST" ;;
  }
  dimension: eor_ops_current_paycycle_base_salary {
    type: string
    sql: ${TABLE}."EOR_OPS_CURRENT_PAYCYCLE_BASE_SALARY" ;;
  }
  dimension: eor_ops_net_salary {
    type: string
    sql: ${TABLE}."EOR_OPS_NET_SALARY" ;;
  }
  dimension: eor_ops_severance_payout {
    type: string
    sql: ${TABLE}."EOR_OPS_SEVERANCE_PAYOUT" ;;
  }
  dimension: eor_ops_vacation_accrual_payout {
    type: string
    sql: ${TABLE}."EOR_OPS_VACATION_ACCRUAL_PAYOUT" ;;
  }
  dimension: g2n_report_id {
    type: number
    sql: ${TABLE}."G2N_REPORT_ID" ;;
  }
  dimension: g2n_report_item_id {
    type: string
    sql: ${TABLE}."G2N_REPORT_ITEM_ID" ;;
  }
  dimension: gross_pay {
    type: string
    sql: ${TABLE}."GROSS_PAY" ;;
  }
  dimension: net_pay {
    type: string
    sql: ${TABLE}."NET_PAY" ;;
  }
  dimension: net_salary {
    type: string
    sql: ${TABLE}."NET_SALARY" ;;
  }
  dimension: not_paid_through_deel {
    type: string
    sql: ${TABLE}."NOT_PAID_THROUGH_DEEL" ;;
  }
  dimension: paid_through_deel {
    type: string
    sql: ${TABLE}."PAID_THROUGH_DEEL" ;;
  }
  dimension: total_severance_pay {
    type: string
    sql: ${TABLE}."TOTAL_SEVERANCE_PAY" ;;
  }
  dimension_group: updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: deleted {
    type: time
    description: "Date field to identify when the g2n report item was deleted, if so"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."DELETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: count_g2n_versions {
    type: number
    description: "Number of versions G2N has been created in"
    sql: ${TABLE}."COUNT_G2N_VERSIONS" ;;
  }

  dimension: is_last_version {
    type: yesno
    description: "Boolean field to identify if the G2N report item is deleted or not"
    sql: ${TABLE}."IS_LAST_VERSION" ;;
  }

  measure: count {
    type: count
    drill_fields: [employee_name]
  }

}
