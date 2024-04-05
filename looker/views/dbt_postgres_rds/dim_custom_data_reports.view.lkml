view: dim_custom_data_reports {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_postgres_rds.dim_custom_data_reports
    -- if prod -- analytics.dbt_postgres_rds.dim_custom_data_reports
    ;;

  dimension: custom_data_reports_id {
    type: number
    sql: ${TABLE}."CUSTOM_DATA_REPORTS_ID" ;;
  }

  dimension: source_report {
    type: string
    sql: ${TABLE}."SOURCE_REPORT_ID" ;;
  }

  dimension: client_profile_id {
    type: string
    sql: ${TABLE}."CLIENT_PROFILE_ID" ;;
  }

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

  dimension: report_name {
    type: string
    sql: ${TABLE}."REPORT_NAME" ;;
  }

  dimension: column_type {
    type: string
    sql: ${TABLE}."COLUMN_TYPE" ;;
  }

  dimension: is_favorite {
    type: yesno
    description: "Boolean to identify reports marked as favorite"
    sql: ${TABLE}."IS_FAVORITE" ;;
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
    drill_fields: [source_report]
  }

  measure: count_distinct_report {
    type: count_distinct
    sql: ${custom_data_reports_id} ;;
    drill_fields: [custom_data_reports_id,source_report,report_name]
  }

  measure: count_distinct_users {
    type: count_distinct
    sql: ${client_profile_id} ;;
    drill_fields: [client_profile_id]
  }
}
