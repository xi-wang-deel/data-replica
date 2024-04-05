view: rpt_large_adhoc_payments {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_payments.rpt_large_adhoc_payments
    -- if prod -- analytics.dbt_payments.rpt_large_adhoc_payments
    ;;

  dimension: admin_dash_link {
    type: string
    sql: ${TABLE}."ADMIN_DASH_LINK" ;;
  }
  dimension: amount_usd {
    type: number
    sql: ${TABLE}."AMOUNT_USD" ;;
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
  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."CREATED_AT" ;;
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
  dimension: one_off_payment_id {
    type: number
    sql: ${TABLE}."ONE_OFF_PAYMENT_ID" ;;
  }
  dimension: organization_name {
    type: string
    sql: ${TABLE}."ORGANIZATION_NAME" ;;
  }
  dimension: payment_status {
    type: string
    sql: ${TABLE}."PAYMENT_STATUS" ;;
  }
  dimension: payment_type {
    type: string
    sql: ${TABLE}."PAYMENT_TYPE" ;;
  }
  measure: count {
    type: count
    drill_fields: [organization_name, employee_or_contractor_name]
  }
}
