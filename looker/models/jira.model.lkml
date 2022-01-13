connection: "snowflake_analytics"

include: "../views/DBT_JIRA/*.view.lkml"                # include all views in the views/ folder in this project
include: "../views/DBT/*.view.lkml"

                                              # include all views in the views/ folder in this project




explore: product_roadmap_labels {}

explore: fact_jira_issues {
  join: fact_jira_sprints_history {
    from: fact_jira_sprints_history
    type: left_outer
    sql_on: ${fact_jira_issues.id} = ${fact_jira_sprints_history.issue_id} ;;
    relationship: one_to_many
  }

  join: dim_jira_boards {
    from: dim_jira_boards
    type: left_outer
    sql_on: ${fact_jira_issues.id} = ${dim_jira_boards.issue_id} ;;
    relationship: one_to_many
  }

  join: jira_slas {
    from: fact_jira_slas
    type: left_outer
    sql_on: ${fact_jira_issues.id} = ${jira_slas.issue_id} ;;
    relationship: one_to_many
    }



}

explore: dim_jira_bugs {
  join: fact_jira_issues {
    from: fact_jira_issues
    type: left_outer
    sql_on: ${dim_jira_bugs.id} = ${fact_jira_issues.id} ;;
    relationship: many_to_one
  }

  join: jira_slas {
    from: fact_jira_slas
    type: left_outer
    sql_on: ${fact_jira_issues.id} = ${jira_slas.issue_id} ;;
    relationship: one_to_many
  }
}


explore: fact_jira_sprints_history {
  join: fact_jira_issues {
    from: fact_jira_issues
    type: left_outer
    sql_on:  ${fact_jira_sprints_history.issue_id} = ${fact_jira_issues.id} ;;
    relationship: many_to_many
  }

  join: jira_slas {
    from: fact_jira_slas
    type: left_outer
    sql_on: ${fact_jira_issues.id} = ${jira_slas.issue_id} ;;
    relationship: one_to_many
  }
}
