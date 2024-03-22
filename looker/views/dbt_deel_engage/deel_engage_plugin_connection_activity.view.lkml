view: deel_engage_plugin_connection_activity {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_engage.deel_engage_plugin_connection_activity
    -- if prod -- analytics.dbt_deel_engage.deel_engage_plugin_connection_activity
    ;;

  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }

  dimension_group: date {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."DATE" ;;
  }
  dimension: is_month_last_day_or_now {
    type: number
    sql: ${TABLE}."IS_MONTH_LAST_DAY_OR_NOW" ;;
  }
  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  dimension: plugin_installation_id {
    type: number
    sql: ${TABLE}."PLUGIN_INSTALLATION_ID" ;;
  }

  dimension: status {
    type: string
    description: "Status of the plugin (active, trial, expired, uninstalled)"
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: app_name {
    type: string
    description: "Plugin name (time off, kudos, etc.)"
    sql: ${TABLE}."APP_NAME" ;;
  }

  measure: count {
    type: count
  }

  measure: count_plugins {
    type: count_distinct
    sql: ${plugin_installation_id} ;;
  }

  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
  }
}
