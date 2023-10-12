view: fact_jira_slas {
  sql_table_name: "DBT_JIRA"."FACT_JIRA_SLAS"

          ;;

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
      #convert_tz: no
      #datatype: date
      sql: ${TABLE}."SLA_START_TIME" ;;
      description: "Considers latest Creation/Reopening Date to start timing SLA Calculation"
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
      #convert_tz: no
      #datatype: date
      sql: ${TABLE}."SLA_STOP_TIME" ;;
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
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}."SLA_BREACHED_AT" ;;
      description: "SLA breach time, Only registered for SLAs with breach tag used accross all SOP projects:  Total Processing Time, Pending Requestor SLA, L3 Processing Time"
    }

    dimension: issue_id {
      type: number
      sql: ${TABLE}."ISSUE_ID" ;;
      description: "JIRA Issue Primary Key identifier"
    }


    dimension: sla_name {
      type: string
      sql: ${TABLE}."SLA_NAME" ;;
      description: "Name of the SLA applied"
    }

  dimension: is_sla_breached {
    type: yesno
    sql: ${TABLE}."IS_SLA_BREACHED" ;;
    description: "Indicates if SLA was breached"
  }

  dimension: is_sla_paused {
    type: yesno
    sql: ${TABLE}."IS_SLA_PAUSED";;
    description: "Indicates if SLA was paused"
  }

  dimension: sla_goal_duration_hs {
    type: number
    sql: ${TABLE}."SLA_GOAL_DURATION_HS" ;;
    description: "Indicates SLA completion target in hours"
  }

  dimension: sla_remaining_time_in_hs {
    type: number
    sql:
        case
            when ${TABLE}."SLA_REMAINING_TIME_HS" > 0
            then ${TABLE}."SLA_REMAINING_TIME_HS"
            else 0
        end ;;
    description: "Indicates remaining hours until the SLA is breached"
  }


  dimension: sla_time_since_breached_in_hs {
    type: number
    sql:
        case
            when ${TABLE}."SLA_REMAINING_TIME_HS" < 0
            then (${TABLE}."SLA_REMAINING_TIME_HS"*-1)
            else 0
        end ;;
    description: "Indicates hours since the SLA was breached"
  }


# dimension: sla_time_since_breached_in_days {
#   type: number
#   sql:
#       case
#           when ${TABLE}."SLA_REMAINING_TIME_HS" < 0
#           then (${TABLE}."SLA_REMAINING_TIME_HS"*-1/24)
#           else 0
#       end ;;
# }

  dimension: elapsed_time_business_hs_open {
    type: number
    sql: ${TABLE}."ELAPSED_TIME_BUSINESS_HS_OPEN" ;;
    description: "Spent business hours until the SLA clock was stopped"
  }


  dimension: elapsed_time_calendar_hs_open {
    type: number
    sql: ${TABLE}."ELAPSED_TIME_CALENDAR_HS_OPEN" ;;
    description: "Spent hours until the SLA clock was stopped"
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

}
