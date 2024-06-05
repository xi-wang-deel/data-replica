view: deel_pto_logs {
  sql_table_name: "DBT_DEEL_PTO"."DEEL_PTO_LOGS" ;;

  dimension: employee_deel_email {
    type: string
    sql: ${TABLE}."EMPLOYEE_DEEL_EMAIL" ;;
  }
  dimension: engage_ninja_profile_id {
    type: string
    sql: ${TABLE}."ENGAGE_NINJA_PROFILE_ID" ;;
  }
  dimension: engage_ninja_pto_day_id {
    type: string
    primary_key: yes
    sql: ${TABLE}."ENGAGE_NINJA_PTO_DAY_ID" ;;
  }
  dimension: engage_ninja_pto_request_id {
    type: string
    sql: ${TABLE}."ENGAGE_NINJA_PTO_REQUEST_ID" ;;
  }
  dimension: hours {
    type: number
    sql: ${TABLE}."HOURS" ;;
    description: "Number of hours assigned to that PTO day"
  }
  dimension: is_pto {
    type: yesno
    sql: ${TABLE}."IS_PTO" ;;
  }
  dimension: is_public_holiday {
    type: yesno
    sql: ${TABLE}."IS_PUBLIC_HOLIDAY" ;;
  }
  dimension: local_timezone {
    type: string
    sql: ${TABLE}."LOCAL_TIMEZONE" ;;
  }
  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }
  dimension: profile_id {
    type: string
    sql: ${TABLE}."PROFILE_ID" ;;
  }
  dimension_group: pto {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."PTO_DATE" ;;
  }
  measure: count {
    type: count
    drill_fields: [name]
  }
}
