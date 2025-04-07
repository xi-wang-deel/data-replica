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
## Created date:04/01/24;;
## Updated date:04/01/24;;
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

  dimension: process_state_duration_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.process_state_duration_id ;;
    description: "unique ID for the record"
  }

  dimension: process_id {
    type: string
    sql: ${TABLE}.process_id ;;
    description: "Unique ID for the process"
  }

  dimension: process_status_name {
    type: string
    sql: ${TABLE}.process_status_name ;;
    description: "Name of the process status"
  }

  dimension: process_status_order {
    type: number
    sql: ${TABLE}.process_status_order ;;
    description: "Order of the process status"
  }

  dimension: is_sla_breached {
    type: yesno
    sql: ${TABLE}.is_sla_breached ;;
    description: "Boolean for the process stage not being completed inside the sla range"
  }

  dimension: sla_days {
    type: number
    sql: ${TABLE}.sla_days ;;
    description: "days it should take the agent to complete the process"
  }

  dimension_group: due {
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
    sql: ${TABLE}.due_date ;;
    description: "date the process should be delivered"
  }

  dimension: is_last_stage {
    type: yesno
    sql: ${TABLE}.is_last_stage ;;
    description: "if the current stage means it is the last in the process"
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp for record last updated time"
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
