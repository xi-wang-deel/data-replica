view: fact_mobility_process_stage_duration {
  sql_table_name:
   -- if dev -- dev_analytics.mobility.fact_mobility_process_stage_duration
   -- if prod -- analytics.mobility.fact_mobility_process_stage_duration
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

  dimension: process_state_duration_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.process_state_duration_id ;;
    description: "unique ID for the record"
  }

  dimension: process_id {
    type: string
    sql: ${TABLE}.process_id ;;
    description: "Unique ID for the record"
  }

  dimension: process_status_id {
    type: string
    sql: ${TABLE}.process_status_id ;;
    description: "Unique Id for the stage"
  }

  dimension: process_status_name {
    type: string
    sql: ${TABLE}.process_status_name ;;
    description: "Name of the process status"
  }

  dimension: is_last_stage {
    type: yesno
    sql: ${TABLE}.is_last_stage ;;
    description: "if the current stage means it is the last in the process"
  }

  dimension: process_status_order {
    type: number
    sql: ${TABLE}.process_status_order ;;
    description: "Order of the process status"
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    description: "Timestamp for stage start"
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

  dimension_group: sla_due_date {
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
    sql: ${TABLE}.sla_due_date ;;
    description: "Due date based on SLA days"
  }

  dimension: next_status {
    type: string
    sql: ${TABLE}.next_status ;;
    description: "what is the status that followed the current one"
  }

  dimension_group: next_status_updated_at {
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
    sql: ${TABLE}.next_status_updated_at ;;
    description: "timestamp for when the process changed status"
  }

  dimension: minutes_in_status {
    type: number
    sql: ${TABLE}.minutes_in_status ;;
    description: "how many minutes has the process been in this status"
  }

  dimension: is_sla_breached {
    type: yesno
    sql: ${TABLE}.is_sla_breached ;;
    description: "Boolean for the process stage not being completed inside the sla range"
  }

  dimension: is_stage_completed {
    type: yesno
    sql: ${TABLE}.is_stage_completed ;;
    description: "Boolean for the stage being completed"
  }

  dimension: processing_agent_name {
    type: string
    sql: ${TABLE}.processing_agent_name ;;
    description: "Agent assigned to the process when it changed stages"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
  }

#}

}
