view: snowflake_account_usage_daily {
  sql_table_name:
    -- if dev -- dev_analytics.data_internal.snowflake_account_usage_daily
    -- if prod -- analytics.data_internal.snowflake_account_usage_daily
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'TREVOR_PAHIGIAN' ;;
## Created date:01/14/24;;
## Updated date:01/14/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      date_date,
      compute_spend_usd,
      storage_spend_usd,
      automatic_clustering_spend_usd,
      data_transfer_spend_usd,
      snowpipe_spend_usd,
      total_spend_usd
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    hidden: yes
    primary_key: yes
    type: string
    sql: ${TABLE}.unique_key  ;;
  }

  dimension_group: date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.date ;;
    description: ""
  }

  dimension: daily_remaining_balance {
    type: number
    sql: ${TABLE}.daily_remaining_balance ;;
    description: ""
  }

  dimension: total_credits {
    type: number
    sql: ${TABLE}.total_credits ;;
    description: ""
  }

  dimension: compute_credits {
    type: number
    sql: ${TABLE}.compute_credits ;;
    description: ""
  }

  dimension: storage_credits {
    type: number
    sql: ${TABLE}.storage_credits ;;
    description: ""
  }

  dimension: cloud_services_credits {
    type: number
    sql: ${TABLE}.cloud_services_credits ;;
    description: ""
  }

  dimension: adj_for_incl_cloud_services_credits {
    type: number
    sql: ${TABLE}.adj_for_incl_cloud_services_credits ;;
    description: ""
  }

  dimension: automatic_clustering_credits {
    type: number
    sql: ${TABLE}.automatic_clustering_credits ;;
    description: ""
  }

  dimension: data_transfer_credits {
    type: number
    sql: ${TABLE}.data_transfer_credits ;;
    description: ""
  }

  dimension: snowpipe_credits {
    type: number
    sql: ${TABLE}.snowpipe_credits ;;
    description: ""
  }

  dimension: overage_adj_for_incl_cloud_services_credits {
    type: number
    sql: ${TABLE}.overage_adj_for_incl_cloud_services_credits ;;
    description: ""
  }

  dimension: overage_cloud_services_credits {
    type: number
    sql: ${TABLE}.overage_cloud_services_credits ;;
    description: ""
  }

  dimension: overage_compute_credits {
    type: number
    sql: ${TABLE}.overage_compute_credits ;;
    description: ""
  }

  dimension: overage_storage_credits {
    type: number
    sql: ${TABLE}.overage_storage_credits ;;
    description: ""
  }

  dimension: adjustment_cloud_services_credits {
    type: number
    sql: ${TABLE}.adjustment_cloud_services_credits ;;
    description: ""
  }

  dimension: total_spend_usd {
    type: number
    sql: ${TABLE}.total_spend_usd ;;
    description: ""
  }

  dimension: compute_spend_usd {
    type: number
    sql: ${TABLE}.compute_spend_usd ;;
    description: ""
  }

  dimension: storage_spend_usd {
    type: number
    sql: ${TABLE}.storage_spend_usd ;;
    description: ""
  }

  dimension: cloud_services_spend_usd {
    type: number
    sql: ${TABLE}.cloud_services_spend_usd ;;
    description: ""
  }

  dimension: adj_for_incl_cloud_services_spend_usd {
    type: number
    sql: ${TABLE}.adj_for_incl_cloud_services_spend_usd ;;
    description: ""
  }

  dimension: automatic_clustering_spend_usd {
    type: number
    sql: ${TABLE}.automatic_clustering_spend_usd ;;
    description: ""
  }

  dimension: data_transfer_spend_usd {
    type: number
    sql: ${TABLE}.data_transfer_spend_usd ;;
    description: ""
  }

  dimension: snowpipe_spend_usd {
    type: number
    sql: ${TABLE}.snowpipe_spend_usd ;;
    description: ""
  }

  dimension: overage_adj_for_incl_cloud_services_spend_usd {
    type: number
    sql: ${TABLE}.overage_adj_for_incl_cloud_services_spend_usd ;;
    description: ""
  }

  dimension: overage_cloud_services_spend_usd {
    type: number
    sql: ${TABLE}.overage_cloud_services_spend_usd ;;
    description: ""
  }

  dimension: overage_compute_spend_usd {
    type: number
    sql: ${TABLE}.overage_compute_spend_usd ;;
    description: ""
  }

  dimension: overage_storage_spend_usd {
    type: number
    sql: ${TABLE}.overage_storage_spend_usd ;;
    description: ""
  }

  dimension: adjustment_cloud_services_spend_usd {
    type: number
    sql: ${TABLE}.adjustment_cloud_services_spend_usd ;;
    description: ""
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

  measure: sum_total_spend_usd {
    group_label: "Sum Total Spend USD"
    hidden: no
    type: sum
    value_format_name: usd
    sql: ${TABLE}.total_spend_usd ;;
    description: "Sum total spent value in a given period."
    drill_fields: [detail*]
  }

#}

}
