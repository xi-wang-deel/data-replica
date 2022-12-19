view: fact_external_api_logs {
  sql_table_name: "DBT_PRODUCT"."FACT_EXTERNAL_API_LOGS"
    ;;

  dimension: base_url {
    type: string
    sql: ${TABLE}."BASE_URL" ;;
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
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

  dimension: resource {
    type: string
    sql: ${TABLE}."RESOURCE" ;;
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
    type: string
    sql: ${TABLE}."STATUS_CODE" ;;
  }

  dimension: surrogate_key {
    type: string
    sql: ${TABLE}."SURROGATE_KEY" ;;
  }

  dimension: user_id {
    type: string
    sql: ${TABLE}."USER_ID" ;;
  }

  measure: count {
    type: count
    drill_fields: [organization_name, count]
  }
}
