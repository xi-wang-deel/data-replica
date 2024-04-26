view: data_access_tokens_compliance {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.data_access_tokens_compliance
    -- if prod -- analytics.dbt_product.data_access_tokens_compliance
    ;;

  dimension: access_token_id {
    type: string
    primary_key: yes
    sql: ${TABLE}."ACCESS_TOKEN_ID" ;;
    description: "Primary key"
  }
  dimension: client_id {
    type: string
    sql: ${TABLE}."CLIENT_ID" ;;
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
    sql: ${TABLE}."CREATED_AT" ;;
  }
  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }
  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
    description: "Status of a token."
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
    sql: ${TABLE}."UPDATED_AT" ;;
  }
  dimension: user_id {
    type: number
    sql: ${TABLE}."USER_ID" ;;
  }
  measure: count {
    type: count
    description: "The number of data access tokens"
  }
}
