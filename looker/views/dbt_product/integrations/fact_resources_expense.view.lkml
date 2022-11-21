view: fact_resources_expense {
  sql_table_name: "DBT_PRODUCT"."FACT_RESOURCES_EXPENSE"
    ;;

  dimension_group: created {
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: employee_resource_id {
    type: string
    sql: ${TABLE}."EMPLOYEE_RESOURCE_ID" ;;
  }

  dimension: error_message {
    type: string
    sql: ${TABLE}."ERROR_MESSAGE" ;;
  }

  dimension: expensify_expense_id {
    type: string
    sql: ${TABLE}."EXPENSIFY_EXPENSE_ID" ;;
  }

  dimension: hourly_report_id {
    type: string
    sql: ${TABLE}."HOURLY_REPORT_ID" ;;
  }

  dimension: is_deleted {
    type: yesno
    sql: ${TABLE}."IS_DELETED" ;;
  }

  dimension: is_synced_first {
    type: yesno
    sql: ${TABLE}."IS_SYNCED_FIRST" ;;
  }

  dimension: is_synced_now {
    type: yesno
    sql: ${TABLE}."IS_SYNCED_NOW" ;;
  }

  dimension: resource_id {
    type: number
    sql: ${TABLE}."RESOURCE_ID" ;;
  }

  dimension_group: synced {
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
    sql: CAST(${TABLE}."SYNCED_AT" AS TIMESTAMP_NTZ) ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }

  ### custom measures ###
  measure: count_sync_error {
    type: count_distinct
    sql: ${resource_id} ;;
    filters: [is_synced_first: "no"]
  }

  measure: error_rate {
    type: number
    value_format: "0.00\%"
    sql: ${count_sync_error}/${count} ;;
  }
}
