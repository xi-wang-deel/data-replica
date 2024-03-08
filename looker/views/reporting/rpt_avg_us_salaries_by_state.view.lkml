view: rpt_avg_us_salaries_by_state {
  sql_table_name: "DBT_POLICY"."RPT_AVG_US_SALARIES_BY_STATE" ;;

  dimension: avg_annualized_salary_usd {
    type: number
    sql: ${TABLE}."AVG_ANNUALIZED_SALARY_USD" ;;
  }
  dimension: avg_employees_per_org {
    type: number
    sql: ${TABLE}."AVG_EMPLOYEES_PER_ORG" ;;
  }
  dimension: count_employees {
    type: number
    sql: ${TABLE}."COUNT_EMPLOYEES" ;;
  }
  dimension: count_organizations {
    type: number
    sql: ${TABLE}."COUNT_ORGANIZATIONS" ;;
  }
  dimension: median_annualized_salary_usd {
    type: number
    sql: ${TABLE}."MEDIAN_ANNUALIZED_SALARY_USD" ;;
  }
  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }
  dimension: unique_key {
    type: string
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }
  dimension: worker_state {
    type: string
    sql: ${TABLE}."WORKER_STATE" ;;
  }
  dimension_group: inserted_at {
    type: time
    timeframes: [date, week]
    sql: ${TABLE}."INSERTED_AT" ;;
  }
  measure: count {
    type: count
  }
  measure: active_employees {
    type: max
    sql: ${count_employees}  ;;
  }
  measure: employees_per_org {
    type: max
    sql: ${avg_employees_per_org}  ;;
  }
}
