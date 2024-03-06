include: "/looker/views/dbt_admin/base/snowflake_account_usage_daily.view.lkml"

view: +snowflake_account_usage_daily {

##################
#----AIRFLOW DAG MEASURES----#
##################

#{

  measure: sum_total_credits {
    type: sum
    value_format: "0.0"
    sql: ${TABLE}.total_credits ;;
    description: ""
  }

  measure: sum_compute_credits {
    type: sum
    value_format: "0.0"
    sql: ${TABLE}.compute_credits ;;
    description: ""
  }

  measure: sum_storage_credits {
    type: sum
    value_format: "0.0"
    sql: ${TABLE}.storage_credits ;;
    description: ""
  }

  measure: sum_cloud_services_credits {
    type: sum
    value_format: "0.0"
    sql: ${TABLE}.cloud_services_credits ;;
    description: ""
  }

  measure: sum_adj_for_incl_cloud_services_credits {
    type: sum
    value_format: "0.0"
    sql: ${TABLE}.adj_for_incl_cloud_services_credits ;;
    description: ""
  }

  measure: sum_automatic_clustering_credits {
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.automatic_clustering_credits ;;
    description: ""
  }

  measure: sum_data_transfer_credits {
    type: sum
    value_format: "0.0"
    sql: ${TABLE}.data_transfer_credits ;;
    description: ""
  }

  measure: sum_snowpipe_credits {
    type: sum
    value_format: "0.0"
    sql: ${TABLE}.snowpipe_credits ;;
    description: ""
  }

  measure: sum_overage_adj_for_incl_cloud_services_credits {
    type: sum
    value_format: "0.0"
    sql: ${TABLE}.overage_adj_for_incl_cloud_services_credits ;;
    description: ""
  }

  measure: sum_overage_cloud_services_credits {
    type: sum
    value_format: "0.0"
    sql: ${TABLE}.overage_cloud_services_credits ;;
    description: ""
  }

  measure: sum_overage_compute_credits {
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.overage_compute_credits ;;
    description: ""
  }

  measure: sum_overage_storage_credits {
    type: sum
    value_format: "0.0"
    sql: ${TABLE}.overage_storage_credits ;;
    description: ""
  }

  measure: sum_adjustment_cloud_services_credits {
    type: sum
    value_format: "0.0"
    sql: ${TABLE}.adjustment_cloud_services_credits ;;
    description: ""
  }

  measure: sum_total_spend_usd {
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.total_spend_usd ;;
    description: ""
  }

  measure: sum_compute_spend_usd {
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.compute_spend_usd ;;
    description: ""
  }

  measure: sum_storage_spend_usd {
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.storage_spend_usd ;;
    description: ""
  }

  measure: sum_cloud_services_spend_usd {
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.cloud_services_spend_usd ;;
    description: ""
  }

  measure: sum_adj_for_incl_cloud_services_spend_usd {
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.adj_for_incl_cloud_services_spend_usd ;;
    description: ""
  }

  measure: sum_automatic_clustering_spend_usd {
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.automatic_clustering_spend_usd ;;
    description: ""
  }

  measure: sum_data_transfer_spend_usd {
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.data_transfer_spend_usd ;;
    description: ""
  }

  measure: sum_snowpipe_spend_usd {
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.snowpipe_spend_usd ;;
    description: ""
  }

  measure: sum_overage_adj_for_incl_cloud_services_spend_usd {
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.overage_adj_for_incl_cloud_services_spend_usd ;;
    description: ""
  }

  measure: sum_overage_cloud_services_spend_usd {
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.overage_cloud_services_spend_usd ;;
    description: ""
  }

  measure: sum_overage_compute_spend_usd {
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.overage_compute_spend_usd ;;
    description: ""
  }

  measure: sum_overage_storage_spend_usd {
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.overage_storage_spend_usd ;;
    description: ""
  }

  measure: sum_adjustment_cloud_services_spend_usd {
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.adjustment_cloud_services_spend_usd ;;
    description: ""
  }

  measure: end_of_period_account_balance_usd {
    type: min
    value_format_name: currency_value_format
    sql: ${TABLE}.daily_remaining_balance ;;
    description: "This is the last account balance usd value from the period"
  }

  measure: avg_daily_spend_usd {
    type: average
    value_format_name: currency_value_format
    sql: ${TABLE}.total_spend_usd ;;
    description: "This shows average daily spend in USD"
  }

  measure: avg_daily_credits_usd {
    type: average
    value_format_name: decimal_1
    sql: ${TABLE}.total_credits ;;
    description: "This shows average daily credits used"
  }
#}


}
