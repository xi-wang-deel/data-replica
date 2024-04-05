view: snowflake_sensitive_column_usage {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_admin.snowflake_sensitive_column_usage
    -- if prod -- analytics.dbt_admin.snowflake_sensitive_column_usage
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ALAIN_ALAFRIZ' ;;
## Created date:02/01/24;;
## Updated date:02/01/24;;
## Description:None;;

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
    description: ""
  }

  dimension: query_id {
    type: string
    sql: ${TABLE}.query_id ;;
    description: ""
  }

  dimension: user_name {
    type: string
    sql: ${TABLE}.user_name ;;
    description: ""
  }

  dimension_group: query_start_time {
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
    sql: ${TABLE}.query_start_time ;;
    description: ""
  }

  dimension: reference {
    type: string
    sql: ${TABLE}.reference ;;
    description: ""
  }

  dimension: db {
    type: string
    sql: ${TABLE}.db ;;
    description: ""
  }

  dimension: table_schema {
    type: string
    sql: ${TABLE}.table_schema ;;
    description: ""
  }

  dimension: table_name {
    type: string
    sql: ${TABLE}.table_name ;;
    description: ""
  }

  dimension: column_name {
    type: string
    sql: ${TABLE}.column_name ;;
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
