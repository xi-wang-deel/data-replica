view: dim_employee_bank_info {
  sql_table_name: "DBT_POSTGRES_RDS"."DIM_EMPLOYEE_BANK_INFO"
    ;;

  dimension: account_number {
    type: string
    sql: ${TABLE}."ACCOUNT_NUMBER" ;;
  }

  dimension: account_number_type {
    type: string
    sql: ${TABLE}."ACCOUNT_NUMBER_TYPE" ;;
  }

  dimension: account_type {
    type: string
    sql: ${TABLE}."ACCOUNT_TYPE" ;;
  }

  dimension: bank_code_1 {
    type: string
    sql: ${TABLE}."BANK_CODE_1" ;;
  }

  dimension: bank_code_1_type {
    type: string
    sql: ${TABLE}."BANK_CODE_1_TYPE" ;;
  }

  dimension: bank_code_2 {
    type: string
    sql: ${TABLE}."BANK_CODE_2" ;;
  }

  dimension: bank_code_2_type {
    type: string
    sql: ${TABLE}."BANK_CODE_2_TYPE" ;;
  }

  dimension: bank_name {
    type: string
    sql: ${TABLE}."BANK_NAME" ;;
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: employee_bank_info_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."EMPLOYEE_BANK_INFO_ID" ;;
  }

  dimension: employee_profile_id {
    type: number
    sql: ${TABLE}."EMPLOYEE_PROFILE_ID" ;;
  }

  dimension: payload {
    type: string
    sql: ${TABLE}."PAYLOAD" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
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
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  measure: count {
    type: count
    drill_fields: [bank_name]
  }
}
