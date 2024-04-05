view: rpt_high_salary_contracts {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_payments.rpt_high_salary_contracts
    -- if prod -- analytics.dbt_payments.rpt_high_salary_contracts
    ;;
  dimension: admin_dash_link {
    type: string
    sql: ${TABLE}."ADMIN_DASH_LINK" ;;
  }
  dimension: annual_rate_usd {
    type: number
    sql: ${TABLE}."ANNUAL_RATE_USD" ;;
  }
  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }
  dimension: contract_oid {
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
  }
  dimension: contract_status {
    type: string
    sql: ${TABLE}."CONTRACT_STATUS" ;;
  }
  dimension: contract_type {
    type: string
    sql: ${TABLE}."CONTRACT_TYPE" ;;
  }
  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension_group: effective {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."EFFECTIVE_DATE" AS TIMESTAMP_NTZ) ;;
  }
  dimension: employee_or_contractor_name {
    type: string
    sql: ${TABLE}."EMPLOYEE_OR_CONTRACTOR_NAME" ;;
  }
  dimension: employment_country {
    type: string
    sql: ${TABLE}."EMPLOYMENT_COUNTRY" ;;
  }
  dimension_group: inserted {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."INSERTED_AT" ;;
  }
  dimension: job_title {
    type: string
    sql: ${TABLE}."JOB_TITLE" ;;
  }
  dimension: organization_name {
    type: string
    sql: ${TABLE}."ORGANIZATION_NAME" ;;
  }
  measure: count {
    type: count
    drill_fields: [organization_name, employee_or_contractor_name]
  }
}
