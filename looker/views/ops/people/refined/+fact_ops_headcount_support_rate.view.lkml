include: "../base/fact_ops_headcount_support_rate.view.lkml"


view: +fact_ops_headcount_support_rate {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HANNAH_WEBB' ;;
## Created date:02/28/25;;
## Updated date:02/28/25;;
## Description:'Extends Base View '

#}

#####################
#---PARAMETERS---#
#####################

#{

#}

##################
#---SETS---#
##################

#{

  set: details {
    fields: [month_month, department, headcount, worker_cost_usd, support_cases, workbench_tasks, slack_tasks, admin_tasks, zendesk_tasks, jira_tasks]
  }

#}


##################
#---DIMENSIONS---#
##################
#{


#}

##################
#---MEASURES---#
##################


#{

  measure: total_headcount {
    label: "Total Headcount"
    group_label: "1 - Department"
    type: sum
    sql: ${headcount} ;;
    description: "Total headcount."
    drill_fields: [details*]
  }

  measure: total_new_starters {
    label: "Total New Starters"
    group_label: "1 - Department"
    type: sum
    sql: ${new_starters} ;;
    description: "Total new starters."
    drill_fields: [details*]
  }

  measure: total_terminated_workers {
    label: "Total Terminated Workers"
    group_label: "1 - Department"
    type: sum
    sql: ${terminated_workers} ;;
    description: "Total terminated workers."
    drill_fields: [details*]
  }

  measure: total_worker_cost {
    label: "Total Worker Cost (USD)"
    group_label: "1 - Department"
    type: sum
    sql: ${worker_cost_usd} ;;
    description: "Total worker cost in USD."
    drill_fields: [details*]
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: total_ai_cost {
    label: "Total AI Cost (USD)"
    group_label: "1 - Department"
    type: sum
    sql: ${ai_cost_usd} ;;
    description: "Total cost of AI for support cases in this department in this month"
    drill_fields: [details*]
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: total_cost {
    label: "Total Cost (USD)"
    group_label: "1 - Department"
    type: sum
    sql: ${total_cost_usd} ;;
    description: "Total cost of AI and workers for support cases in this department in this month"
    drill_fields: [details*]
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: total_support_cases {
    label: "0 - Support Cases Total"
    group_label: "2 - Support"
    type: sum
    sql: ${support_cases} ;;
    description: "Total number of support cases solved by this department in this month. This is not reliable for any granularity higher than department x month."
    value_format_name: decimal_0
  }

  measure: total_admin_tasks {
    label: "0 - Admin Tasks Total"
    group_label: "3 - Workload"
    type: sum
    sql: ${admin_tasks} ;;
    description: "Total number of admin tasks solved by this department in this month. This is not reliable for any granularity higher than department x month."
    value_format_name: decimal_0
  }

  measure: total_prm_portal_tasks {
    label: "0 - PRM Portal Tasks Total"
    group_label: "3 - Workload"
    type: sum
    sql: ${prm_portal_tasks} ;;
    description: "Total number of PRM portal tasks solved by this department in this month. This is not reliable for any granularity higher than department x month."
    value_format_name: decimal_0
  }

  measure: total_zendesk_tasks {
    label: "0 - Zendesk Tasks Total"
    group_label: "3 - Workload"
    type: sum
    sql: ${zendesk_tasks} ;;
    description: "Total number of zendesk tasks solved by this department in this month. This is not reliable for any granularity higher than department x month."
    value_format_name: decimal_0
  }

  measure: total_jira_tasks {
    label: "0 - Jira Tasks Total"
    group_label: "3 - Workload"
    type: sum
    sql: ${jira_tasks} ;;
    description: "Total number of jira tasks solved by this department in this month. This is not reliable for any granularity higher than department x month."
    value_format_name: decimal_0
  }

  measure: total_workbench_tasks {
    label: "0 - Workbench Tasks Total"
    group_label: "3 - Workload"
    type: sum
    sql: ${workbench_tasks} ;;
    description: "Total number of workbench tasks solved by this department in this month. This is not reliable for any granularity higher than department x month."
    value_format_name: decimal_0
  }

  measure: total_slack_tasks {
    label: "0 - Slack Tasks Total"
    group_label: "3 - Workload"
    type: sum
    sql: ${slack_tasks} ;;
    description: "Total number of slack tasks solved by this department in this month. This is not reliable for any granularity higher than department x month."
    value_format_name: decimal_0
  }

  measure: total_tasks {
    label: "0 - All Tasks Total"
    group_label: "3 - Workload"
    type: sum
    sql: ${tasks} ;;
    description: "Total number of all tasks solved by this department in this month. This is not reliable for any granularity higher than department x month."
    value_format_name: decimal_0
  }

  measure: total_email_support_cases {
    label: "1 - Support Cases Email Total"
    group_label: "2 - Support"
    type: sum
    sql: ${email_support_cases} ;;
    description: "Total number of support cases started in email in this month. This is not reliable for any granularity higher than department x month."
    value_format_name: decimal_0
  }

  measure: total_chat_support_cases {
    label: "1 - Support Cases Chat Total"
    group_label: "2 - Support"
    type: sum
    sql: ${native_messaging_support_cases} ;;
    description: "Total number of support cases started in chat in this month. This is not reliable for any granularity higher than department x month."
    value_format_name: decimal_0
  }

  measure: total_voice_support_cases {
    label: "1 - Support Cases Voice Total"
    group_label: "2 - Support"
    type: sum
    sql: ${voice_support_cases} ;;
    description: "Total number of support cases started in voice in this month. This is not reliable for any granularity higher than department x month."
    value_format_name: decimal_0
  }

  measure: total_slack_support_cases {
    label: "1 - Support Cases Slack Total"
    group_label: "2 - Support"
    type: sum
    sql: ${slack_support_cases} ;;
    description: "Total number of support cases started in Slack in this month. This is not reliable for any granularity higher than department x month."
    value_format_name: decimal_0
  }

  measure: cost_per_ticket {
    label: "Cost Per Support Ticket"
    group_label: "4 - Efficiency"
    type: number
    sql: ${total_cost} / NULLIF(${total_support_cases}, 0) ;;
    description: "Average cost per support ticket."
    drill_fields: [details*]
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: cost_per_admin_task {
    label: "Cost Per Admin Task"
    group_label: "4 - Efficiency"
    type: number
    sql: ${total_worker_cost} / NULLIF(${total_admin_tasks}, 0) ;;
    description: "Average cost per admin task."
    drill_fields: [details*]
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: cost_per_prm_portal_task {
    label: "Cost Per PRM Portal Task"
    group_label: "4 - Efficiency"
    type: number
    sql: ${total_worker_cost} / NULLIF(${total_prm_portal_tasks}, 0) ;;
    description: "Average cost per PRM Portal task."
    drill_fields: [details*]
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: cost_per_zendesk_task {
    label: "Cost Per Zendesk Task"
    group_label: "4 - Efficiency"
    type: number
    sql: ${total_worker_cost} / NULLIF(${total_zendesk_tasks}, 0) ;;
    description: "Average cost per zendesk support ticket."
    drill_fields: [details*]
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: cost_per_jira_task {
    label: "Cost Per Jira Task"
    group_label: "4 - Efficiency"
    type: number
    sql: ${total_worker_cost} / NULLIF(${total_jira_tasks}, 0) ;;
    description: "Average cost per jira issue."
    drill_fields: [details*]
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: cost_per_workbench_task {
    label: "Cost Per Workbench Task"
    group_label: "4 - Efficiency"
    type: number
    sql: ${total_worker_cost} / NULLIF(${total_workbench_tasks}, 0) ;;
    description: "Average cost per support ticket."
    drill_fields: [details*]
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: cost_per_slack_task {
    label: "Cost Per Slack Task"
    group_label: "4 - Efficiency"
    type: number
    sql: ${total_worker_cost} / NULLIF(${total_slack_tasks}, 0) ;;
    description: "Average cost per support ticket."
    drill_fields: [details*]
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: cost_per_task {
    label: "Cost Per Task"
    group_label: "4 - Efficiency"
    type: number
    sql: ${total_worker_cost} / NULLIF(${total_tasks}, 0) ;;
    description: "Average cost per support ticket."
    drill_fields: [details*]
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: avg_cost_per_headcount {
    label: "Cost Per HC"
    group_label: "1 - Department"
    type: number
    sql: ${total_worker_cost} / NULLIF(${total_headcount}, 0) ;;
    description: "Average cost per headcount"
    drill_fields: [details*]
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: chats_per_head {
    label: " 0 - Support Cases Per HC"
    group_label: "4 - Efficiency"
    type: number
    sql: ${total_support_cases} / NULLIF(${total_headcount}, 0) ;;
    description: "Number of support cases resolved per headcount."
    drill_fields: [details*]
    value_format: "#,##0.00"
  }

  measure: admin_tasks_per_head {
    label: " 0 - Admin Tasks Per HC"
    group_label: "4 - Efficiency"
    type: number
    sql: ${total_admin_tasks} / NULLIF(${total_headcount}, 0) ;;
    description: "Number of admin tasks resolved per headcount."
    drill_fields: [details*]
    value_format: "#,##0.00"
  }

  measure: prm_portal_tasks_per_head {
    label: " 0 - PRM Portal Tasks Per HC"
    group_label: "4 - Efficiency"
    type: number
    sql: ${total_prm_portal_tasks} / NULLIF(${total_headcount}, 0) ;;
    description: "Number of PRM Portal tasks resolved per headcount."
    drill_fields: [details*]
    value_format: "#,##0.00"
  }

  measure: zendesk_tasks_per_head {
    label: " 0 - Zendesk Tasks Per HC"
    group_label: "4 - Efficiency"
    type: number
    sql: ${total_zendesk_tasks} / NULLIF(${total_headcount}, 0) ;;
    description: "Number of zendesk tasks resolved per headcount."
    drill_fields: [details*]
    value_format: "#,##0.00"
  }

  measure: jira_tasks_per_head {
    label: " 0 - Jira Tasks Per HC"
    group_label: "4 - Efficiency"
    type: number
    sql: ${total_jira_tasks} / NULLIF(${total_headcount}, 0) ;;
    description: "Number of jira tasks resolved per headcount."
    drill_fields: [details*]
    value_format: "#,##0.00"
  }

  measure: workbench_tasks_per_head {
    label: " 0 - Workbench Tasks Per HC"
    group_label: "4 - Efficiency"
    type: number
    sql: ${total_workbench_tasks} / NULLIF(${total_headcount}, 0) ;;
    description: "Number of workbench tasks resolved per headcount."
    drill_fields: [details*]
    value_format: "#,##0.00"
  }

  measure: slack_tasks_per_head {
    label: " 0 - Slack Tasks Per HC"
    group_label: "4 - Efficiency"
    type: number
    sql: ${total_slack_tasks} / NULLIF(${total_headcount}, 0) ;;
    description: "Number of slack tasks resolved per headcount."
    drill_fields: [details*]
    value_format: "#,##0.00"
  }

  measure: tasks_per_head {
    label: " 0 - Tasks Per HC"
    group_label: "4 - Efficiency"
    type: number
    sql: ${total_tasks} / NULLIF(${total_headcount}, 0) ;;
    description: "Number of tasks resolved per headcount."
    drill_fields: [details*]
    value_format: "#,##0.00"
  }

  measure: email_cases_per_head {
    label: "1 - Email Cases Per HC"
    group_label: "4 - Efficiency"
    type: number
    sql: ${total_email_support_cases} / NULLIF(${total_headcount}, 0) ;;
    description: "Number of email support cases resolved per headcount."
    drill_fields: [details*]
    value_format: "#,##0.00"
  }

  measure: chat_cases_per_head {
    label: "1 - Chat Cases Per HC"
    group_label: "4 - Efficiency"
    type: number
    sql: ${total_chat_support_cases} / NULLIF(${total_headcount}, 0) ;;
    description: "Number of chat support cases resolved per headcount."
    drill_fields: [details*]
    value_format: "#,##0.00"
  }

  measure: voice_cases_per_head {
    label: "1 - Voice Cases Per HC"
    group_label: "4 - Efficiency"
    type: number
    sql: ${total_voice_support_cases} / NULLIF(${total_headcount}, 0) ;;
    description: "Number of voice support cases resolved per headcount."
    drill_fields: [details*]
    value_format: "#,##0.00"
  }

  measure: slack_cases_per_head {
    label: "1 - Slack Cases Per HC"
    group_label: "4 - Efficiency"
    type: number
    sql: ${total_slack_support_cases} / NULLIF(${total_headcount}, 0) ;;
    description: "Number of Slack support cases resolved per headcount."
    drill_fields: [details*]
    value_format: "#,##0.00"
  }


#}


}
