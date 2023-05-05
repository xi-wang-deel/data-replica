view: dim_salesforce_user {
  sql_table_name: "DBT_SALES"."DIM_SALESFORCE_USER"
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
    sql: CAST(${TABLE}."CREATED_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: department {
    type: string
    sql: ${TABLE}."DEPARTMENT" ;;
  }

  dimension: is_active {
    type: yesno
    sql: ${TABLE}."IS_ACTIVE" ;;
  }

  dimension: manager_id {
    type: string
    hidden: yes
    sql: ${TABLE}."MANAGER_ID" ;;
  }

  dimension: manager_name {
    type: string
    sql: ${TABLE}."MANAGER_NAME" ;;
  }

  dimension: region {
    type: string
    sql: ${TABLE}."REGION" ;;
  }

  dimension: sub_region {
    type: string
    sql: ${TABLE}."SUB_REGION" ;;
  }

  dimension: sales_lead {
    type: string
    sql: ${TABLE}."SALES_LEAD" ;;
  }

  dimension: segment {
    type: string
    sql: ${TABLE}."SEGMENT" ;;
  }

  dimension: segment_clean {
    type: string
    sql:
      case
        when ${segment} = 'ENT;MM;SMB' then 'SMB'
        when ${segment} = 'ENT;MM' then 'MM'
        when ${segment} = 'MM;SMB' then 'SMB'
        when ${segment} = 'STRATEGIC' then 'ENT'
        when ${segment} = 'ALL' then 'SMB'
        else ${segment}
      end;;
  }

  dimension: team {
    type: string
    sql: ${TABLE}."TEAM" ;;
  }

  dimension: title {
    type: string
    sql: ${TABLE}."TITLE" ;;
  }

  dimension: user_email {
    type: string
    sql: ${TABLE}."USER_EMAIL" ;;
  }

  dimension: user_id {
    type: string
    primary_key: yes
    hidden: yes
    sql: ${TABLE}."USER_ID" ;;
  }

  dimension: user_name {
    type: string
    sql: ${TABLE}."USER_NAME" ;;
  }

  dimension: user_role_id {
    type: string
    hidden: yes
    sql: ${TABLE}."USER_ROLE_ID" ;;
  }

  dimension: role {
    type: string
    sql: ${TABLE}."ROLE" ;;
  }

  dimension: deel_department {
    type: string
    sql: ${TABLE}."DEEL_DEPARTMENT" ;;
  }

  dimension: seniority_level {
    type: string
    sql: ${TABLE}."SENIORITY_LEVEL" ;;
  }

  dimension: is_manager {
    type: yesno
    sql: ${TABLE}."IS_MANAGER" ;;
  }

  dimension: products {
    type: string
    sql: ${TABLE}."PRODUCTS" ;;
  }

  dimension: region_tier {
    type: string
    sql: ${TABLE}."REGION_TIER" ;;
  }

  dimension: country {
    type: string
    sql: ${TABLE}."COUNTRY" ;;
  }

  dimension: user_timezone {
    type: string
    sql: ${TABLE}."USER_TIMEZONE" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }

  dimension: sub_department {
    type: string
    sql: ${TABLE}."SUB_DEPARTMENT" ;;
  }

}
