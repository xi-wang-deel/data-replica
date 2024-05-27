view: fact_ops_workbench_daily_user_status {
  sql_table_name:
  -- if dev -- dev_analytics.dbt_deel_ops_workbench.fact_ops_workbench_daily_user_status
  -- if prod -- analytics.dbt_deel_ops_workbench.fact_ops_workbench_daily_user_status
  ;;

## Owner: Bohdan Karasov
## Created date: 2024-04-26
## Updated date: 2024-04-26
## Description: This view stores information about WorkBench users online/offline status daily activity and duration.

############
#---SETS---#
############

#{
  set: drill_details {
    fields: [
      unique_key,
      ops_users_id
    ]
  }
#}

##################
#---DIMENSIONS---#
##################

#{
  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}."UNIQUE_KEY" ;;
    description: "Primary key"
  }

  dimension: ops_users_id {
    type: string
    sql: ${TABLE}."OPS_USERS_ID" ;;
    description: "Foreign key, linked to ops workbench user id"
  }

  dimension_group: date {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."DATE" ;;
    description: "Day for a given user"
  }

  dimension: online_duration_seconds {
    type: number
    sql: ${TABLE}."ONLINE_DURATION_SECONDS" ;;
    description: "Duration of user being in online status for the given day in seconds"
  }

  dimension: online_duration_minutes {
    type: number
    sql: ${TABLE}."ONLINE_DURATION_MINUTES" ;;
    description: "Duration of user being in online status for the given day in minutes"
  }

  dimension: online_duration_hours {
    type: number
    sql: ${TABLE}."ONLINE_DURATION_HOURS" ;;
    description: "Duration of user being in online status for the given day in hours"
  }

  dimension: offline_duration_seconds {
    type: number
    sql: ${TABLE}."OFFLINE_DURATION_SECONDS" ;;
    description: "Duration of user being in offline status for the given day in seconds"
  }

  dimension: offline_duration_minutes {
    type: number
    sql: ${TABLE}."OFFLINE_DURATION_MINUTES" ;;
    description: "Duration of user being in offline status for the given day in minutes"
  }

  dimension: offline_duration_hours {
    type: number
    sql: ${TABLE}."OFFLINE_DURATION_HOURS" ;;
    description: "Duration of user being in offline status for the given day in hours"
  }

  dimension: total_duration_seconds {
    type: number
    sql: ${TABLE}."TOTAL_DURATION_SECONDS" ;;
    description: "Sum of online and offline durations for user and day in seconds"
  }
#}

#################
#--- MEASURES---#
#################

#{
  measure: count {
    type: count
    drill_fields: [drill_details*]
    description: "The number of users per day"
    value_format_name: decimal_0
  }
}
#}
