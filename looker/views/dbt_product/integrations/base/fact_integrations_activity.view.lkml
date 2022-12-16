view: fact_integrations_activity {
  sql_table_name: "DBT_PRODUCT"."FACT_INTEGRATIONS_ACTIVITY"
    ;;

  dimension: category {
    type: string
    sql: ${TABLE}."CATEGORY" ;;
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

  dimension: creator_profile_id {
    type: string
    sql: ${TABLE}."CREATOR_PROFILE_ID" ;;
  }

  dimension_group: date {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."DATE" ;;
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
    sql: CAST(${TABLE}."DELETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: integration_id {
    type: number
    sql: ${TABLE}."INTEGRATION_ID" ;;
  }

  dimension: integration_surrogate_key {
    type: string
    sql: ${TABLE}."INTEGRATION_SURROGATE_KEY" ;;
  }

  dimension: is_time_off_plugin_enabled {
    type: yesno
    sql: ${TABLE}."IS_TIME_OFF_PLUGIN_ENABLED" ;;
  }

  dimension: is_month_last_day_or_now {
    type: yesno
    sql: ${TABLE}."IS_MONTH_LAST_DAY_OR_NOW" ;;
  }

  dimension: is_org_active_eom {
    type: yesno
    sql: ${TABLE}."IS_ORG_ACTIVE_EOM" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
