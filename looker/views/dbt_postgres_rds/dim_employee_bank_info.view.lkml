view: dim_employee_bank_info {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_postgres_rds.dim_employee_bank_info
    -- if prod -- analytics.dbt_postgres_rds.dim_employee_bank_info
    ;;

  dimension: account_number {
    type: string
    sql: ${TABLE}."ACCOUNT_NUMBER" ;;
  }

  dimension: account_number_type {
    type: string
    sql: ${TABLE}."ACCOUNT_NUMBER_TYPE" ;;
  }

  dimension: bank_code_1 {
    type: string
    sql: ${TABLE}."BANK_CODE_1" ;;
  }

  dimension: bank_code_1_type {
    type: string
    sql: ${TABLE}."BANK_CODE_1_TYPE" ;;
  }

  dimension: bank_name {
    type: string
    sql: ${TABLE}."BANK_NAME" ;;
  }

  dimension: employee_profile_id {
    type: number
    sql: ${TABLE}."EMPLOYEE_PROFILE_ID" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  measure: count {
    type: count
    drill_fields: [bank_name]
  }
}
