include: "/looker/views/dbt_admin/base/snowflake_warehouse_usage_daily.view.lkml"

view: +snowflake_warehouse_usage_daily {

##################
#----AIRFLOW DAG MEASURES----#
##################

#{

  measure: sum_credits_used {
    type: sum
    value_format: "0.0"
    sql: ${TABLE}.credits_used ;;
    description: ""
  }

  measure: sum_credits_used_compute {
    type: sum
    value_format: "0.0"
    sql: ${TABLE}.credits_used_compute ;;
    description: ""
  }

  measure: sum_credits_used_cloud_services {
    type: sum
    value_format: "0.0"
    sql: ${TABLE}.credits_used_cloud_services ;;
    description: ""
  }

  measure: sum_compute_spend_usd {
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.compute_spend_usd ;;
    description: ""
  }

#}

}
