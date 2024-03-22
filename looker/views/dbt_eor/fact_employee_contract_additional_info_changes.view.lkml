view: fact_employee_contract_additional_info_changes {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_eor.fact_employee_contract_additional_info_changes
    -- if prod -- analytics.dbt_eor.fact_employee_contract_additional_info_changes
    ;;

  dimension_group: change {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."CHANGE_DATE" ;;
  }

  dimension: change_type {
    type: string
    sql: ${TABLE}."CHANGE_TYPE" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: field_name {
    type: string
    sql: ${TABLE}."FIELD_NAME" ;;
  }

  dimension: path_name {
    type: string
    sql: ${TABLE}."PATH_NAME" ;;
  }

  dimension: compound_primary_key {
    primary_key: yes
    hidden: yes
    type: string
    sql: CONCAT(${TABLE}."CONTRACT_ID", ' ', ${TABLE}."FIELD_NAME",  ' ', ${TABLE}."CHANGE_DATE" ) ;;
  }

  measure: count {
    type: count
    drill_fields: [field_name, path_name]
  }
}
