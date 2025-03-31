view: fact_payroll_adjustments {
  sql_table_name:
  -- if dev -- dev_analytics.payroll.fact_payroll_adjustments
  -- if prod -- analytics.payroll.fact_payroll_adjustments
  ;;

  dimension: amount {
    type: number
    sql: ${TABLE}."AMOUNT" ;;
  }
  dimension: app_name {
    type: string
    sql: ${TABLE}."APP_NAME" ;;
  }
  dimension: category_id {
    type: string
    sql: ${TABLE}."CATEGORY_ID" ;;
  }
  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }
  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension_group: date_of_adjustment {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."DATE_OF_ADJUSTMENT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }
  dimension: logo_url {
    type: string
    sql: ${TABLE}."LOGO_URL" ;;
  }
  dimension: payroll_adjustments_id {
    type: number
    sql: ${TABLE}."PAYROLL_ADJUSTMENTS_ID" ;;
  }
  dimension: payroll_adjustments_public_id {
    type: string
    sql: ${TABLE}."PAYROLL_ADJUSTMENTS_PUBLIC_ID" ;;
  }
  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}."PAYROLL_EVENT_ID" ;;
  }
  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }
  dimension: title {
    type: string
    sql: ${TABLE}."TITLE" ;;
  }
  dimension_group: updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  measure: count_contracts {
    type: count_distinct
    sql: ${TABLE}."CONTRACT_ID" ;;
    drill_fields: [app_name]
  }
  measure: sum_amount {
    type: sum
    sql: ${TABLE}."AMOUNT" ;;
    drill_fields: [app_name]
  }
}
