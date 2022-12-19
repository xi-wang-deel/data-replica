view: fact_jira_issue_links {
  sql_table_name: "DBT_JIRA"."FACT_JIRA_ISSUE_LINKS"
    ;;

  dimension: issue_id {
    type: number
    sql: ${TABLE}."ISSUE_ID" ;;
  }

  dimension: related_issue_id {
    type: number
    sql: ${TABLE}."RELATED_ISSUE_ID" ;;
  }

  dimension: related_issue_key {
    type: string
    sql: ${TABLE}."RELATED_ISSUE_KEY" ;;
  }

  dimension: related_issue_project_key {
    type: string
    sql: ${TABLE}."RELATED_ISSUE_PROJECT_KEY" ;;
  }

  dimension: related_issue_summary {
    type: string
    sql: ${TABLE}."RELATED_ISSUE_SUMMARY" ;;
  }

  dimension: relationship {
    type: string
    sql: ${TABLE}."RELATIONSHIP" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
