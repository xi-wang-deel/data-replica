view: dim_deel_engage_plugin_connections {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_engage.dim_deel_engage_plugin_connections
    -- if prod -- analytics.dbt_deel_engage.dim_deel_engage_plugin_connections
    ;;

  dimension: app_name {
    type: string
    sql: ${TABLE}."APP_NAME" ;;
  }
  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."CREATED_AT";;
  }
  dimension: is_active {
    type: yesno
    sql: ${TABLE}."IS_ACTIVE" ;;
  }
  dimension_group: last_sync_finished {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."LAST_SYNC_FINISHED_AT";;
  }
  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  dimension_group: plugin_end {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."PLUGIN_END_DATE" ;;
  }
  dimension: plugin_id {
    type: number
    sql: ${TABLE}."PLUGIN_ID" ;;
  }
  dimension: plugin_installation_id {
    type: number
    sql: ${TABLE}."PLUGIN_INSTALLATION_ID" ;;
  }
  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }
  dimension_group: trial_ends {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."TRIAL_ENDS_AT";;
  }
  measure: count {
    type: count
    drill_fields: [app_name]
  }
}
