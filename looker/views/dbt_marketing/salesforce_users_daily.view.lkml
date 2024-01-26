view: salesforce_users_daily {
  sql_table_name: "DBT_MARKETING"."SALESFORCE_USERS_DAILY" ;;

  dimension: country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY" ;;
  }

  dimension: deel_department {
    type: string
    sql: ${TABLE}."DEEL_DEPARTMENT" ;;
  }

  dimension: email {
    type: string
    sql: ${TABLE}."EMAIL" ;;
  }

  dimension: is_manager {
    type: yesno
    sql: ${TABLE}."IS_MANAGER" ;;
  }

  dimension: is_currently_active {
    type: yesno
    sql: ${TABLE}."IS_CURRENTLY_ACTIVE" ;;
  }

  dimension: manager {
    hidden: yes
    type: string
    description: "Based on manager_c"
    sql: ${TABLE}."MANAGER" ;;
  }

  dimension: manager_name {
    type: string
    description: "Based on manager_id"
    sql: ${TABLE}."MANAGER_NAME" ;;
  }

  dimension: name {
    type: string
    label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %} Name"
    sql: ${TABLE}."NAME" ;;
  }

  dimension_group: partition {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."PARTITION_DATE" ;;
  }

  dimension_group: max_partition {
    type: time
    timeframes: [date]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."MAX_PARTITION_DATE" ;;
  }

  dimension: products {
    type: string
    sql: ${TABLE}."PRODUCTS" ;;
  }

  dimension: region {
    type: string
    sql: ${TABLE}."REGION" ;;
  }

  dimension: region_tier {
    type: string
    sql: ${TABLE}."REGION_TIER" ;;
  }

  dimension: role {
    type: string
    sql: ${TABLE}."ROLE" ;;
  }

  dimension: sales_lead {
    type: string
    sql: ${TABLE}."SALES_LEAD" ;;
  }

  dimension: segment {
    type: string
    sql: ${TABLE}."SEGMENT" ;;
  }

  dimension: seniority_level {
    type: string
    sql: ${TABLE}."SENIORITY_LEVEL" ;;
  }

  dimension: sub_department {
    type: string
    sql: ${TABLE}."SUB_DEPARTMENT" ;;
  }

  dimension: sub_region {
    type: string
    sql: ${TABLE}."SUB_REGION" ;;
  }

  dimension: team {
    type: string
    sql: ${TABLE}."TEAM" ;;
  }

  dimension: title {
    type: string
    sql: ${TABLE}."TITLE" ;;
  }

  dimension_group: user_created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."USER_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: user_date_id {
    type: string
    sql: ${TABLE}."USER_DATE_ID" ;;
  }

  dimension: user_id {
    type: string
    sql: ${TABLE}."USER_ID" ;;
  }

  dimension_group: user_last_modified {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."USER_LAST_MODIFIED_AT" AS TIMESTAMP_NTZ) ;;
  }

  measure: count {
    type: count
    drill_fields: [name]
  }
}
