view: dim_organization_settings {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_postgres_rds.dim_organization_settings
    -- if prod -- analytics.dbt_postgres_rds.dim_organization_settings
    ;;

  dimension_group: created_at {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."CREATED_AT" ;;
  }
  dimension: setting_name {
    type: string
    description: "Name of the setting"
    sql: ${TABLE}."KEY" ;;
  }
  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  dimension: organization_settings_id {
    type: number
    description: "ID of the organization setting"
    sql: ${TABLE}."ORGANIZATION_SETTINGS_ID" ;;
  }
  dimension_group: updated_at {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."UPDATED_AT" ;;
  }
  dimension: value {
    type: string
    description: "Value of the setting (true or false)"
    sql: ${TABLE}."VALUE" ;;
  }
  measure: count {
    type: count
  }
}
