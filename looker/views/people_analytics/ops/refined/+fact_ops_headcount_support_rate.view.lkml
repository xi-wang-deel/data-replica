include: "../base/fact_ops_headcount_support_rate.view.lkml"


view: +fact_ops_headcount_support_rate {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HANNAH_WEBB' ;;
## Created date:02/28/25;;
## Updated date:02/28/25;;
## Description:'Extends Base View'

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
    fields: [month_month, department, headcount, worker_cost_usd, support_cases, email_support_cases, native_messaging_support_cases, voice_support_cases, slack_support_cases]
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
    value_format: "#,##0.00"
  }

  measure: cost_per_task {
    label: "Cost Per Admin Task"
    group_label: "4 - Efficiency"
    type: number
    sql: ${total_worker_cost} / NULLIF(${total_admin_tasks}, 0) ;;
    description: "Average cost per support ticket."
    drill_fields: [details*]
    value_format: "#,##0.00"
  }

  measure: avg_cost_per_headcount {
    label: "Cost Per HC"
    group_label: "4 - Department"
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

  measure: tasks_per_head {
    label: " 0 - Admin Tasks Per HC"
    group_label: "4 - Efficiency"
    type: number
    sql: ${total_admin_tasks} / NULLIF(${total_headcount}, 0) ;;
    description: "Number of support cases resolved per headcount."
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
