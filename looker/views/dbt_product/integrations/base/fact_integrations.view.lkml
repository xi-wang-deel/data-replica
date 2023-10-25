view: fact_integrations {
  sql_table_name: "DBT_PRODUCT"."FACT_INTEGRATIONS"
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
