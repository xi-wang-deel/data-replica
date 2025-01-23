view: fivetran_destination_usage_monthly {
  sql_table_name:
    -- if dev -- dev_analytics.data_internal.fivetran_destination_usage_monthly
    -- if prod -- analytics.data_internal.fivetran_destination_usage_monthly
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

  dimension: destination_name {
    type: string
    sql: ${TABLE}.destination_name ;;
    description: ""
  }

  dimension: credits_spent {
    type: number
    sql: ${TABLE}.credits_spent ;;
    description: ""
  }

  dimension: dollars_spent {
    type: number
    sql: ${TABLE}.dollars_spent ;;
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

  dimension: credits_spent_per_million_mar {
    type: number
    sql: ${TABLE}.credits_spent_per_million_mar ;;
    description: ""
  }

  dimension: mar_per_credit_spent {
    type: number
    sql: ${TABLE}.mar_per_credit_spent ;;
    description: ""
  }

  dimension: amount_spent_per_million_mar {
    type: number
    sql: ${TABLE}.amount_spent_per_million_mar ;;
    description: ""
  }

  dimension: mar_per_amount_spent {
    type: number
    sql: ${TABLE}.mar_per_amount_spent ;;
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
