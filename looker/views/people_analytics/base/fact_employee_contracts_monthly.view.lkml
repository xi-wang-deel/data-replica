view: fact_employee_contracts_monthly {
  sql_table_name: "DBT_EMPLOYEES"."FACT_EMPLOYEE_CONTRACTS_MONTHLY" ;;

  dimension_group: activated_at {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."ACTIVATED_AT" ;;
  }
  dimension: client_legal_entity_id {
    type: number
    sql: ${TABLE}."CLIENT_LEGAL_ENTITY_ID" ;;
  }
  dimension: client_profile_id {
    type: number
    sql: ${TABLE}."CLIENT_PROFILE_ID" ;;
  }
  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }
  dimension: contract_oid {
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
  }
  dimension: contract_type_group {
    type: string
    sql: ${TABLE}."CONTRACT_TYPE_GROUP" ;;
  }
  dimension: contract_type_main {
    type: string
    sql: ${TABLE}."CONTRACT_TYPE_MAIN" ;;
  }
  dimension: contractor_profile_id {
    type: number
    sql: ${TABLE}."CONTRACTOR_PROFILE_ID" ;;
  }
  dimension_group: deactivated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."DEACTIVATED_AT" ;;
  }
  dimension_group: month {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."MONTH" ;;
  }
  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  dimension_group: termination_end {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."TERMINATION_END_DATE" ;;
  }
  dimension: was_terminated_this_month {
    type: yesno
    sql: ${TABLE}."WAS_TERMINATED_THIS_MONTH" ;;
  }
  measure: count {
    type: count
  }

  measure: count_active_contracts {
    type: count_distinct
    sql: ${contract_id} ;;
  }

  measure: count_terminated_contracts {
    type: count_distinct
    sql: ${contract_id} ;;
    filters: [was_terminated_this_month: "yes"]
  }

  measure: turnover_rate {
    type: number
    sql: ${count_terminated_contracts} / ${count_active_contracts} ;;
    value_format_name: percent_2
  }
}
