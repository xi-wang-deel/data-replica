view: fivetran_table_usage_monthly {
  sql_table_name:
    -- if dev -- dev_analytics.data_internal.fivetran_table_usage_monthly
    -- if prod -- analytics.data_internal.fivetran_table_usage_monthly
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'TREVOR_PAHIGIAN' ;;
## Created date:01/17/24;;
## Updated date:01/17/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key"
  }

  dimension: destination_id {
    type: string
    sql: ${TABLE}.destination_id ;;
    description: ""
  }

  dimension: connector_id {
    type: string
    sql: ${TABLE}.connector_id ;;
    description: ""
  }

  dimension: connector_name {
    type: string
    sql: ${TABLE}.connector_name ;;
    description: ""
  }

  dimension: schema_name {
    type: string
    sql: ${TABLE}.schema_name ;;
    description: ""
  }

  dimension: table_name {
    type: string
    sql: ${TABLE}.table_name ;;
    description: ""
  }

  dimension: connector_type {
    type: string
    sql: ${TABLE}.connector_type ;;
    description: ""
  }

  dimension: destination_name {
    type: string
    sql: ${TABLE}.destination_name ;;
    description: ""
  }

  dimension: active_rows_free_monthly {
    type: number
    sql: ${TABLE}.active_rows_free_monthly ;;
    description: ""
  }

  dimension: active_rows_paid_monthly {
    type: number
    sql: ${TABLE}.active_rows_paid_monthly ;;
    description: ""
  }

  dimension: active_rows_total_monthly {
    type: number
    sql: ${TABLE}.active_rows_total_monthly ;;
    description: ""
  }

  dimension_group: date {
    type: time
    timeframes: [
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.date_month ;;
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
