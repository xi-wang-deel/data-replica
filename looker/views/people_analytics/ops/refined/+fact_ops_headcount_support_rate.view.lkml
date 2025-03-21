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

  measure: total_support_cases {
    label: "0 - Support Cases Total"
    group_label: "2 - Support"
    type: average
    sql: ${support_cases} ;;
    description: "Total number of support cases solved by this department in this month. This is not reliable for any granularity higher than department x month."
  }

  measure: total_email_support_cases {
    label: "1 - Support Cases Email Total"
    group_label: "2 - Support"
    type: average
    sql: ${email_support_cases} ;;
    description: "Total number of support cases started in email in this month. This is not reliable for any granularity higher than department x month."
  }

  measure: total_chat_support_cases {
    label: "1 - Support Cases Chat Total"
    group_label: "2 - Support"
    type: average
    sql: ${native_messaging_support_cases} ;;
    description: "Total number of support cases started in chat in this month. This is not reliable for any granularity higher than department x month."
  }

  measure: total_voice_support_cases {
    label: "1 - Support Cases Voice Total"
    group_label: "2 - Support"
    type: average
    sql: ${voice_support_cases} ;;
    description: "Total number of support cases started in voice in this month. This is not reliable for any granularity higher than department x month."
  }

  measure: total_slack_support_cases {
    label: "1 - Support Cases Slack Total"
    group_label: "2 - Support"
    type: average
    sql: ${slack_support_cases} ;;
    description: "Total number of support cases started in Slack in this month. This is not reliable for any granularity higher than department x month."
  }

measure: cost_per_ticket {
  label: "Cost Per Ticket"
  group_label: "3 - Efficiency"
  type: number
  sql: SUM(${worker_cost_usd}) / NULLIF(SUM(${support_cases}), 0) ;;
  description: "Average cost per support ticket."
  drill_fields: [details*]
  value_format: "#,##0.00"
}

  measure: chats_per_head {
    label: " 0 - Cases Per HC"
    group_label: "3 - Efficiency"
    type: number
    sql: SUM(${support_cases}) / NULLIF(SUM(${headcount}), 0) ;;
    description: "Number of support cases resolved per headcount."
    drill_fields: [details*]
    value_format: "#,##0.00"
  }

  measure: sma_28_chats_per_head {
    label: "0 - SMA-28 Cases Per HC"
    group_label: "3 - Efficiency"
    type: number
    sql: AVG(SUM(${support_cases}) / NULLIF(SUM(${headcount}), 0))
      OVER (ORDER BY ${month_month} ROWS BETWEEN 27 PRECEDING AND CURRENT ROW) ;;
    description: "28-day moving average of cases resolved per head."
    drill_fields: [details*]
    value_format: "#,##0.00"
  }

  measure: sma_7_chats_per_head {
    label: "0 - SMA-7 Cases Per HC"
    group_label: "3 - Efficiency"
    type: number
    sql: AVG(SUM(${support_cases}) / NULLIF(SUM(${headcount}), 0))
      OVER (ORDER BY ${month_month} ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) ;;
    description: "7-day moving average of cases resolved per head."
    drill_fields: [details*]
    value_format: "#,##0.00"
  }


  measure: email_cases_per_head {
    label: "1 - Email Cases Per HC"
    group_label: "3 - Efficiency"
    type: number
    sql: SUM(${email_support_cases}) / NULLIF(SUM(${headcount}), 0) ;;
    description: "Number of email support cases resolved per headcount."
    drill_fields: [details*]
    value_format: "#,##0.00"
  }

  measure: chat_cases_per_head {
    label: "1 - Chat Cases Per HC"
    group_label: "3 - Efficiency"
    type: number
    sql: SUM(${native_messaging_support_cases}) / NULLIF(SUM(${headcount}), 0) ;;
    description: "Number of chat support cases resolved per headcount."
    drill_fields: [details*]
    value_format: "#,##0.00"
  }

  measure: voice_cases_per_head {
    label: "1 - Voice Cases Per HC"
    group_label: "3 - Efficiency"
    type: number
    sql: SUM(${voice_support_cases}) / NULLIF(SUM(${headcount}), 0) ;;
    description: "Number of voice support cases resolved per headcount."
    drill_fields: [details*]
    value_format: "#,##0.00"
  }

  measure: slack_cases_per_head {
    label: "1 - Slack Cases Per HC"
    group_label: "3 - Efficiency"
    type: number
    sql: SUM(${slack_support_cases}) / NULLIF(SUM(${headcount}), 0) ;;
    description: "Number of Slack support cases resolved per headcount."
    drill_fields: [details*]
    value_format: "#,##0.00"
  }


#}


 }
