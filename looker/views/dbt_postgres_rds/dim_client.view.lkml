view: dim_client {
  sql_table_name: "DBT_POSTGRES_RDS"."DIM_CLIENT"
    ;;
  drill_fields: [id]

  dimension: id {
    primary_key: yes
    type: number
    sql: ${TABLE}."CLIENT_ID" ;;
  }

  dimension: last_organization_id {
    type: number
    sql: ${TABLE}."LAST_ORGANIZATION_ID" ;;
  }

  dimension: email {
    type: string
    sql: ${TABLE}."EMAIL" ;;
  }

  dimension: domain {
    type: string
    sql: ${TABLE}."DOMAIN" ;;
  }

  dimension: is_self_signup {
    type:  yesno
    sql:${TABLE}."IS_SELF_SIGNUP" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: first_name {
    type: string
    sql: ${TABLE}."FIRST_NAME" ;;
  }

  dimension: last_name {
    type: string
    sql: ${TABLE}."LAST_NAME" ;;
  }

  dimension: country_code {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY_CODE" ;;
  }

  dimension: province_or_state {
    type: string
    map_layer_name: us_states
    sql: ${TABLE}."PROVINCE" ;;
  }

  dimension: city {
    type: string
    sql: ${TABLE}."CITY" ;;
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

  dimension: kyc {
    type: string
    sql: ${TABLE}."KYC" ;;
  }

  dimension_group: last_paid_invoice {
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
    sql: CAST(${TABLE}."LAST_PAID_INVOICE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}."JOB_TITLE" ;;
  }

  dimension: phone_number {
    type: string
    sql: ${TABLE}."PHONE_NUMBER" ;;
  }

  dimension: phone_number_int {
    type: number
    sql: ${TABLE}."PHONE_NUMBER_INT" ;;
  }

  measure: count {
    type: count
    drill_fields: [id, name,email]
  }
}
