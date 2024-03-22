view: fact_integrations_activity {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.fact_integrations_activity
    -- if prod -- analytics.dbt_product.fact_integrations_activity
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
    description: "When the integration was created"
  }

  dimension_group: activated {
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
    sql: CAST(${TABLE}."ACTIVATED_AT" AS TIMESTAMP_NTZ) ;;
    description: "When the integration was activated"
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
    description: "When the integration was deleted"
  }

  dimension: integration_id {
    type: string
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

  dimension: is_enabled_notification_plugin {
    type: yesno
    sql: ${TABLE}."IS_ENABLED_NOTIFICATION_PLUGIN" ;;
  }

  dimension: is_adjustment_pending_for_approval_enabled {
    type: yesno
    sql: ${TABLE}."IS_ADJUSTMENT_PENDING_FOR_APPROVAL_ENABLED" ;;
  }

  dimension: is_contract_amendment_ready_to_sign_enabled {
    type: yesno
    sql: ${TABLE}."IS_CONTRACT_AMENDMENT_READY_TO_SIGN_ENABLED" ;;
  }

  dimension: is_adjustment_contract_ready_to_sign_enabled {
    type: yesno
    sql: ${TABLE}."IS_ADJUSTMENT_CONTRACT_READY_TO_SIGN_ENABLED" ;;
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

  dimension: sync_status {
    type: string
    sql: ${TABLE}."SYNC_STATUS" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }

  measure: count_notification_plugins_enabled {
    type: count
    filters: [is_enabled_notification_plugin: "true"]
  }

  measure: count_adjustment_pending_approval_enabled {
    type: count
    filters: [is_adjustment_pending_for_approval_enabled: "true"]
  }

  measure: count_contract_amendment_ready_to_sign_enabled {
    type: count
    filters: [is_contract_amendment_ready_to_sign_enabled: "true"]
  }

  measure: count_adjustment_contract_ready_to_sign_enabled {
    type: count
    filters: [is_adjustment_contract_ready_to_sign_enabled: "true"]
  }


}
