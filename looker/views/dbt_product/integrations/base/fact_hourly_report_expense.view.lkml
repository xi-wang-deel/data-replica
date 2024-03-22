view: fact_hourly_report_expense {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.fact_hourly_report_expense
    -- if prod -- analytics.dbt_product.fact_hourly_report_expense
    ;;

  dimension: contract_id {
    type: string
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension_group: deleted {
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
    sql: ${TABLE}."DELETED_AT" ;;
  }

  dimension: has_active_expense_integration {
    type: yesno
    sql: ${TABLE}."HAS_ACTIVE_EXPENSE_INTEGRATION" ;;
  }

  dimension: hourly_report_id {
    type: string
    sql: ${TABLE}."HOURLY_REPORT_ID" ;;
  }

  dimension: invoice_id {
    type: number
    sql: ${TABLE}."INVOICE_ID" ;;
  }

  dimension: is_via_integration {
    type: yesno
    sql: ${TABLE}."IS_VIA_INTEGRATION" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: organization_name {
    type: string
    sql: ${TABLE}."ORGANIZATION_NAME" ;;
  }

  dimension_group: reported {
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
    sql: ${TABLE}."REPORTED_AT" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  measure: count {
    type: count
    drill_fields: [organization_name]
  }
}
