view: dim_client_method {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_postgres_rds.dim_client_method
    -- if prod -- analytics.dbt_postgres_rds.dim_client_method
    ;;

  dimension: bank_details_account_number {
    type: string
    sql: ${TABLE}."BANK_DETAILS_ACCOUNT_NUMBER" ;;
  }

  dimension: bank_details_currency {
    type: string
    sql: ${TABLE}."BANK_DETAILS_CURRENCY" ;;
  }

  dimension: bank_details_email {
    type: string
    sql: ${TABLE}."BANK_DETAILS_EMAIL" ;;
  }

  dimension: bank_details_legal_type {
    type: string
    sql: ${TABLE}."BANK_DETAILS_LEGAL_TYPE" ;;
  }

  dimension: bank_details_name {
    type: string
    sql: ${TABLE}."BANK_DETAILS_NAME" ;;
  }

  dimension: client_method_id {
    type: number
    sql: ${TABLE}."CLIENT_METHOD_ID" ;;
    primary_key: yes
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

  dimension: is_default {
    type: yesno
    sql: ${TABLE}."IS_DEFAULT" ;;
  }

  dimension: payment_method {
    type: string
    sql: ${TABLE}."PAYMENT_METHOD" ;;
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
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

  measure: count {
    type: count
    drill_fields: [bank_details_name]
  }
}
