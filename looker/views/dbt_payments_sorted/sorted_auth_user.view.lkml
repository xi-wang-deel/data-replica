view: sorted_auth_user {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_sorted_public.sorted_auth_user
    -- if prod -- analytics.dbt_sorted_public.sorted_auth_user
    ;;

  dimension: auth_user_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."AUTH_USER_ID" ;;
  }

  dimension_group: date_joined {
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
    sql: CAST(${TABLE}."DATE_JOINED" AS TIMESTAMP_NTZ) ;;
  }

  dimension: deel_profile_id {
    type: number
    sql: ${TABLE}."DEEL_PROFILE_ID" ;;
  }

  dimension: deel_profile_type {
    type: string
    sql: ${TABLE}."DEEL_PROFILE_TYPE" ;;
  }

  dimension: email {
    type: string
    sql: ${TABLE}."EMAIL" ;;
  }

  dimension: first_name {
    type: string
    sql: ${TABLE}."FIRST_NAME" ;;
  }

  dimension: is_active {
    type: yesno
    sql: ${TABLE}."IS_ACTIVE" ;;
  }

  dimension: is_staff {
    type: yesno
    sql: ${TABLE}."IS_STAFF" ;;
  }

  dimension: is_superuser {
    type: yesno
    sql: ${TABLE}."IS_SUPERUSER" ;;
  }

  dimension_group: last_login {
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
    sql: CAST(${TABLE}."LAST_LOGIN" AS TIMESTAMP_NTZ) ;;
  }

  dimension: last_name {
    type: string
    sql: ${TABLE}."LAST_NAME" ;;
  }

  dimension: username {
    type: string
    sql: ${TABLE}."USERNAME" ;;
  }

  measure: count {
    label: "Count Distinct Auth Users"
    type: count
    drill_fields: [auth_user_id, first_name, username, last_name]
  }
}
