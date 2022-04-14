view: dim_jira_status_aggregations {
  sql_table_name: "DBT_JIRA"."DIM_JIRA_STATUS_AGGREGATION"
  ;;


  dimension: id {
    type: number
    primary_key: yes
    sql: ${TABLE}."ISSUE_ID" ;;
  }


  dimension: total_days_in_backlog {
    type: number
    value_format: "0.0"
    sql: ${TABLE}."TOTAL_DAYS_IN_BACKLOG" ;;
  }

  dimension: total_days_in_pending {
    type: number
    value_format: "0.0"
    sql: ${TABLE}."TOTAL_DAYS_IN_PENDING" ;;
  }

  dimension: total_days_in_progress {
    type: number
    value_format: "0.0"
    sql: ${TABLE}."TOTAL_DAYS_IN_PROGRESS" ;;
  }

  dimension: overall_duration {
    type: number
    value_format: "0.0"
    sql: ${TABLE}."OVERALL_DURATION" ;;
  }

  set: issue_detail {
    fields: [fact_jira_issues.jira_issue_link, fact_jira_issues.created_day_date, fact_jira_issues.status_name,fact_jira_issues.status_category, fact_jira_issues.priority, fact_jira_issues.assignee, fact_jira_issues.issue_summary ]
  }

}
