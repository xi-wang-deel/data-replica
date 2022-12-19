include: "/looker/views/dbt_jira/base/fact_jira_issue_links.view.lkml"
view: +fact_jira_issue_links {

  measure: count_related_issues {
    type: count_distinct
    sql: ${related_issue_id} ;;
    description: "distinct count of related issues"

  }

}
