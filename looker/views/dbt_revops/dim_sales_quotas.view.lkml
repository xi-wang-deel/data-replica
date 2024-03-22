view: dim_sales_quotas {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_revops.dim_sales_quotas
    -- if prod -- analytics.dbt_revops.dim_sales_quotas
    ;;

  dimension: manager {
    type: string
    sql: ${TABLE}."MANAGER" ;;
  }

  dimension: month {
    type: string
    sql: ${TABLE}."MONTH" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: overassign {
    type: number
    sql: ${TABLE}."OVERASSIGN" ;;
  }

  dimension: overassign_quota {
    type: number
    sql: ${TABLE}."OVERASSIGN_QUOTA" ;;
  }

  dimension: quota {
    type: number
    sql: ${TABLE}."QUOTA" ;;
  }

  dimension: quota_cntry_l_1 {
    type: string
    sql: ${TABLE}."QUOTA_CNTRY_L_1" ;;
  }

  dimension: quota_cntry_l_2 {
    type: string
    sql: ${TABLE}."QUOTA_CNTRY_L_2" ;;
  }

  dimension: quota_mgr_l_1 {
    type: string
    sql: ${TABLE}."QUOTA_MGR_L_1" ;;
  }

  dimension: quota_mgr_l_2 {
    type: string
    sql: ${TABLE}."QUOTA_MGR_L_2" ;;
  }

  dimension: quota_mgr_l_3 {
    type: string
    sql: ${TABLE}."QUOTA_MGR_L_3" ;;
  }

  dimension: region {
    type: string
    sql: ${TABLE}."REGION" ;;
  }

  dimension: role {
    type: string
    sql: ${TABLE}."ROLE" ;;
  }

  dimension: sales_leader {
    type: string
    sql: ${TABLE}."SALES_LEADER" ;;
  }

  dimension: segment {
    type: string
    sql: ${TABLE}."SEGMENT" ;;
  }

  dimension: sub_region {
    type: string
    sql: ${TABLE}."SUB_REGION" ;;
  }

  dimension: territory {
    type: string
    sql: ${TABLE}."TERRITORY" ;;
  }

  dimension: user_id {
    type: string
    sql: ${TABLE}."USER_ID" ;;
  }

  dimension: valid_from {
    type: string
    sql: ${TABLE}."VALID_FROM" ;;
  }

  dimension: valid_to {
    type: string
    sql: ${TABLE}."VALID_TO" ;;
  }

  measure: count {
    type: count
    drill_fields: [name]
  }
}
