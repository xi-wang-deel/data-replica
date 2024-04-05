view: dim_deel_employment_entities {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_payroll.dim_payroll_entities
    -- if prod -- analytics.dbt_payroll.dim_payroll_entities
    ;;

  dimension: country_code {
    type: string
    sql: ${TABLE}."COUNTRY_CODE" ;;
  }
  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: cycle_type {
    type: string
    sql: ${TABLE}."CYCLE_TYPE" ;;
  }
  dimension: icp_id {
    type: number
    sql: ${TABLE}."ICP_ID" ;;
  }
  dimension: is_payroll_entity_active {
    type: yesno
    sql: ${TABLE}."IS_PAYROLL_ENTITY_ACTIVE" ;;
  }
  dimension: is_payroll_entity_setting_active {
    type: yesno
    sql: ${TABLE}."IS_PAYROLL_ENTITY_SETTING_ACTIVE" ;;
  }
  dimension: is_gp_expenses_enabled {
    type: yesno
    sql: ${TABLE}."IS_GP_EXPENSES_ENABLED" ;;
  }
  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_NAME" ;;
  }
  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  dimension: payment_method {
    type: string
    sql: ${TABLE}."PAYMENT_METHOD" ;;
  }
  dimension: payroll_legal_entity_id {
    type: number
    sql: ${TABLE}."PAYROLL_LEGAL_ENTITY_ID" ;;
  }
  dimension_group: updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  measure: count {
    type: count
    drill_fields: [legal_entity_name]
  }
}
