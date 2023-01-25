view: dim_benefit_providers {
  sql_table_name: "DBT_EOR"."DIM_BENEFIT_PROVIDERS"
    ;;

  dimension: after_onboarding_banner_for_client {
    type: string
    sql: ${TABLE}."AFTER_ONBOARDING_BANNER_FOR_CLIENT" ;;
  }

  dimension: after_onboarding_banner_for_employee {
    type: string
    sql: ${TABLE}."AFTER_ONBOARDING_BANNER_FOR_EMPLOYEE" ;;
  }

  dimension: benefit_id {
    type: number
    sql: ${TABLE}."BENEFIT_ID" ;;
  }

  dimension: benefit_provider_id {
    type: number
    sql: ${TABLE}."BENEFIT_PROVIDER_ID" ;;
  }

  dimension: contribution_settings {
    type: string
    sql: ${TABLE}."CONTRIBUTION_SETTINGS" ;;
  }

  dimension: contribution_type {
    type: string
    sql: ${TABLE}."CONTRIBUTION_TYPE" ;;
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
    sql: ${TABLE}.CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: eor_id {
    type: number
    sql: ${TABLE}."EOR_ID" ;;
  }

  dimension: home_page_url {
    type: string
    sql: ${TABLE}."HOME_PAGE_URL" ;;
  }

  dimension: is_plan_based {
    type: yesno
    sql: ${TABLE}."IS_PLAN_BASED" ;;
  }

  dimension: is_unisure {
    type: yesno
    sql: ${TABLE}."IS_UNISURE" ;;
  }

  dimension: max_contribution {
    type: number
    sql: ${TABLE}."MAX_CONTRIBUTION" ;;
  }

  dimension: min_contribution {
    type: number
    sql: ${TABLE}."MIN_CONTRIBUTION" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: onboarding_banner_for_client {
    type: string
    sql: ${TABLE}."ONBOARDING_BANNER_FOR_CLIENT" ;;
  }

  dimension: onboarding_banner_for_employee {
    type: string
    sql: ${TABLE}."ONBOARDING_BANNER_FOR_EMPLOYEE" ;;
  }

  dimension: quote_banner {
    type: string
    sql: ${TABLE}."QUOTE_BANNER" ;;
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
    sql: ${TABLE}.CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: visibility {
    type: string
    sql: ${TABLE}."VISIBILITY" ;;
  }

  measure: count {
    type: count
    drill_fields: [name]
  }
}
