include: "/looker/views/dbt_jira/base/fact_jira_slas.view.lkml"

view: +fact_jira_slas {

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

  measure: avg_hs_between_sla_breached_and_sla_resolved {
    type: average
    value_format: "0.0"
    label: "Average Time Between SLA Breached & SLA Resolved in Business Hs"
    group_label: "Time Between SLA Breached & SLA Resolved in Business Hs"
    sql: (${elapsed_time_business_hs_open} - ${sla_goal_duration_hs}) ;;
    description: "Average Time Between SLA Breached & SLA Resolved in Business Hs"
    drill_fields: [sla_detail*]
  }

  measure: median_hs_between_sla_breached_and_sla_resolved {
    type: number
    value_format: "0.0"
    label: "Median Time Between SLA Breached & SLA Resolved in Business Hs"
    group_label: "Time Between SLA Breached & SLA Resolved in Business Hs"
    sql: median(${elapsed_time_business_hs_open} - ${sla_goal_duration_hs}) ;;
    description: "Median Time Between SLA Breached & SLA Resolved in Business Hs"
    drill_fields: [sla_detail*]
  }

  measure: max_hs_between_sla_breached_and_sla_resolved {
    type: max
    value_format: "0.0"
    label: "Max Time Between SLA Breached & SLA Resolved in Business Hs"
    group_label: "Time Between SLA Breached & SLA Resolved in Business Hs"
    sql: (${elapsed_time_business_hs_open} - ${sla_goal_duration_hs}) ;;
    description: "Max Time Between SLA Breached & SLA Resolved in Business Hs"
    drill_fields: [sla_detail*]
  }


####### SETS

  set: sla_detail {
    fields: [fact_jira_issues.jira_issue_link, fact_jira_issues.OPS_SD_SubCategory, fact_jira_issues.issue_type, fact_jira_issues.team_handling, fact_jira_issues.assignee, sla_name, sla_start_time_time, sla_stop_time_time, elapsed_time_business_hs_open, sla_goal_duration_hs, avg_hs_between_sla_breached_and_sla_resolved ]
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
