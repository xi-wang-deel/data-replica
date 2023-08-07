view: fact_jira_issue_links {
  sql_table_name: "DBT_JIRA"."FACT_JIRA_ISSUE_LINKS"
    ;;

  dimension: issue_id {
    type: number
    sql: ${TABLE}."ISSUE_ID" ;;
    description: "Primary Key: JIRA identifier"
  }

  dimension: related_issue_id {
    type: number
    sql: ${TABLE}."RELATED_ISSUE_ID" ;;
    description: "ID of the Issue that's related to the primary Issue"
  }

  dimension: related_issue_key {
    type: string
    html: <a href="http://letsdeel.atlassian.net/browse/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}."RELATED_ISSUE_KEY" ;;
    description: "Key of the related issue, as displayed in JIRA interface"
  }

  dimension: related_issue_project_key {
    type: string
    sql: ${TABLE}."RELATED_ISSUE_PROJECT_KEY" ;;
    description: "Project Key of the related issue, as displayed in JIRA interface"
  }

  dimension: related_issue_summary {
    type: string
    sql: ${TABLE}."RELATED_ISSUE_SUMMARY" ;;
    description: "Summary of the related issue, as displayed in JIRA interface"
  }

  dimension: relationship {
    type: string
    sql: ${TABLE}."RELATIONSHIP" ;;
    description: "Relationship between the primary issue and the related issue"
  }

  measure: count {
    type: count
    drill_fields: []
    description: "Count Aggregation - Counts each row in a group"
  }
}
