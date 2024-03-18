view: dim_deel_employees {
  sql_table_name: "DBT_EMPLOYEES"."DIM_DEEL_EMPLOYEES" ;;

  dimension: amended_items {
    type: string
    sql: ${TABLE}."AMENDED_ITEMS" ;;
  }
  dimension_group: birth {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."BIRTH_DATE" ;;
  }
  dimension: city {
    type: string
    sql: ${TABLE}."CITY" ;;
  }
  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }
  dimension: contract_oid {
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
  }
  dimension: contract_type_main {
    type: string
    sql: ${TABLE}."CONTRACT_TYPE_MAIN" ;;
  }
  dimension: country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY" ;;
  }
  dimension_group: deel_payroll_start {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."DEEL_PAYROLL_START_DATE" ;;
  }
  dimension: deel_profile_id {
    type: number
    sql: ${TABLE}."DEEL_PROFILE_ID" ;;
  }
  dimension: deel_work_email {
    type: string
    sql: ${TABLE}."DEEL_WORK_EMAIL" ;;
  }
  dimension: department {
    type: string
    sql: ${TABLE}."DEPARTMENT" ;;
  }
  dimension_group: effective {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."EFFECTIVE_DATE" AS TIMESTAMP_NTZ) ;;
  }
  dimension: email {
    type: string
    sql: ${TABLE}."EMAIL" ;;
  }
  dimension: employee_number {
    type: string
    sql: ${TABLE}."EMPLOYEE_NUMBER" ;;
  }
  dimension_group: end {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."END_DATE" ;;
  }
  dimension: engage_org_profile_id {
    type: string
    sql: ${TABLE}."ENGAGE_ORG_PROFILE_ID" ;;
  }
  dimension: first_name {
    type: string
    sql: ${TABLE}."FIRST_NAME" ;;
  }
  dimension: hris_profile_id {
    type: number
    sql: ${TABLE}."HRIS_PROFILE_ID" ;;
  }
  dimension: jira_user_id {
    type: string
    sql: ${TABLE}."JIRA_USER_ID" ;;
  }
  dimension: job_title {
    type: string
    sql: ${TABLE}."JOB_TITLE" ;;
  }
  dimension: last_name {
    type: string
    sql: ${TABLE}."LAST_NAME" ;;
  }
  dimension: manager_deel_work_email {
    type: string
    sql: ${TABLE}."MANAGER_DEEL_WORK_EMAIL" ;;
  }
  dimension: manager_department {
    type: string
    sql: ${TABLE}."MANAGER_DEPARTMENT" ;;
  }
  dimension: manager_engage_org_profile_id {
    type: string
    sql: ${TABLE}."MANAGER_ENGAGE_ORG_PROFILE_ID" ;;
  }
  dimension: manager_job_title {
    type: string
    sql: ${TABLE}."MANAGER_JOB_TITLE" ;;
  }
  dimension: manager_name {
    type: string
    sql: ${TABLE}."MANAGER_NAME" ;;
  }
  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }
  dimension: pay_currency {
    type: string
    sql: ${TABLE}."PAY_CURRENCY" ;;
  }
  dimension: pay_type {
    type: string
    sql: ${TABLE}."PAY_TYPE" ;;
  }
  dimension: preferred_name {
    type: string
    sql: ${TABLE}."PREFERRED_NAME" ;;
  }
  dimension: rate {
    type: number
    sql: ${TABLE}."RATE" ;;
  }
  dimension: salesforce_user_id {
    type: string
    sql: ${TABLE}."SALESFORCE_USER_ID" ;;
  }
  dimension: scale {
    type: string
    sql: ${TABLE}."SCALE" ;;
  }
  dimension_group: start_date {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."START_DATE" ;;
  }
  dimension: state {
    type: string
    sql: ${TABLE}."STATE" ;;
  }
  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }
  dimension: street {
    type: string
    sql: ${TABLE}."STREET" ;;
  }
  dimension_group: terms_start {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."TERMS_START_DATE" ;;
  }
  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }
  dimension: work_relationship {
    type: string
    sql: ${TABLE}."WORK_RELATIONSHIP" ;;
  }
  dimension: zendesk_user_id {
    type: number
    sql: ${TABLE}."ZENDESK_USER_ID" ;;
  }
  dimension: zip {
    type: zipcode
    sql: ${TABLE}."ZIP" ;;
  }
  measure: count {
    type: count
    drill_fields: [manager_name, name, preferred_name, first_name, last_name]
  }
}
