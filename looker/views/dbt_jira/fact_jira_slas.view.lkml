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
      description: "SLA breach time"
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


### custom dimensions ###
  dimension: surrogate_key {
    type: string
    sql: concat(${issue_id}, ${sla_name});;
    primary_key: yes
    hidden: yes
  }

######## MEASURES ##########
  measure: count {
    label: "Count SLA"
    type: count
    drill_fields: [sla_detail*]
    description: "Count of SLAs for the selected issue(s)"
  }

  measure: count_percent {
    type: percent_of_total
    hidden: yes
    sql: ${count} ;;
  }

  measure: count_sla_breached {
    label: "Count SLA Breached"
    type: count_distinct
    sql: case
            when ${is_sla_breached} = 'Yes' then ${issue_id}
         end ;;
    description: "Count SLAs breached"
    drill_fields: [sla_detail*]
  }

  measure: pct_sla_breached {
    label: "% SLA Breached"
    value_format: "0.00\%"
    type: number
    sql: 1.00 * ${count_sla_breached}/nullif(${count},0) * 100 ;;
    description: "Percentage of SLAs breached"
    drill_fields: [sla_detail*]
  }




  measure: avg_hs_sla_open {
    type: average
    value_format: "0.0"
    group_label: "SLA Elapsed Time in Business Hs"
    sql: ${elapsed_time_business_hs_open} ;;
    description: "Average hours an SLA was open"
    drill_fields: [sla_detail*]
  }

  measure: median_hs_sla_open {
    type: number
    value_format: "0.0"
    group_label: "SLA Elapsed Time in Business Hs"
    sql: median(${elapsed_time_business_hs_open}) ;;
    description: "Median hours an SLA was open"
    drill_fields: [sla_detail*]
  }

  measure: avg_minutes_sla_open {
    type: average
    value_format: "0.0"
    group_label: "SLA Elapsed Time in Business Hs"
    sql: (${elapsed_time_business_hs_open} * 60) ;;
    description: "Average minutes an SLA was open"
    drill_fields: [sla_detail*]
  }

  measure: median_minutes_sla_open {
    type: number
    value_format: "0.0"
    group_label: "SLA Elapsed Time in Business Hs"
    sql: median(${elapsed_time_business_hs_open} * 60) ;;
    description: "Median Minutes an SLA was open"
    drill_fields: [sla_detail*]
  }


####### SETS

  set: sla_detail {
    fields: [fact_jira_issues.jira_issue_link, fact_jira_issues.OPS_SD_SubCategory, fact_jira_issues.issue_type, fact_jira_issues.team_handling, fact_jira_issues.assignee, sla_name, sla_start_time_time, sla_stop_time_time, elapsed_time_business_hs_open  ]
  }

##############Dynamic Fields ####################

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter"}
    default_value: "Date"
  }


  dimension: dynamic_timeframe_breached {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${sla_breached_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${sla_breached_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${sla_breached_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${sla_breached_at_quarter})
    END ;;
  }

  dimension: dynamic_timeframe_sla_start_time {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${sla_start_time_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${sla_start_time_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${sla_start_time_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${sla_start_time_quarter})
    END ;;
  }



}
