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

  dimension: gs_user_id {
    type: string
    hidden: yes
    sql: ${TABLE}.gs_user_id ;;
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

  dimension: sub_department {
    type: string
    sql: ${TABLE}."SUB_DEPARTMENT" ;;
  }

  # PTO DIMESNSIONS

  dimension: first_past_pto_date {
    group_label: "PTO Dimensions"
    description: "Returns the date of the most recent PTO exercised"
    type: date
    sql: ${TABLE}."FIRST_PAST_PTO_DATE" ;;
  }

  dimension: first_future_pto_date {
    group_label: "PTO Dimensions"
    description: "Returns the date of the next closest PTO planned"
    type: date
    sql: ${TABLE}."FIRST_FUTURE_PTO_DATE" ;;
  }

  dimension: has_pto_in_next_5_days {
    group_label: "PTO Dimensions"
    description: "Returns TRUE is a user has PTO scheduled in the following 5 days"
    type: yesno
    sql: ${TABLE}."HAS_PTO_IN_NEXT_5_DAYS" ;;
  }

  dimension: was_on_pto_in_past_2_days {
    group_label: "PTO Dimensions"
    description: "Returns TRUE is a user had PTO scheduled in the past 2 days"
    type: yesno
    sql: ${TABLE}."WAS_ON_PTO_IN_PAST_2_DAYS" ;;
  }

  dimension: is_on_pto_now {
    group_label: "PTO Dimensions"
    description: "Returns TRUE if a user is currently out of office"
    type: yesno
    sql: ${TABLE}."IS_ON_PTO_NOW" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }

  measure: count_on_pto_now {
    group_label: "PTO Measures"
    description: "Returns the number of users who are currently out of office"
    type: count
    filters: [is_on_pto_now: "yes"]
  }

  measure: count_has_pto_in_5_days {
    group_label: "PTO Measures"
    description: "Returns the number of users with PTO scheduled in the next 5 days"
    type: count
    filters: [has_pto_in_next_5_days: "yes"]
  }

  measure: count_was_on_pto_in_past_2_days {
    group_label: "PTO Measures"
    description: "Returns the number of users with PTO scheduled in the past 2 days"
    type: count
    filters: [was_on_pto_in_past_2_days: "yes"]
  }

}
