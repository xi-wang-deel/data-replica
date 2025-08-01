include: "../base/fact_jira_slas.view.lkml"

view: +fact_jira_slas {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/23;;
## Updated date:12/14/23;;

#}

##################
#------SETS------#
##################

#{
  set: sla_detail {
    fields: [fact_jira_issues.jira_issue_link, fact_jira_issues.OPS_SD_SubCategory, fact_jira_issues.issue_type, fact_jira_issues.team_handling, fact_jira_issues.assignee, sla_name, sla_start_time_time, sla_stop_time_time, elapsed_time_business_hs_open, sla_goal_duration_hs, avg_hs_between_sla_breached_and_sla_resolved ]
  }

  set: sla_breach_detail {
    fields: [fact_jira_issues.jira_issue_link, fact_jira_issues.OPS_SD_SubCategory, fact_jira_issues.issue_type, sla_name, sla_breached_at_time, first_status_update_after_breach_at_time, hours_between_ticket_breached_and_following_status_update ]
  }
#}

############################
#------DYNAMIC FIELDS------#
############################

#{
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
#}


##################
#---DIMENSIONS---#
##################

#{



  dimension: sla_remaining_time_in_hs {
    type: number
    sql:
        case
            when ${sla_remaining_time_hs} > 0
            then ${sla_remaining_time_hs}
            else 0
        end ;;
    description: "Indicates remaining hours until the SLA is breached"
  }

  dimension: sla_time_since_breached_in_hs {
    type: number
    sql:
        case
            when ${sla_remaining_time_hs} < 0
            then (${sla_remaining_time_hs} *-1)
            else 0
        end ;;
    description: "Indicates hours since the SLA was breached"
  }

  dimension: surrogate_key {
    type: string
    sql: concat(${issue_id}, ${sla_name});;
    primary_key: yes
    hidden: yes
  }

  dimension: hours_between_ticket_breached_and_following_status_update {
    group_label: "Status Update after Breach"
    label: "Hs between Ticket Breached & Following Status Update"
    type: number
    sql:  datediff(hours, ${sla_breached_at_time}, ${first_status_update_after_breach_at_time})  ;;
    value_format_name: duration_hours
    description: "Total hs between ticket breached and following status update."
  }

  dimension: are_hours_between_ticket_breached_and_following_status_update_less_24 {
    group_label: "Status Update after Breach"
    label: "Total Hs between Ticket Breached & Following Status Update are less than 24hs?"
    type: yesno
    sql: (datediff(hours, ${sla_breached_at_time}, ${first_status_update_after_breach_at_time})< 24) ;;
    description: "True if less than 24hs between ticket breached and following status update."
  }

  dimension: hours_between_ticket_breached_and_following_comment {
    group_label: "Comment after Breach"
    label: "Hs between Ticket Breached & Following Comment"
    type: number
    sql:  datediff(hours, ${sla_breached_at_time}, ${first_comment_after_breach_at_time})  ;;
    value_format_name: duration_hours
    description: "Total hs between ticket breached and following Comment."
  }

  dimension: are_hours_between_ticket_breached_and_following_comment_less_24 {
    group_label: "Status Update after Breach"
    label: "Total Hs between Ticket Breached & Following Comment are less than 24hs?"
    type: yesno
    sql: (datediff(hours, ${sla_breached_at_time}, ${first_comment_after_breach_at_time})< 24) ;;
    description: "True if less than 24hs between ticket breached and following Comment."
  }

#}

##################
#---MEASURES---#
##################

#{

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
    description: "Count distinct SLAs breached"
    filters: [is_sla_breached: "Yes"]
    drill_fields: [sla_detail*]
  }

  measure: pct_sla_breached {
    label: "% SLA Breached"
    value_format: "0.00\%"
    type: number
    sql: 1.00 * ${count_sla_breached}/nullif(${count},0) * 100 ;;
    description: "Percentage of SLAs that were breached"
    drill_fields: [sla_detail*]
  }

  measure: pct_sla_adherence {
    label: "% SLA Adherence"
    value_format: "0.00\%"
    type: number
    sql: 100 - 1.00 * ${count_sla_breached}/nullif(${count},0) * 100 ;;
    description: "Percentage of SLAs that were not breached"
    drill_fields: [sla_detail*]
  }

  measure: dpt_avg_hs_sla_open {
    label: "DPT - Avg hs Open"
    type: average
    value_format: "0.0"
    group_label: "SLA Elapsed Time in Business Hs"
    sql: case
            when ${sla_name} = 'Department Processing Time' then ${elapsed_time_business_hs_open}
         end;;
    description: "Average hours DPT(Department Processing Time) SLA was open"
    drill_fields: [sla_detail*]
  }

  measure: dpt_median_hs_sla_open {
    label: "DPT - Median hs Open"
    type: median
    value_format: "0.0"
    group_label: "SLA Elapsed Time in Business Hs"
    sql: case
            when ${sla_name} = 'Department Processing Time' then ${elapsed_time_business_hs_open}
         end;;
    description: "Median hours DPT(Department Processing Time) SLA was open"
    drill_fields: [sla_detail*]
  }

  measure: count_dpt_sla {
    group_label: "OSHD SLAs"
    label: "Count DPT SLAs"
    hidden: yes
    type: count_distinct
    sql: case
            when ${sla_name} = 'Department Processing Time' then ${issue_id}
         end ;;
    description: "Count total DPT(Department Processing Time) SLAs"
    drill_fields: [sla_detail*]
  }

  measure: count_dpt_sla_breached {
    group_label: "OSHD SLAs"
    label: "Count DPT SLA Breached"
    type: count_distinct
    sql: case
            when ${is_sla_breached} = 'Yes' and ${sla_name} = 'Department Processing Time' then ${issue_id}
         end ;;
    description: "Count total DPT(Department Processing Time) SLAs that were breached"
    drill_fields: [sla_detail*]
  }

  measure: pct_dpt_sla_breached {
    group_label: "OSHD SLAs"
    label: "% DPT SLA Breached"
    value_format: "0.00\%"
    type: number
    sql: 1.00 * ${count_dpt_sla_breached}/nullif(${count_dpt_sla},0) * 100 ;;
    description: "Percentage of DPT(Department Processing Time) SLAs  that were breached over total DPT SLAs applied"
    drill_fields: [sla_detail*]
  }

  measure: count_tpt_sla {
    group_label: "OSHD SLAs"
    label: "Count TPT SLAs"
    hidden: yes
    type: count_distinct
    sql: case
            when ${sla_name} = 'Total Processing Time' then ${issue_id}
         end ;;
    description: "Count total TPT(Total Processing Time) SLAs"
    drill_fields: [sla_detail*]
  }

  measure: count_tpt_sla_breached {
    group_label: "OSHD SLAs"
    label: "Count TPT SLA Breached"
    type: count_distinct
    sql: case
            when ${is_sla_breached} = 'Yes' and ${sla_name} = 'Total Processing Time' then ${issue_id}
         end ;;
    description: "Count total TPT(Total Processing Time) SLAs that were breached"
    drill_fields: [sla_detail*]
  }

  measure: pct_tpt_sla_breached {
    group_label: "OSHD SLAs"
    label: "% TPT SLA Breached"
    value_format: "0.00\%"
    type: number
    sql: 1.00 * ${count_tpt_sla_breached}/nullif(${count_tpt_sla},0) * 100 ;;
    description: "Percentage of TPT(Total Processing Time) SLAs that were breached"
    drill_fields: [sla_detail*]
  }

  measure: avg_hs_sla_open {
    type: number
    value_format: "0.0"
    group_label: "SLA Elapsed Time in Business Hs"
    sql:SUM(${elapsed_time_business_hs_open})/count(distinct ${surrogate_key}) ;;
    description: "Average hours an SLA was open by each issue and SLA name"
    drill_fields: [sla_detail*]
  }

  measure: avg_hs_sla_open_by_instance {
    type: number
    value_format: "0.0"
    group_label: "SLA Elapsed Time in Business Hs"
    sql:SUM(${elapsed_time_business_hs_open})/count(*) ;;
    description: "Average hours an SLA was open by instance (each time the ticket is closed/reopened and a new SLA starts)"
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

  measure: p95_hs_sla_open {
    label: "P95 Hs SLA Open"
    group_label: "SLA Elapsed Time in Business Hs"
    type: percentile
    percentile: 95
    value_format: "0.0"
    sql: ${elapsed_time_business_hs_open} ;;
    description: "95 percentile of tickets in SLA hs Open."
    drill_fields: [sla_detail*]
  }

  measure: avg_minutes_sla_open {
    type: number
    value_format: "0.0"
    group_label: "SLA Elapsed Time in Business Hs"
    sql: (${avg_hs_sla_open} * 60) ;;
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
    description: "Average Time Between the SLA was Breached & the SLA was Resolved in Business Hs"
    drill_fields: [sla_detail*]
  }

  measure: median_hs_between_sla_breached_and_sla_resolved {
    type: number
    value_format: "0.0"
    label: "Median Time Between SLA Breached & SLA Resolved in Business Hs"
    group_label: "Time Between SLA Breached & SLA Resolved in Business Hs"
    sql: median(${elapsed_time_business_hs_open} - ${sla_goal_duration_hs}) ;;
    description: "Median Time Between the SLA was Breached & SLA was Resolved in Business Hs"
    drill_fields: [sla_detail*]
  }

  measure: max_hs_between_sla_breached_and_sla_resolved {
    type: max
    value_format: "0.0"
    label: "Max Time Between SLA Breached & SLA Resolved in Business Hs"
    group_label: "Time Between SLA Breached & SLA Resolved in Business Hs"
    sql: (${elapsed_time_business_hs_open} - ${sla_goal_duration_hs}) ;;
    description: "Max Time Between the SLA was Breached & the SLA was Resolved in Business Hs"
    drill_fields: [sla_detail*]
  }

  measure: average_hours_between_ticket_breached_and_following_status_update {
    group_label: "Status Update after Breach"
    label: "Average Hs between SLA Breached & Following Status Update"
    type: average
    sql: ${hours_between_ticket_breached_and_following_status_update} ;;
    value_format_name: duration_hours
    drill_fields: [sla_breach_detail*]
    description: "Total hs between the SLA was breached and the following status update took place."
  }

  measure: count_status_updated_after_breach_within_24hs {
    group_label: "Status Update after Breach"
    label: "Count SLAs with status Update after breach within 24hs"
    type: count_distinct
    sql: case
            when ${are_hours_between_ticket_breached_and_following_status_update_less_24} = 'Yes' then ${issue_id}
         end ;;
    filters: [are_hours_between_ticket_breached_and_following_status_update_less_24: "Yes"]
    drill_fields: [sla_breach_detail*]
    description: "Count SLAs that had an status Update in the following 24hs after a breach took place"
  }

  measure: pct_status_updated_after_breach_within_24hs {
    group_label: "Status Update after Breach"
    label: "% SLAs with status Update after breach within 24hs"
    type: number
    sql: 1.00 * ${count_status_updated_after_breach_within_24hs}/nullif(${count},0) ;;
    drill_fields: [sla_breach_detail*]
    value_format_name: percent_1
    description: "Percentage SLAs that had an status Update in the following 24hs after a breach took place over total"
  }

  measure: average_hours_between_ticket_breached_and_following_comment {
    group_label: "Comment after Breach"
    label: "Average Hs between Ticket Breached & Following Comment"
    type: average
    sql: ${hours_between_ticket_breached_and_following_comment} ;;
    value_format_name: duration_hours
    drill_fields: [sla_breach_detail*]
    description: "Total hs between an SLA was breached and the following Comment took place."
  }

  measure: count_comment_after_breach_within_24hs {
    group_label: "Comment after Breach"
    label: "Count SLAs with Comment after breach within 24hs"
    type: count_distinct
    sql: case
            when ${are_hours_between_ticket_breached_and_following_comment_less_24} = 'Yes' then ${issue_id}
         end ;;
    filters: [are_hours_between_ticket_breached_and_following_comment_less_24: "Yes"]
    drill_fields: [sla_breach_detail*]
    description: "Count SLAs that had a Comment in the following 24hs after the breach took place"
  }

  measure: pct_comment_after_breach_within_24hs {
    group_label: "Comment after Breach"
    label: "% SLAs with Comment after breach within 24hs"
    type: number
    sql: 1.00 * ${count_comment_after_breach_within_24hs}/nullif(${count},0) ;;
    drill_fields: [sla_breach_detail*]
    value_format_name: percent_1
    description: "Percentage SLAs that had a Comment in the following 24hs after the breach took place over total"
  }

#}


}
