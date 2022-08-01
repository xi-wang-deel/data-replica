view: dim_jira_slack_sd_escalated {
    sql_table_name: "DBT_JIRA"."DIM_JIRA_SLACK_SD_ESCALATED"

      ;;

  dimension_group: escalated{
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
    sql: ${TABLE}."ESCALATED_AT" ;;
  }

  dimension: issue_key {
    type: string
    sql: ${TABLE}."JIRA_ISSUE_KEY"  ;;
    description: "Project Key & Ticket ID number in Jira"
  }

#############   MEASURES ##########

  measure: count {
    type: count
    drill_fields: [issue_detail*]
  }

  set: issue_detail {
    fields: [fact_jira_issues.jira_issue_link, fact_jira_issues.issue_summary, fact_jira_issues.OPS_SD_SubCategory, fact_jira_issues.issue_type, fact_jira_issues.status_name, fact_jira_issues.status_category, fact_jira_issues.priority, fact_jira_issues.issue_category, fact_jira_issues.team_handling, fact_jira_issues.assignee, fact_jira_issues.project_name, fact_jira_issues.created_day_time, escalated_time]
  }
}
