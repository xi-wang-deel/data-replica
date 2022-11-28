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


    dimension: issue_id {
      type: number
      sql: ${TABLE}."ISSUE_ID" ;;
    }


    dimension: sla_name {
      type: string
      sql: ${TABLE}."SLA_NAME" ;;
    }

  dimension: is_sla_breached {
    type: yesno
    sql: ${TABLE}."IS_SLA_BREACHED" ;;
  }

  dimension: is_sla_paused {
    type: yesno
    sql: ${TABLE}."IS_SLA_PAUSED";;
  }

  dimension: sla_goal_duration_hs {
    type: number
    sql: ${TABLE}."SLA_GOAL_DURATION_HS" ;;
  }

  dimension: sla_remaining_time_in_hs {
    type: number
    sql:
        case
            when ${TABLE}."SLA_REMAINING_TIME_HS" > 0
            then ${TABLE}."SLA_REMAINING_TIME_HS"
            else 0
        end ;;
  }


  dimension: sla_time_since_breached_in_hs {
    type: number
    sql:
        case
            when ${TABLE}."SLA_REMAINING_TIME_HS" < 0
            then (${TABLE}."SLA_REMAINING_TIME_HS"*-1)
            else 0
        end ;;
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
  }


  dimension: elapsed_time_calendar_hs_open {
    type: number
    sql: ${TABLE}."ELAPSED_TIME_CALENDAR_HS_OPEN" ;;
  }


### custom dimensions ###
  dimension: surrogate_key {
    type: string
    sql: concat(${issue_id}, ${sla_name});;
    primary_key: yes
    hidden: yes
  }


}
