view: dim_health_provider {
  sql_table_name: "DBT_POSTGRES_RDS"."DIM_HEALTH_PROVIDER"
    ;;

  dimension: client_info_banner {
    type: string
    sql: ${TABLE}."CLIENT_INFO_BANNER" ;;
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

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: days_to_cancel {
    type: number
    sql: ${TABLE}."DAYS_TO_CANCEL" ;;
  }

  dimension: employee_editing_message {
    type: string
    sql: ${TABLE}."EMPLOYEE_EDITING_MESSAGE" ;;
  }

  dimension: ending_rule {
    type: string
    sql: ${TABLE}."ENDING_RULE" ;;
  }

  dimension: health_provider_id {
    type: number
    sql: ${TABLE}."HEALTH_PROVIDER_ID" ;;
    primary_key: yes
  }

  dimension: home_page_url {
    type: string
    sql: ${TABLE}."HOME_PAGE_URL" ;;
  }

  dimension: is_fixed_price {
    type: yesno
    sql: ${TABLE}."IS_FIXED_PRICE" ;;
  }

  dimension: is_unisure {
    type: yesno
    sql: ${TABLE}."IS_UNISURE" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: pricing_info_link {
    type: string
    sql: ${TABLE}."PRICING_INFO_LINK" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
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

  ############
  #---SETS---#
  ############

  set: detail {
    fields: [
      name,
      type,
      currency,
      days_to_cancel,
      is_fixed_price,
      is_unisure
    ]
  }

  ################
  #---MEASURES---#
  ################

  measure: count {
    type: count
    drill_fields: [detail*]
  }
}
