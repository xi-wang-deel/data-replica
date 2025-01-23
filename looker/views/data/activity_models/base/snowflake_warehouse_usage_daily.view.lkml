view: snowflake_warehouse_usage_daily {
  sql_table_name:
    -- if dev -- dev_analytics.data_internal.snowflake_warehouse_usage_daily
    -- if prod -- analytics.data_internal.snowflake_warehouse_usage_daily
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'TREVOR_PAHIGIAN' ;;
## Created date:01/14/24;;
## Updated date:01/14/24;;
## Description:None;;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      date_date,
      warehouse_id,
      warehouse_name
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

  dimension: warehouse_id {
    type: number
    sql: ${TABLE}.warehouse_id ;;
    description: ""
  }

  dimension: warehouse_name {
    type: string
    sql: ${TABLE}.warehouse_name ;;
    description: ""
  }

  dimension: account_name {
    type: string
    sql: ${TABLE}.account_name ;;
    description: ""
  }

  dimension: credits_used {
    type: number
    sql: ${TABLE}.credits_used ;;
    description: ""
  }

  dimension: credits_used_compute {
    type: number
    sql: ${TABLE}.credits_used_compute ;;
    description: ""
  }

  dimension: credits_used_cloud_services {
    type: number
    sql: ${TABLE}.credits_used_cloud_services ;;
    description: ""
  }

  dimension: compute_spend_usd {
    type: number
    sql: ${TABLE}.compute_spend_usd ;;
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

#}

}
