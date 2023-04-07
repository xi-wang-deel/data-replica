view: data_changes_management_logs {
  sql_table_name: "DBT_CORE_PAYROLL"."DATA_CHANGES_MANAGEMENT_LOGS"
    ;;

  dimension: change_log_id {
    type: number
    sql: ${TABLE}."CHANGE_LOG_ID" ;;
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

  dimension: data_point_id {
    type: number
    sql: ${TABLE}."DATA_POINT_ID" ;;
  }

  dimension: data_point_name {
    type: string
    sql: ${TABLE}."DATA_POINT_NAME" ;;
  }

  dimension: employee_contract_oid {
    type: string
    sql: ${TABLE}."EMPLOYEE_CONTRACT_OID" ;;
  }

  dimension: employment_country_code {
    type: string
    sql: ${TABLE}."EMPLOYMENT_COUNTRY_CODE" ;;
  }

  dimension: is_checked_by_prm {
    type: yesno
    sql: ${TABLE}."IS_CHECKED_BY_PRM" ;;
  }

  dimension_group: last_checked {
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
    sql: CAST(${TABLE}."LAST_CHECKED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: legal_entity_id {
    type: number
    sql: ${TABLE}."LEGAL_ENTITY_ID" ;;
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_NAME" ;;
  }

  dimension: pkey {
    type: string
    sql: ${TABLE}."PKEY" ;;
  }

  measure: count {
    type: count
    drill_fields: [legal_entity_name, data_point_name]
  }
}
