view: fact_external_api_logs {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.fact_external_api_logs
    -- if prod -- analytics.dbt_product.fact_external_api_logs
    ;;

  dimension: base_url {
    type: string
    sql: ${TABLE}."BASE_URL" ;;
  }

  dimension: is_success {
    type: yesno
    sql: ${TABLE}."IS_SUCCESS" ;;
  }

  dimension: method {
    type: string
    sql: ${TABLE}."METHOD" ;;
  }

  dimension: oauth_client_id {
    type: string
    sql: ${TABLE}."OAUTH_CLIENT_ID" ;;
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: organization_name {
    type: string
    sql: ${TABLE}."ORGANIZATION_NAME" ;;
  }

  dimension: profile_id {
    type: string
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: raw_endpoint {
    type: string
    sql: ${TABLE}."RAW_ENDPOINT" ;;
  }

  dimension: request_id {
    type: string
    sql: ${TABLE}."REQUEST_ID" ;;
  }

  dimension_group: requested {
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
    sql: ${TABLE}."REQUESTED_AT" ;;
  }

  dimension: resource {
    type: string
    sql: ${TABLE}."RESOURCE" ;;
  }

  dimension: resource_amount {
    type: number
    sql: ${TABLE}."RESOURCE_AMOUNT" ;;
  }

  dimension: resource_id {
    type: string
    sql: ${TABLE}."RESOURCE_ID" ;;
  }

  dimension_group: response {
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
    sql: ${TABLE}."RESPONSE_AT" ;;
  }

  dimension: status_code {
    type: number
    sql: ${TABLE}."STATUS_CODE" ;;
  }

  dimension: user_id {
    type: string
    sql: ${TABLE}."USER_ID" ;;
  }

  measure: count {
    type: count
    drill_fields: [organization_name]
  }
}
