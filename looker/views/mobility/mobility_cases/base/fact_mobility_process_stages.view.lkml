view: fact_mobility_process_stages {
  sql_table_name:
   -- if dev -- dev_analytics.mobility.fact_mobility_process_stages
   -- if prod -- analytics.mobility.fact_mobility_process_stages
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:06/17/25;;
## Updated date:06/17/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: process_stage_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.process_stage_id ;;
    description: "Unique ID for the record, generated from the process ID and process status name.
Ensures one row per process + status combination."
  }

  dimension: process_id {
    type: string
    sql: ${TABLE}.process_id ;;
    description: "Unique ID for the record"
  }

  dimension: process_status_name {
    type: string
    sql: ${TABLE}.process_status_name ;;
    description: "Name of the process status"
  }

  dimension_group: stage_start_date {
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
    sql: ${TABLE}.stage_start_date ;;
    description: "Timestamp of the first time the process entered this status, based on the earliest of `created_at` or `updated_at`."
  }

  dimension_group: stage_completion_date {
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
    sql: ${TABLE}.stage_completion_date ;;
    description: "Timestamp of when the process moved out of this status, based on the latest `next_status_updated_at`.
May be null if the process is currently in this status."
  }

  dimension: is_stage_completed {
    type: yesno
    sql: ${TABLE}.is_stage_completed ;;
    description: "Boolean for the stage being completed"
  }

  dimension: minutes_in_status_percentile {
    type: number
    sql: ${TABLE}.minutes_in_status_percentile ;;
    description: "Percentile minutes to complete the process stage for that month"
  }

  dimension: minutes_in_status {
    type: number
    sql: ${TABLE}.minutes_in_status ;;
    description: "how many minutes has the process been in this status"
  }

  dimension: processing_agent_name {
    type: string
    sql: ${TABLE}.processing_agent_name ;;
    description: "The name of the agent responsible for processing the current stage."
  }

#}

}
