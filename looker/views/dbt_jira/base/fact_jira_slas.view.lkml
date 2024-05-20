view: fact_jira_slas {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_jira.fact_jira_slas
    -- if prod -- analytics.dbt_jira.fact_jira_slas
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/23;;
## Updated date:12/14/23;;
## Description:' This model stores all SLAs(service level agreements) with their most important metrics (i.e: breached time, remaining time, goal, etc). Teams can track how well they're meeting the level of service expected by their customers. Project admins can create SLA goals that specify the types of requests you want to track and the time it should take to resolve them. Only Service Desk Project SLAs are displayed in this table, team projects SLAs are not synced into Looker. ';;

#}

##################
#------SETS------#
##################

#{

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: issue_id {
    type: number
    sql: ${TABLE}.issue_id ;;
    description: "Is the Database Unique Identifier for each JIRA Issue."
  }

  dimension: sla_name {
    type: string
    sql: ${TABLE}.sla_name ;;
    description: "Name of the SLA applied.
                Jira FRT & NRT SLAs are only valid from 19 February"
  }

  dimension: sla_goal_duration_hs {
    type: number
    sql: ${TABLE}.sla_goal_duration_hs ;;
    description: "Indicates SLA completion target in hours"
  }

  dimension: sla_remaining_time_in_hs {
    type: number
    sql:
        case
            when ${TABLE}.sla_remaining_time_hs > 0
            then ${TABLE}.sla_remaining_time_hs
            else 0
        end ;;
    description: "Indicates remaining hours until the SLA is breached"
  }

  dimension: sla_time_since_breached_in_hs {
    type: number
    sql:
        case
            when ${TABLE}.sla_remaining_time_hs < 0
            then (${TABLE}.sla_remaining_time_hs *-1)
            else 0
        end ;;
    description: "Indicates hours since the SLA was breached"
  }

  dimension: elapsed_time_business_hs_open {
    type: number
    sql: ${TABLE}.elapsed_time_business_hs_open ;;
    description: "Spent business hours until the SLA clock was stopped"
  }


  dimension: elapsed_time_calendar_hs_open {
    type: number
    sql: ${TABLE}.elapsed_time_calendar_hs_open ;;
    description: "Spent hours until the SLA clock was stopped"
  }

  dimension: is_sla_breached {
    type: yesno
    sql: ${TABLE}.is_sla_breached ;;
    description: "Indicates if SLA was breached"
  }

  dimension: is_sla_paused {
    type: yesno
    sql: ${TABLE}.is_sla_paused;;
    description: "Indicates if SLA is currently paused"
  }

  dimension: is_sla_first_occurrence {
    type: yesno
    sql: ${TABLE}.is_sla_first_occurrence;;
    description: "Indicates the SLA first iteration in case the SLA can be retriggered several times"
  }

  dimension: is_sla_last_occurrence {
    type: yesno
    sql: ${TABLE}.is_sla_last_occurrence;;
    description: "Indicates the SLA last iteration in case the SLA can be retriggered several times"
  }


  dimension_group: sla_start_time{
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
    sql: ${TABLE}.sla_start_time ;;
    description: "Timestamp thatConsiders latest Creation/Reopening Date to start timing SLA Calculation"
  }

  dimension_group: sla_stop_time{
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
    sql: ${TABLE}.sla_stop_time ;;
    description: "Stops timing for SLA Calculation"
  }

  dimension_group: sla_breached_at{
    type: time
    timeframes: [
      raw,
      time,
      hour,
      hour_of_day,
      date,
      day_of_week,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.sla_breached_at ;;
    description: "SLA breach time, Only registered for SLAs with breach tag used accross all SOP projects:  Total Processing Time, Pending Requestor SLA, L3 Processing Time"
  }

  dimension_group: first_status_update_after_breach_at {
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
    sql: ${TABLE}.first_status_update_after_breach_at ;;
    description: "First Status Update Timestamp after SLA breach took place. Only registered for SLAs with breach tag used accross all SOP projects:  Total Processing Time, Pending Requestor SLA, L3 Processing Time"
  }

  dimension_group: first_comment_after_breach_at {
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
    sql: ${TABLE}.first_comment_after_breach_at ;;
    description: "First Comment Timestamp after SLA breach took place. Only registered for SLAs with breach tag used accross all SOP projects:  Total Processing Time, Pending Requestor SLA, L3 Processing Time"
  }

#}

}
