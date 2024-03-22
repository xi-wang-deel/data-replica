view: dim_jira_issue_labels {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_jira.dim_jira_issues_labels
    -- if prod -- analytics.dbt_jira.dim_jira_issues_labels
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:11/30/23;;
## Updated date:11/30/23;;
## Description:' The "Dim Jira Issues labels" table is like a neat list that keeps track of labels assigned to different tasks or issues in Jira. Imagine it as a table where each row represents a specific label attached to a Jira issue. This helps you see, at a glance, how many times a particular label has been used across all your tasks. In simpler terms, it's a way to organize and count labels to understand which issues or tasks are associated with certain keywords or themes. This makes it easy to measure the performance or progress of specific topics or tasks by looking at the number of times their corresponding labels appear in the table. It's like a quick summary to see what's going on with different aspects of your Jira issues. Labels in Jira are tags or keywords that you can add to issues to show whether they possess certain characteristics.';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [issue_id, label_value
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: issue_id {
    type: number
    sql: ${TABLE}.issue_id ;;
    description: "Is the Database Unique Identifier for each JIRA Issue."
  }

  dimension: label_value {
    type: string
    sql: ${TABLE}.label_value ;;
    description: "Records each Label added to the 'Label' field in each JIRA Issue"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
    description: "Count Aggregation - Counts each row in a group"
  }

########################
#----CUSTOM MEASURES----#
########################


  measure: count_distinct_labels {
    type: count_distinct
    sql: ${label_value} ;;
    description: "Distinct count of labels of the selected issue(s)"
  }

#}

}
