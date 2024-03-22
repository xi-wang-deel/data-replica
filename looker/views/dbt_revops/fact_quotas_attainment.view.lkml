view: fact_quotas_attainment {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_revops.fact_quotas_attainment
    -- if prod -- analytics.dbt_revops.fact_quotas_attainment
    ;;

  dimension: manager {
    type: string
    sql: ${TABLE}."MANAGER" ;;
  }

  dimension_group: month {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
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

  measure: overassign_quota {
    type: sum
    precision: 2
    value_format: "$###,###"
    sql: ${TABLE}."OVERASSIGN_QUOTA" ;;
  }

  measure: quota {
    type: sum
    precision: 2
    value_format: "$###,###"
    sql: ${TABLE}."QUOTA" ;;
  }

  measure: crediting_revenue {
    type: sum
    precision: 2
    value_format: "$###,###"
    sql: ${TABLE}."CREDITING_REVENUE" ;;
  }

  measure: crediting_revenue_mtd {
    type: sum
    precision: 2
    value_format: "$###,###"
    sql: ${TABLE}."CREDITING_REVENUE_MTD" ;;
  }

  measure: count {
    type: count
    drill_fields: [name]
  }
}
