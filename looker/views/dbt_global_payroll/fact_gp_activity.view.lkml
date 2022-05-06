view: global_payroll_activity {
  sql_table_name: "DBT_GLOBAL_PAYROLL"."FACT_GP_ACTIVITY"
    ;;

  dimension_group: day {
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
    sql: ${TABLE}."DAY" ;;
  }

  dimension: country {
    type: string
    sql: ${TABLE}."COUNTRY" ;;
  }

  dimension: is_month_last_day_or_now {
    type: number
    sql: ${TABLE}."IS_MONTH_LAST_DAY_OR_NOW" ;;
    description: "Use this flag if using '_active' fields to prevent duplication over periods greater than a day."
  }

  dimension: count_gp_contracts {
    type: number
    sql: ${TABLE}."COUNT_GP_CONTRACTS" ;;
    description: "Active GP contracts on a given day"
  }

  dimension: count_gp_legal_entities {
    type: number
    sql: ${TABLE}."COUNT_GP_LE" ;;
    description: "Active GP Legal entities on a given day"
  }

  dimension: count_gp_orgs {
    type: number
    sql: ${TABLE}."COUNT_GP_ORGS" ;;
    description: "Active GP organisations on a given day"
  }

  measure: active_gp_contracts {
    type: sum
    precision: 2
    sql: ${count_gp_contracts} ;;
    description: "Active GP contracts on a given day."
  }

  measure: active_gp_legal_entities {
    type: sum
    precision: 2
    sql: ${count_gp_legal_entities} ;;
    description: "Active GP Legal entities on a given day"
  }

  measure: active_gp_organisations {
    type: sum
    precision: 2
    sql: ${count_gp_orgs} ;;
    description: "Active GP organisations on a given day."
  }

}
