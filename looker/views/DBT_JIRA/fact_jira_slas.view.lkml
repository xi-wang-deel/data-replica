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
      primary_key: yes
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

  dimension: sla_goal_duration_hs {
    type: number
    sql: ${TABLE}."SLA_GOAL_DURATION_HS" ;;
  }

  dimension: sla_remaining_time_hs {
    type: number
    sql: ${TABLE}."SLA_REMAINING_TIME_HS" ;;
  }

  dimension: elapsed_time_business_hs_open {
    type: number
    sql: ${TABLE}."ELAPSED_TIME_BUSINESS_HS_OPEN" ;;
  }


  dimension: elapsed_time_calendar_hs_open {
    type: number
    sql: ${TABLE}."ELAPSED_TIME_CALENDAR_HS_OPEN" ;;
  }



}
