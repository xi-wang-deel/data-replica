view: dim_user {
  sql_table_name: "DBT_POSTGRES_RDS"."DIM_USER"
    ;;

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

  dimension: email {
    type: string
    sql: ${TABLE}."EMAIL" ;;
  }

  dimension_group: logged_out {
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
    sql: CAST(${TABLE}."LOGGED_OUT_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: resetted {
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
    sql: CAST(${TABLE}."RESETTED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: signup_route {
    type: string
    sql: ${TABLE}."SIGNUP_ROUTE" ;;
  }

  dimension: source {
    type: string
    sql: ${TABLE}."SOURCE" ;;
  }

  dimension: other_source_input {
    type: string
    sql: ${TABLE}."OTHER_SOURCE_INPUT" ;;
  }

  dimension: totp_secret {
    description: "This field is populated when the user has set up a 2MFA password."
    type: string
    sql: ${TABLE}."TOTP_SECRET" ;;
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

  dimension: user_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."USER_ID" ;;
  }

  dimension_group: verified {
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
    sql: CAST(${TABLE}."VERIFIED_AT" AS TIMESTAMP_NTZ) ;;
  }


  ##### MEASURES #####

  measure: count {
    type: count
    drill_fields: []
  }

  measure: users_with_2mfa_enabled {
    type: count_distinct
    sql: case when ${totp_secret} is not null then ${user_id} end ;;
    drill_fields: []
  }

  measure: users_with_2mfa_enabled_ratio {
    type: number
    label: "2MFA enabled users over Total users"
    value_format: "0.0%"
    sql: ${users_with_2mfa_enabled} / ${count} ;;
    drill_fields: []
  }

}
