view: deel_quota_comp_multipliers {
  sql_table_name: "DBT_SALES_COMMISSIONS"."DEEL_QUOTA_COMP_MULTIPLIERS" ;;

  dimension: captivateiq_employee_id {
    type: string
    sql: ${TABLE}."CAPTIVATEIQ_EMPLOYEE_ID" ;;
  }
  dimension: email {
    type: string
    sql: ${TABLE}."EMAIL" ;;
  }
  dimension_group: employee_start {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."EMPLOYEE_START_DATE" ;;
  }
  dimension: half_year_attainment {
    type: number
    sql: ${TABLE}."HALF_YEAR_ATTAINMENT" ;;
  }
  dimension: half_year_quota {
    type: number
    sql: ${TABLE}."HALF_YEAR_QUOTA" ;;
  }
  dimension: half_year_quota_attainment {
    type: number
    sql: ${TABLE}."HALF_YEAR_QUOTA_ATTAINMENT" ;;
  }
  dimension: manager {
    type: string
    sql: ${TABLE}."MANAGER" ;;
  }
  dimension: manager_id {
    type: string
    sql: ${TABLE}."MANAGER_ID" ;;
  }
  dimension: month {
    type: string
    sql: ${TABLE}."MONTH" ;;
  }
  dimension: month_attainment {
    type: number
    sql: ${TABLE}."MONTH_ATTAINMENT" ;;
  }
  dimension: month_quota {
    type: number
    sql: ${TABLE}."MONTH_QUOTA" ;;
  }
  dimension: month_quota_attainment {
    type: number
    sql: ${TABLE}."MONTH_QUOTA_ATTAINMENT" ;;
  }
  dimension: monthly_quota_ramping {
    type: number
    sql: ${TABLE}."MONTHLY_QUOTA_RAMPING" ;;
  }
  dimension: monthly_quota_weighting {
    type: number
    sql: ${TABLE}."MONTHLY_QUOTA_WEIGHTING" ;;
  }
  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }
  dimension: quarter_attainment {
    type: number
    sql: ${TABLE}."QUARTER_ATTAINMENT" ;;
  }
  dimension: quarter_quota {
    type: number
    sql: ${TABLE}."QUARTER_QUOTA" ;;
  }
  dimension: quarter_quota_attainment {
    type: number
    sql: ${TABLE}."QUARTER_QUOTA_ATTAINMENT" ;;
  }
  dimension: quota_category {
    type: string
    sql: ${TABLE}."QUOTA_CATEGORY" ;;
  }
  dimension_group: quota_half_year_start {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."QUOTA_HALF_YEAR_START_DATE" ;;
  }
  dimension_group: quota_month_start {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."QUOTA_MONTH_START_DATE" ;;
  }
  dimension_group: quota_quarter_start {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."QUOTA_QUARTER_START_DATE" ;;
  }
  dimension: quota_source {
    type: string
    sql: ${TABLE}."QUOTA_SOURCE" ;;
  }
  dimension: quota_sub_category {
    type: string
    sql: ${TABLE}."QUOTA_SUB_CATEGORY" ;;
  }
  dimension: region {
    type: string
    sql: ${TABLE}."REGION" ;;
  }
  dimension: role {
    type: string
    sql: ${TABLE}."ROLE" ;;
  }
  dimension: sales_role {
    type: string
    sql: ${TABLE}."SALES_ROLE" ;;
  }
  dimension: segment {
    type: string
    sql: ${TABLE}."SEGMENT" ;;
  }
  dimension: sub_region {
    type: string
    sql: ${TABLE}."SUB_REGION" ;;
  }
  dimension: title {
    type: string
    sql: ${TABLE}."TITLE" ;;
  }
  dimension: unique_key {
    type: string
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }
  dimension: user_id {
    type: string
    sql: ${TABLE}."USER_ID" ;;
  }
  measure: count {
    type: count
    drill_fields: [name]
  }
}
