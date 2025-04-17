include: "../base/fact_ops_workload_tasks.view.lkml"
view: +fact_ops_workload_tasks {
##################
#---VIEW ADMIN---#
##################

## Owner: Analyst Name
## Created date: yyyy-mm-dd
## Updated date: yyyy-mm-dd
## Description: What is the purpose of this view?


##################
#---PARAMETERS---#
##################

#{ -- this enables to expand/collapse the code inside
#}

############
#---SETS---#
############

#{
  set: task_details {
    fields: [
      task_id,
      tool,
      task_type,
      task_subtype,
      started_at_time,
      completed_at_time
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  dimension: duration_days {
    group_label: "Duration"
    group_item_label: "Days"
    type: number
    sql: ${duration_hours}/24 ;;
    description: "Time taken for the task to be completed in days. This isn't necessarily the time between created and completed as it may have been paused."
    value_format_name: decimal_0
  }
#}

#################
#--- MEASURES ---#
#################

#{
  measure: count_tasks {
    group_label: "Count"
    group_item_label: "All Tasks"
    sql: ${unique_key} ;;
    type: count_distinct
    description: "Count number of distinct tasks across all tools"
    drill_fields: [task_details*]
  }

  measure: count_admin_tasks {
    group_label: "Count"
    group_item_label: "Admin Tasks"
    sql: ${unique_key} ;;
    filters: [tool: "admin"]
    type: count_distinct
    description: "Count number of distinct tasks on admin"
    drill_fields: [task_details*]
  }

  measure: count_zendesk_tasks {
    group_label: "Count"
    group_item_label: "Zendesk Tasks"
    sql: ${unique_key} ;;
    filters: [tool: "zendesk"]
    type: count_distinct
    description: "Count number of distinct tasks across on Zendesk"
    drill_fields: [task_details*]
  }

  measure: count_jira_tasks {
    group_label: "Count"
    group_item_label: "Jira Tasks"
    sql: ${unique_key} ;;
    filters: [tool: "jira"]
    type: count_distinct
    description: "Count number of distinct tasks across Jira"
    drill_fields: [task_details*]
  }

  measure: count_workbench_tasks {
    group_label: "Count"
    group_item_label: "Workbench Tasks"
    sql: ${unique_key} ;;
    filters: [tool: "workbench"]
    type: count_distinct
    description: "Count number of distinct tasks across Workbench"
    drill_fields: [task_details*]
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
