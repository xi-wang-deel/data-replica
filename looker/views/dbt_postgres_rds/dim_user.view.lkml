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

  dimension: user_has_employee_and_contractor_profile {
    type: yesno
    sql: ${TABLE}."USER_HAS_EMPLOYEE_AND_CONTRACTOR_PROFILE" ;;
  }

  ##### MEASURES #####

  measure: count {
    type: count
    drill_fields: []
  }

}
