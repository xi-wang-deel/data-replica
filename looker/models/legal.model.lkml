connection: "snowflake_analytics"

include: "../views/DBT_JIRA/*.view.lkml"                # include all views in the views/ folder in this project
include: "../views/DBT/*.view.lkml"

# include all views in the views/ folder in this project

explore: fact_jira_issues {
  label: "Legal Jira"
  join: dim_jira_status_aggregations {
    from: dim_jira_status_aggregations
    type: left_outer
    sql_on: ${fact_jira_issues.id} = ${dim_jira_status_aggregations.id} ;;
    relationship: one_to_one
  }

  join: jira_slas {
    from: fact_jira_slas
    type: left_outer
    sql_on: ${fact_jira_issues.id} = ${jira_slas.issue_id} ;;
    relationship: one_to_many
  }
}
