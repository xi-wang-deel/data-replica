view: fact_gp_activity {
  sql_table_name: "DBT_GLOBAL_PAYROLL"."FACT_GP_ACTIVITY"
    ;;

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: contract_oid {
    type: number
    description: "Unique identifier for a contract"
    sql: ${TABLE}."CONTRACT_OID" ;;
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}."CONTRACT_TYPE" ;;
  }

  dimension_group: date {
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
    sql: ${TABLE}."DATE" ;;
  }

  dimension_group: start_effective_date {
    type: time
    description: "GP Employees` start date"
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
    sql: ${TABLE}."START_EFFECTIVE_DATE" ;;
  }

  dimension: global_payroll_entity_id {
    type: number
    sql: ${TABLE}."GLOBAL_PAYROLL_ENTITY_ID" ;;
  }

  dimension: is_month_last_day_or_now {
    type: yesno
    sql: ${TABLE}."IS_MONTH_LAST_DAY_OR_NOW" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: contractor_profile_id {
    type: number
    description: "Employee`s profile ID"
    sql: ${TABLE}."CONTRACTOR_PROFILE_ID" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }

  set: employee_drill_set {
    fields: [entities.legal_entity_name, entities.country_code, organizations.company_name, contract_id, contract_type]
  }

}
