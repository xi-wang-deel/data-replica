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
    type: number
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
