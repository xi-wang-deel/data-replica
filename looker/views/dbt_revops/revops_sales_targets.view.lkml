view: revops_sales_targets {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_revops.revops_sales_targets
    -- if prod -- analytics.dbt_revops.revops_sales_targets
    ;;

  dimension: revops_sales_targets_id {
    description: "This is a primary key for this table - needed to perform aggregate measures."
    primary_key: yes
    hidden: yes
    sql: ${region} || ${segment} || ${sub_region} || ${horsemen} || ${metric} || ${target_month} ;;
  }

  dimension_group: target {
    type: time
    timeframes: [
      month
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."TARGET_MONTH" ;;
  }

  dimension: region {
    type: string
    sql: ${TABLE}."REGION" ;;
  }

  dimension: sub_region {
    type: string
    sql: ${TABLE}."SUB_REGION" ;;
  }

  dimension: tier {
    type: string
    sql: ${TABLE}."TIER" ;;
  }

  dimension: segment {
    type: string
    sql: ${TABLE}."SEGMENT" ;;
  }

  dimension: horsemen {
    type: string
    sql: ${TABLE}."HORSEMEN" ;;
  }

  dimension: metric {
    type: string
    sql: ${TABLE}."METRIC" ;;
  }

  dimension: target {
    type: number
    sql: ${TABLE}."TARGET" ;;
  }

  measure: sum_leads_target {
    label: "Lead Target"
    type: sum
    sql: ${TABLE}."TARGET" ;;
    value_format_name: decimal_1
    filters: [metric: "Leads"]
  }

  measure: sum_sqo_target {
    label: "SQO Target"
    type: sum
    sql: ${TABLE}."TARGET" ;;
    value_format_name: decimal_1
    filters: [metric: "SQO"]
  }

  measure: sum_closed_won_target {
    label: "Closed Won Target"
    type: sum
    sql: ${TABLE}."TARGET" ;;
    value_format_name: decimal_1
    filters: [metric: "Closed Won"]
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
