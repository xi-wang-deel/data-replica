view: mailing_list {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_marketing.mailing_list
    -- if prod -- analytics.dbt_marketing.mailing_list
    ;;

  dimension: all_roles {
    type: string
    sql: ${TABLE}."ALL_ROLES" ;;
  }


  dimension: user_id {
    type: number
    sql: ${TABLE}."USER_ID" ;;
  }


  dimension: country_code_iso2 {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY_CODE_ISO2" ;;
  }

  dimension: city {
    type: string
    sql: ${TABLE}."CITY" ;;
  }

  dimension: current_kyc {
    type: string
    sql: ${TABLE}."CURRENT_KYC" ;;
  }

  dimension: email {
    type: string
    sql: ${TABLE}."EMAIL" ;;
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}."JOB_TITLE" ;;
  }

  dimension: ever_had_active_contract {
    type: yesno
    sql: ${TABLE}."EVER_HAD_ACTIVE_CONTRACT" ;;
  }

  dimension: ever_had_active_eor {
    type: yesno
    sql: ${TABLE}."EVER_HAD_ACTIVE_EOR" ;;
  }

  dimension: ever_paid_invoice {
    type: yesno
    sql: ${TABLE}."EVER_PAID_INVOICE" ;;
  }

  dimension: first_name {
    type: string
    sql: ${TABLE}."FIRST_NAME" ;;
  }

  dimension: has_active_contract {
    type: yesno
    sql: ${TABLE}."HAS_ACTIVE_CONTRACT" ;;
  }

  dimension: has_active_eor {
    type: yesno
    sql: ${TABLE}."HAS_ACTIVE_EOR" ;;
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
    sql: CAST(${TABLE}."LAST_LOGIN_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: logged_in_last_month {
    type: yesno
    sql: ${TABLE}."LOGGED_IN_LAST_MONTH" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: profile_type {
    type: string
    sql: ${TABLE}."PROFILE_TYPE" ;;
  }

  dimension: timezone {
    type: string
    sql: ${TABLE}."TIMEZONE" ;;
  }

  dimension: unsubscribed {
    type: yesno
    sql: ${TABLE}."IS_UNSUBSCRIBED" ;;
  }

  measure: count {
    type: count
    drill_fields: [name, first_name]
  }
}
