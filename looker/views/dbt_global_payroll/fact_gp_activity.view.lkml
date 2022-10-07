view: fact_gp_activity {
  sql_table_name: "DBT_GLOBAL_PAYROLL"."FACT_GP_ACTIVITY"
    ;;

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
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

  measure: count {
    type: count
    drill_fields: []
  }
}
