view: payroll_settings_and_schedules {
  sql_table_name: "DBT_DEEL_EMPLOYMENT"."PAYROLL_SETTINGS_AND_SCHEDULES" ;;

  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."CREATED_AT" ;;
  }
  dimension: cycle_type {
    type: string
    sql: ${TABLE}."CYCLE_TYPE" ;;
  }
  dimension: experience_type {
    type: string
    sql: ${TABLE}."EXPERIENCE_TYPE" ;;
  }
  dimension: has_embedded_payroll_enabled {
    type: yesno
    sql: ${TABLE}."HAS_EMBEDDED_PAYROLL_ENABLED" ;;
  }
  dimension: icp_id {
    type: number
    sql: ${TABLE}."ICP_ID" ;;
  }
  dimension: is_payroll_entity_setting_active {
    type: yesno
    sql: ${TABLE}."IS_PAYROLL_ENTITY_SETTING_ACTIVE" ;;
  }
  dimension: lock_days_in_month {
    type: string
    sql: ${TABLE}."LOCK_DAYS_IN_MONTH" ;;
  }
  dimension: pay_days_in_month {
    type: string
    sql: ${TABLE}."PAY_DAYS_IN_MONTH" ;;
  }
  dimension: payroll_legal_entity_id {
    type: number
    sql: ${TABLE}."PAYROLL_LEGAL_ENTITY_ID" ;;
  }
  dimension: payroll_settings_id {
    type: string
    sql: ${TABLE}."PAYROLL_SETTINGS_ID" ;;
  }
  dimension_group: updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."UPDATED_AT" ;;
  }
  dimension: is_20th_cutoff {
    type: yesno
    sql: iff(${lock_days_in_month} ilike '%20%', true, false) ;;
  }
  measure: count {
    type: count
  }
}
