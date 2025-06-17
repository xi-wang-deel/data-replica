view: fact_ops_workbench_task_jira_issues {
  sql_table_name:
   -- if dev -- dev_analytics.ops_workbench.fact_ops_workbench_task_jira_issues
   -- if prod -- analytics.ops_workbench.fact_ops_workbench_task_jira_issues
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LUIZ_BRITO' ;;
## Created date:06/13/25;;
## Updated date:06/13/25;;
## Description:'Table with data from jira issues that are associated to Workbench tasks';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "The primary key of the table, uniquely identifying each row."
  }

  dimension: task_id {
    type: string
    sql: ${TABLE}.task_id ;;
    description: "ID of the Ops Workbench task."
  }

  dimension: jira_issue_id {
    type: string
    sql: ${TABLE}.jira_issue_id ;;
    description: "Internal JIRA issue ID."
  }

  dimension: assignee_id {
    type: string
    sql: ${TABLE}.assignee_id ;;
    description: "ID of the assignee user."
  }

  dimension: jira_issue_key {
    type: string
    sql: ${TABLE}.jira_issue_key ;;
    description: "External JIRA issue key."
  }

  dimension: jira_issue_name {
    type: string
    sql: ${TABLE}.jira_issue_name ;;
    description: "Name of the JIRA issue."
  }

  dimension: jira_issue_status {
    type: string
    sql: ${TABLE}.jira_issue_status ;;
    description: "Status of the JIRA issue."
  }

  dimension: jira_issue_status_category {
    type: string
    sql: ${TABLE}.jira_issue_status_category ;;
    description: "Status category of the JIRA issue e.g. `to do`, `in progress` or `done`."
  }

  dimension: is_following_jira_updates {
    type: yesno
    sql: ${TABLE}.is_following_jira_updates ;;
    description: "Indicates whether the task is tracking updates from the linked JIRA issue."
  }

  dimension_group: jira_issue_created_at {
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
    sql: ${TABLE}.jira_issue_created_at ;;
    description: "Timestamp from when the task configuration was created."
  }

  dimension_group: jira_issue_updated_at {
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
    sql: ${TABLE}.jira_issue_updated_at ;;
    description: "Timestamp from the last time the task configuration was updated."
  }

  dimension_group: linked_ticket_updated_at {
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
    sql: ${TABLE}.linked_ticket_updated_at ;;
    description: "Timestamp when the linked jira ticket was updated."
  }

  dimension: jira_issue_comments {
    type: string
    sql: ${TABLE}.jira_issue_comments ;;
    description: "Array of comments for the JIRA issue."
  }

#}

#}

#################
#--- MEASURES---#
#################

#{
  measure: count_tasks_linked_jira {
    type: count
    description: "The number of tasks linked to a jira ticket"
    value_format_name: decimal_0
  }
}
#}
