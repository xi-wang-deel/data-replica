view: eor_contract_history {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_eor.eor_contract_history
    -- if prod -- analytics.dbt_eor.eor_contract_history
    ;;

  dimension: employee_address_changed {
    type: string
    sql: ${TABLE}."EMPLOYEE_ADDRESS_CHANGED" ;;
  }

  dimension: employee_email_changed {
    type: string
    sql: ${TABLE}."EMPLOYEE_EMAIL_CHANGED" ;;
  }

  dimension: employee_legal_name_changed {
    type: string
    sql: ${TABLE}."EMPLOYEE_LEGAL_NAME_CHANGED" ;;
  }


  dimension: employee_nationality_changed {
    type: string
    sql: ${TABLE}."EMPLOYEE_NATIONALITY_CHANGED" ;;
  }

  dimension: employee_personal_id_changed {
    type: string
    sql: ${TABLE}."EMPLOYEE_PERSONAL_ID_CHANGED" ;;
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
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
    drill_fields: []
  }
}
