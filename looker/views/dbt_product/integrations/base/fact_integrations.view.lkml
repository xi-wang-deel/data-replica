view: fact_integrations {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.fact_integrations
    -- if prod -- analytics.dbt_product.fact_integrations
    ;;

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
  }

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
    type: string
    sql: ${TABLE}."INTEGRATION_ID" ;;
  }

  dimension: integration_surrogate_key {
    type: string
    sql: ${TABLE}."INTEGRATION_SURROGATE_KEY" ;;
  }

  dimension: is_activated_same_month {
    type: yesno
    sql: ${TABLE}."IS_ACTIVATED_SAME_MONTH" ;;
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

  dimension: is_integration_installed_and_not_deleted_and_not_activated_same_day {
    type: yesno
    sql: ${TABLE}."IS_INTEGRATION_INSTALLED_AND_NOT_DELETED_AND_NOT_ACTIVATED_SAME_DAY" ;;
    description: "Whether or not the integration was installed and not deleted and not activated during the same day"
  }

  dimension: is_integration_activated_and_not_deleted_same_day {
    type: yesno
    sql: ${TABLE}."IS_INTEGRATION_ACTIVATED_AND_NOT_DELETED_SAME_DAY" ;;
    description: "Whether or not the integration was activated and not deleted during the same day"
  }

  dimension: is_integration_installed_and_activated_and_not_deleted_same_day {
    type: yesno
    sql: ${TABLE}."IS_INTEGRATION_INSTALLED_AND_ACTIVATED_AND_NOT_DELETED_SAME_DAY" ;;
    description: "Whether or not the integration was activated and installed and not deleted during the same day"
  }

  dimension: is_integration_installed_and_not_deleted_and_not_activated_same_week {
    type: yesno
    sql: ${TABLE}."IS_INTEGRATION_INSTALLED_AND_NOT_DELETED_AND_NOT_ACTIVATED_SAME_WEEK" ;;
    description: "Whether or not the integration was installed and not deleted and not activated during the same week"
  }

  dimension: is_integration_activated_and_not_deleted_same_week {
    type: yesno
    sql: ${TABLE}."IS_INTEGRATION_ACTIVATED_AND_NOT_DELETED_SAME_WEEK" ;;
    description: "Whether or not the integration was activated and not deleted during the same week"
  }

  dimension: is_integration_installed_and_activated_and_not_deleted_same_week {
    type: yesno
    sql: ${TABLE}."IS_INTEGRATION_INSTALLED_AND_ACTIVATED_AND_NOT_DELETED_SAME_WEEK" ;;
    description: "Whether or not the integration was activated and installed and not deleted during the same week"
  }

  dimension: is_orgs_most_recent_first_integration {
    type: yesno
    sql: ${TABLE}."IS_ORGS_MOST_RECENT_FIRST_INTEGRATION" ;;
    description: "Whether or not the integration is the organization's most recent first integration (installed and not deleted ever)"
  }

  dimension: time_to_activation_minute {
    type: number
    sql: ${TABLE}."TIME_TO_ACTIVATION_MINUTE" ;;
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
