view: fact_mobility_process_stages {
  sql_table_name:
   -- if dev -- dev_analytics.mobility.fact_mobility_process_stages
   -- if prod -- analytics.mobility.fact_mobility_process_stages
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'FLORIS_EEKEN' ;;
## Created date:05/13/25;;
## Updated date:05/13/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: process_stage_id {
    type: string
    sql: ${TABLE}.process_stage_id ;;
    primary_key: yes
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

  dimension: stage_completed {
    type: yesno
    sql: ${TABLE}.stage_completed ;;
    description: "Boolean flag indicating whether the stage was exited (i.e., moved to another stage)."
  }

  dimension: minutes_in_status {
    type: number
    sql: ${TABLE}.minutes_in_status ;;
    description: "how many minutes has the process been in this status"
  }

  dimension: due_date {
    type: date
    sql: ${TABLE}.due_date ;;
    description: "date the process should be delivered"
  }

  dimension: sla_days {
    type: number
    sql: ${TABLE}.sla_days ;;
    description: "days it should take the agent to complete the process"
  }

  dimension: is_sla_breached {
    type: yesno
    sql: ${TABLE}.is_sla_breached ;;
    description: "Boolean for the process stage not being completed inside the sla range"
  }

  dimension: processing_agent_name {
    type: string
    sql: ${TABLE}.processing_agent_name ;;
    description: "The name of the agent responsible for processing the current stage."
  }

  dimension: gm_agent {
    type: string
    sql: ${TABLE}.gm_agent ;;
    description: "The name of the GM agent"
  }

  dimension: gm_agent_manager_name {
    type: string
    sql: ${TABLE}.gm_agent_manager_name ;;
    description: "The name of the GM's agent manager"
  }

  dimension: is_current_stage {
    type: yesno
    sql: ${TABLE}.is_current_stage ;;
    description: "Is the stage the current stage the process is on as of now"
  }

#}

}
