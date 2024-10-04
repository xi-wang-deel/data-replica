include: "/looker/views/dbt_ops/base/fact_ops_agent_activity_daily.view.lkml"
view: +fact_ops_agent_activity_daily {

##################
#---VIEW ADMIN---#
##################

## Owner: Hannah Webb
## Created date: 2024-08-29
## Updated date: 2024-08-29
## Description: Model to aggregate core Operations agent activity on an agent x daily level.This bring metrics from Jira and Zendesk together


##################
#---PARAMETERS---#
##################

#{
#}

############
#---SETS---#
############

#{
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
#}

#################
#--- MEASURES ---#
#################

#{
  measure: sum_zd_handlings {
    type: sum
    sql: ${zd_handlings} ;;
    description: "Number of times the agent handled Zendesk tickets"
    group_label: "ZD Actions"
  }

  measure: sum_zd_tickets_assigned {
    type: sum
    sql: ${zd_tickets_assigned} ;;
    description: "Number of tickets the agent has been assigned to"
    group_label: "ZD Actions"
  }

  measure: sum_zd_tickets_solved {
    type: sum
    sql: ${zd_tickets_solved} ;;
    description: "Number of tickets solved by the agent (and not reopened again)"
    group_label: "ZD Actions"
  }

  measure: sum_zd_tickets_with_csat {
    type: sum
    sql: ${zd_tickets_with_csat} ;;
    description: "Number of tickets with CSAT evaluations"
    group_label: "ZD CSAT"
  }

  measure: sum_zd_tickets_with_positive_csat {
    type: sum
    sql: ${zd_tickets_with_positive_csat} ;;
    description: "Number of tickets with positive CSAT evaluations"
    group_label: "ZD CSAT"
  }

  measure: sum_zd_tickets_with_neutral_csat {
    type: sum
    sql: ${zd_tickets_with_neutral_csat} ;;
    description: "Number of tickets with neutral CSAT evaluations"
    group_label: "ZD CSAT"
  }

  measure: sum_zd_tickets_with_negative_csat {
    type: sum
    sql: ${zd_tickets_with_negative_csat} ;;
    description: "Number of tickets with negative CSAT evaluations"
    group_label: "ZD CSAT"
  }

  measure: sum_zd_tickets_with_qa {
    type: sum
    sql: ${zd_tickets_with_qa} ;;
    description: "Number of Zendesk tickets with QA evaluations"
    group_label: "ZD QA"
  }

  measure: sum_zd_tickets_with_passed_qa {
    type: sum
    sql: ${zd_tickets_with_passed_qa} ;;
    description: "Number of Zendesk tickets with QA evaluations that passed"
    group_label: "ZD QA"
  }

  measure: sum_zd_csat_total {
    type: sum
    hidden: yes
    sql: ${zd_csat_total} ;;
    description: "Total of CSAT score for this agent"
    group_label: "ZD CSAT"
  }

  measure: sum_zd_qa_score_total {
    type: sum
    sql: ${zd_qa_score_total} ;;
    hidden: yes
    description: "Total of QA scores for this agent"
    group_label: "ZD QA"
  }

  measure: avg_zd_csat_score {
    type: number
    sql: ${sum_zd_csat_total}/nullif(${sum_zd_tickets_with_csat}, 0) ;;
    description: "Average Zendesk CSAT score"
    group_label: "ZD CSAT"
  }

  measure: avg_zd_qa_score {
    type: number
    sql: ${sum_zd_qa_score_total}/nullif(${sum_zd_tickets_with_qa}, 0) ;;
    description: "Average Zendesk QA score"
    group_label: "ZD QA"
  }

  measure: sum_zd_frt_breaches {
    group_label: "ZD SLA Breaches"
    type: sum
    sql: ${zd_frt_breaches} ;;
    description: "Number of FRT breaches by the agent"
  }

  measure: sum_zd_nrt_breaches {
    group_label: "ZD SLA Breaches"
    type: sum
    sql: ${zd_nrt_breaches} ;;
    description: "Number of NRT breaches by the agent"
  }

  measure: sum_zd_tpt_breaches {
    group_label: "ZD SLA Breaches"
    type: sum
    sql: ${zd_tpt_breaches} ;;
    description: "Number of TPT breaches by the agent"
  }

  measure: sum_zd_trt_breaches {
    group_label: "ZD SLA Breaches"
    type: sum
    sql: ${zd_trt_breaches} ;;
    description: "Number of TRT breaches by the agent"
  }

  measure: sum_zd_tickets_with_frt_still_unreplied {
    label: "Count ZD Tickets with FRT Falcon Reflags"
    group_label: "ZD Falcon Overdue Reflags"
    type: sum
    sql: ${zd_tickets_with_frt_still_unreplied} ;;
    description: "Total number of times the agent has had an FRT reflag. This means the agent was assigned to the ticket at the end of the day that the reflag happens. This does not include the first day that the FRT breached."
  }

  measure: sum_zd_tickets_with_nrt_still_unreplied {
    label: "Count ZD Tickets with NRT Falcon Reflags"
    group_label: "ZD Falcon Overdue Reflags"
    type: sum
    sql: ${zd_tickets_with_nrt_still_unreplied} ;;
    description: "Total number of times the agent has had an NRT reflag. This means the agent was assigned to the ticket at the end of the day that the reflag happens. This does not include the first day that the NRT breached."
  }

  measure: sum_zd_tickets_with_3_days_still_unreplied {
    label: "Count ZD Tickets with 3 days No Reply Falcon Reflags"
    group_label: "ZD Falcon Overdue Reflags"
    type: sum
    sql: ${zd_tickets_with_3_days_still_unreplied} ;;
    description: "Total number of times the agent has had a 3 days unreplied reflag. This means the agent was assigned to the ticket at the end of the day that the reflag happens. This does not include the first day that the ticket was flagged as unreplied for 3 days."
  }

  measure: sum_zd_tickets_with_5_days_still_unsolved {
    label: "Count ZD Tickets with 5 days Unsolved Falcon Reflags"
    group_label: "ZD Falcon Overdue Reflags"
    type: sum
    sql: ${zd_tickets_with_5_days_still_unsolved} ;;
    description: "Total number of times the agent has had a 5 days unsolved reflag. This means the agent was assigned to the ticket at the end of the day that the reflag happens. This does not include the first day that the ticket was flagged as unsolved after 5 days."
  }

  measure: sum_jira_issues_assigned {
    type: sum
    sql: ${jira_issues_assigned} ;;
    description: "Number of Jira issues the agent was assigned"
    group_label: "Jira Actions"
  }

  measure: sum_jira_issues_finally_resolved {
    type: sum
    sql: ${jira_issues_finally_resolved} ;;
    description: "Number of Jira issues resolved (and not reopened)"
    group_label: "Jira Actions"
  }

  measure: sum_jira_handlings {
    type: sum
    sql: ${jira_handlings} ;;
    description: "Number of times the agent handled Jira tickets"
    group_label: "Jira Actions"
  }

  measure: pct_zd_tickets_with_passed_qa {
    label: "% ZD Tickets with Passed QA"
    type: number
    value_format_name: percent_2
    sql: ${sum_zd_tickets_with_passed_qa}/nullif(${sum_zd_tickets_with_qa}, 0) ;;
    description: "Percentage of ZD tickets that were assessed for QA, that passed"
    group_label: "ZD QA"
  }

  measure: pct_zd_tickets_with_positive_csat {
    label: "% ZD Tickets with Positive CSAT"
    type: number
    value_format_name: percent_2
    sql: ${sum_zd_tickets_with_positive_csat}/nullif(${sum_zd_tickets_with_csat}, 0) ;;
    description: "Percentage of ZD tickets with CSAT that were positive (scored 4 or 5)"
    group_label: "ZD CSAT"
  }

  measure: pct_zd_tickets_with_negative_csat {
    label: "% ZD Tickets with Negative CSAT"
    type: number
    value_format_name: percent_2
    sql: ${sum_zd_tickets_with_negative_csat}/nullif(${sum_zd_tickets_with_csat}, 0) ;;
    description: "Percentage of ZD tickets with CSAT that were negative (scored 1 or 2)"
    group_label: "ZD CSAT"
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
