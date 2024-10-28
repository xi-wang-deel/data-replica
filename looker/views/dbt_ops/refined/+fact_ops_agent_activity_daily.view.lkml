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
    label: "Total # Ticket Handlings"
    group_label: "ZD Actions"
    type: sum
    sql: ${zd_handlings} ;;
    description: "Number of times the agent handled Zendesk tickets"
  }

  measure: sum_zd_tickets_assigned {
    label: "Total # Tickets Assigned"
    group_label: "ZD Actions"
    type: sum
    sql: ${zd_tickets_assigned} ;;
    description: "Number of tickets the agent has been assigned to"
  }

  measure: sum_zd_tickets_solved {
    label: "Total # Tickets Solved"
    group_label: "ZD Actions"
    type: sum
    sql: ${zd_tickets_solved} ;;
    description: "Number of tickets solved by the agent (and not reopened again)"
  }

  measure: sum_zd_tickets_with_csat {
    label: "Total # Tickets with CSAT"
    group_label: "ZD CSAT"
    type: sum
    sql: ${zd_tickets_with_csat} ;;
    description: "Number of tickets with CSAT evaluations"
  }

  measure: sum_zd_tickets_with_positive_csat {
    label: "Total # Positive CSAT Tickets"
    type: sum
    sql: ${zd_tickets_with_positive_csat} ;;
    description: "Number of tickets with positive CSAT evaluations"
    group_label: "ZD CSAT"
  }

  measure: sum_zd_tickets_with_neutral_csat {
    label: "Total # Neutral CSAT Tickets"
    group_label: "ZD CSAT"
    type: sum
    sql: ${zd_tickets_with_neutral_csat} ;;
    description: "Number of tickets with neutral CSAT evaluations"
  }

  measure: sum_zd_tickets_with_negative_csat {
    label: "Total # Negative CSAT Tickets"
    group_label: "ZD CSAT"
    type: sum
    sql: ${zd_tickets_with_negative_csat} ;;
    description: "Number of tickets with negative CSAT evaluations"
  }

  measure: sum_zd_tickets_with_qa {
    label: "Total # Tickets with QA"
    group_label: "ZD QA"
    type: sum
    sql: ${zd_tickets_with_qa} ;;
    description: "Number of Zendesk tickets with QA evaluations"
  }

  measure: sum_zd_tickets_with_passed_qa {
    label: "Total # Passed QA Tickets"
    group_label: "ZD QA"
    type: sum
    sql: ${zd_tickets_with_passed_qa} ;;
    description: "Number of Zendesk tickets with QA evaluations that passed"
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
    label: "Avg CSAT Score"
    group_label: "ZD CSAT"
    type: number
    sql: ${sum_zd_csat_total}/nullif(${sum_zd_tickets_with_csat}, 0) ;;
    description: "Average Zendesk CSAT score"
  }

  measure: avg_zd_qa_score {
    label: "Avg QA Score"
    group_label: "ZD QA"
    type: number
    sql: ${sum_zd_qa_score_total}/nullif(${sum_zd_tickets_with_qa}, 0) ;;
    description: "Average Zendesk QA score"
  }

  measure: sum_zd_frt_breaches {
    label: "Total # FRT Breaches"
    group_label: "ZD SLA Breaches"
    type: sum
    sql: ${zd_frt_breaches} ;;
    description: "Number of FRT breaches by the agent"
  }

  measure: sum_zd_nrt_breaches {
    label: "Total # NRT Breaches"
    group_label: "ZD SLA Breaches"
    type: sum
    sql: ${zd_nrt_breaches} ;;
    description: "Number of NRT breaches by the agent"
  }

  measure: sum_zd_tpt_breaches {
    label: "Total # TPT Breaches"
    group_label: "ZD SLA Breaches"
    type: sum
    sql: ${zd_tpt_breaches} ;;
    description: "Number of TPT breaches by the agent"
  }

  measure: sum_zd_trt_breaches {
    label: "Total # TRT Breaches"
    group_label: "ZD SLA Breaches"
    type: sum
    sql: ${zd_trt_breaches} ;;
    description: "Number of TRT breaches by the agent"
  }

  measure: sum_zd_tickets_with_frt_still_unreplied_at_least_24_hours_after_breach {
    label: "Total # FRT Falcon Reflag Tickets"
    group_label: "ZD Falcon Overdue Reflags"
    type: sum
    sql: ${zd_tickets_with_frt_still_unreplied_at_least_24_hours_after_breach} ;;
    description: "Total number of times the agent has had an FRT Falcon reflag. A reflag means that our Falcon controls have already flagged this ticket and it is still unreplied.
    eg. day 0 the FRT is breached and is flagged by Falcon, day 1 the ticket is still unreplied and is REFLAGGED. Every day that the FRT is still unfulfilled from day 1 onwards is a reflag.
    The associated agent is the person assigned to the ticket at the end of the day that the reflag happens."
    link: {
      label: "View Tickets with FRT Unreplied Reflags"
      url: "/explore/zendesk/zendesk_support_deel__daily_activity?fields=zendesk_support_deel__daily_activity.calendar_date_date,zendesk_support_deel__daily_activity.ticket_link,zendesk_support_deel__daily_activity.assigned_agent,zendesk_support_deel__daily_activity.days_since_frt_first_breached_and_still_unreplied,zendesk_support_deel__daily_activity.days_since_nrt_first_breached_and_still_unreplied,zendesk_support_deel__daily_activity.days_since_tpt_first_breached_and_still_unsolved&f[zendesk_support_deel__daily_activity.assigned_agent]={{ agent_name._value }}&f[zendesk_support_deel__daily_activity.calendar_date_date]={{ reporting_date._value }}&f[zendesk_support_deel__daily_activity.days_since_frt_first_breached_and_still_unreplied]=%3E0&sorts=zendesk_support_deel__daily_activity.days_since_frt_first_breached_and_still_unreplied+asc"
    }
  }

  measure: sum_zd_tickets_with_nrt_still_unreplied_at_least_24_hours_after_breach {
    label: "Total # NRT Falcon Reflag Tickets"
    group_label: "ZD Falcon Overdue Reflags"
    type: sum
    sql: ${zd_tickets_with_nrt_still_unreplied_at_least_24_hours_after_breach} ;;
    description: "Total number of times the agent has had an NRT Falcon reflag. A reflag means that our Falcon controls have already flagged this ticket and it is still unreplied.
    eg. day 0 the NRT is breached and is flagged by Falcon, day 1 the ticket is still unreplied and is REFLAGGED. Every day that the NRT is still unfulfilled from day 1 onwards is a reflag.
    The associated agent is the person assigned to the ticket at the end of the day that the reflag happens."
    link: {
      label: "View Tickets with NRT Unreplied Reflags"
      url: "/explore/zendesk/zendesk_support_deel__daily_activity?fields=zendesk_support_deel__daily_activity.calendar_date_date,zendesk_support_deel__daily_activity.ticket_link,zendesk_support_deel__daily_activity.assigned_agent,zendesk_support_deel__daily_activity.days_since_frt_first_breached_and_still_unreplied,zendesk_support_deel__daily_activity.days_since_nrt_first_breached_and_still_unreplied,zendesk_support_deel__daily_activity.days_since_tpt_first_breached_and_still_unsolved&f[zendesk_support_deel__daily_activity.assigned_agent]={{ agent_name._value }}&f[zendesk_support_deel__daily_activity.calendar_date_date]={{ reporting_date._value }}&f[zendesk_support_deel__daily_activity.days_since_nrt_first_breached_and_still_unreplied]=%3E0&sorts=zendesk_support_deel__daily_activity.days_since_nrt_first_breached_and_still_unreplied+asc"
    }
  }

  measure: sum_zd_tickets_with_tpt_still_unsolved_at_least_24_hours_after_breach {
    label: "Total # TPT Falcon Reflag Tickets"
    group_label: "ZD Falcon Overdue Reflags"
    type: sum
    sql: ${zd_tickets_with_tpt_still_unsolved_at_least_24_hours_after_breach} ;;
    description: "Total number of times the agent has had an TPT Falcon reflag. A reflag means that our Falcon controls have already flagged this ticket and it is still unreplied.
    eg. day 0 the TPT is breached and is flagged by Falcon, day 1 the ticket is still unreplied and is REFLAGGED. Every day that the TPT is still unfulfilled from day 1 onwards is a reflag.
    The associated agent is the person assigned to the ticket at the end of the day that the reflag happens."
    link: {
      label: "View Tickets with TPT Unsolved Reflags"
      url: "/explore/zendesk/zendesk_support_deel__daily_activity?fields=zendesk_support_deel__daily_activity.calendar_date_date,zendesk_support_deel__daily_activity.ticket_link,zendesk_support_deel__daily_activity.assigned_agent,zendesk_support_deel__daily_activity.days_since_frt_first_breached_and_still_unreplied,zendesk_support_deel__daily_activity.days_since_nrt_first_breached_and_still_unreplied,zendesk_support_deel__daily_activity.days_since_tpt_first_breached_and_still_unsolved&f[zendesk_support_deel__daily_activity.assigned_agent]={{ agent_name._value }}&f[zendesk_support_deel__daily_activity.calendar_date_date]={{ reporting_date._value }}&&f[zendesk_support_deel__daily_activity.days_since_tpt_first_breached_and_still_unsolved]=%3E0&sorts=zendesk_support_deel__daily_activity.days_since_tpt_first_breached_and_still_unsolved+asc"
    }
  }

  measure: sum_zd_tickets_with_frt_breach {
    label: "Total # FRT Falcon Flag Tickets"
    group_label: "ZD Falcon Overdue Flags"
    type: sum
    sql: ${zd_tickets_with_frt_breach} ;;
    description: "Total number of times the agent has had an FRT Falcon flag. This means the FRT breached.
    This measure sums the total tickets with this flag.
    eg. day 0 the FRT is breached and is FLAGGED by Falcon. Every day that the FRT is still unfulfilled from day 0 onwards is a flag.
    The associated agent is the person assigned to the ticket at the end of the day that the flag happens."
    link: {
      label: "View Tickets with FRT Unreplied Flags"
      url: "/explore/zendesk/zendesk_support_deel__daily_activity?fields=zendesk_support_deel__daily_activity.calendar_date_date,zendesk_support_deel__daily_activity.ticket_link,zendesk_support_deel__daily_activity.assigned_agent,zendesk_support_deel__daily_activity.days_since_frt_first_breached_and_still_unreplied,zendesk_support_deel__daily_activity.days_since_nrt_first_breached_and_still_unreplied,zendesk_support_deel__daily_activity.days_since_tpt_first_breached_and_still_unsolved&f[zendesk_support_deel__daily_activity.assigned_agent]={{ agent_name._value }}&f[zendesk_support_deel__daily_activity.calendar_date_date]={{ reporting_date._value }}&f[zendesk_support_deel__daily_activity.days_since_frt_first_breached_and_still_unreplied]=%3E%3D0&sorts=zendesk_support_deel__daily_activity.days_since_frt_first_breached_and_still_unreplied+asc"
    }
  }

  measure: sum_zd_tickets_with_nrt_breach {
    label: "Total # NRT Falcon Flag Tickets"
    group_label: "ZD Falcon Overdue Flags"
    type: sum
    sql: ${zd_tickets_with_nrt_breach} ;;
    description: "Total number of times the agent has had an NRT Falcon flag. This means the NRT breached.
    This measure sums the total tickets with this flag.
    eg. day 0 the NRT is breached and is FLAGGED by Falcon. Every day that the NRT is still unfulfilled from day 0 onwards is a flag.
    The associated agent is the person assigned to the ticket at the end of the day that the flag happens."
    link: {
      label: "View Tickets with NRT Unreplied Flags"
      url: "/explore/zendesk/zendesk_support_deel__daily_activity?fields=zendesk_support_deel__daily_activity.calendar_date_date,zendesk_support_deel__daily_activity.ticket_link,zendesk_support_deel__daily_activity.assigned_agent,zendesk_support_deel__daily_activity.days_since_frt_first_breached_and_still_unreplied,zendesk_support_deel__daily_activity.days_since_nrt_first_breached_and_still_unreplied,zendesk_support_deel__daily_activity.days_since_tpt_first_breached_and_still_unsolved&f[zendesk_support_deel__daily_activity.assigned_agent]={{ agent_name._value }}&f[zendesk_support_deel__daily_activity.calendar_date_date]={{ reporting_date._value }}&f[zendesk_support_deel__daily_activity.days_since_nrt_first_breached_and_still_unreplied]=%3E%3D0&sorts=zendesk_support_deel__daily_activity.days_since_nrt_first_breached_and_still_unreplied+asc"
    }
  }

  measure: sum_zd_tickets_with_tpt_breach {
    label: "Total # TPT Falcon Flag Tickets"
    group_label: "ZD Falcon Overdue Flags"
    type: sum
    sql: ${zd_tickets_with_tpt_breach} ;;
    description: "Total number of times the agent has had an TPT Falcon flag. This means the TPT breached.
    This measure sums the total tickets with this flag.
    eg. day 0 the TPT is breached and is FLAGGED by Falcon. Every day that the TPT is still unfulfilled from day 0 onwards is a flag.
    The associated agent is the person assigned to the ticket at the end of the day that the flag happens."
    link: {
      label: "View Tickets with TPT Unsolved Flags"
      url: "/explore/zendesk/zendesk_support_deel__daily_activity?fields=zendesk_support_deel__daily_activity.calendar_date_date,zendesk_support_deel__daily_activity.ticket_link,zendesk_support_deel__daily_activity.assigned_agent,zendesk_support_deel__daily_activity.days_since_frt_first_breached_and_still_unreplied,zendesk_support_deel__daily_activity.days_since_nrt_first_breached_and_still_unreplied,zendesk_support_deel__daily_activity.days_since_tpt_first_breached_and_still_unsolved&f[zendesk_support_deel__daily_activity.assigned_agent]={{ agent_name._value }}&f[zendesk_support_deel__daily_activity.calendar_date_date]={{ reporting_date._value }}&&f[zendesk_support_deel__daily_activity.days_since_tpt_first_breached_and_still_unsolved]=%3E%3D0&sorts=zendesk_support_deel__daily_activity.days_since_tpt_first_breached_and_still_unsolved+asc"
    }
  }

  measure: sum_jira_issues_assigned {
    label: "Total # Issues Assigned"
    group_label: "Jira Actions"
    type: sum
    sql: ${jira_issues_assigned} ;;
    description: "Number of Jira issues the agent was assigned"
  }

  measure: sum_jira_issues_finally_resolved {
    label: "Total # Issues Resolved"
    group_label: "Jira Actions"
    type: sum
    sql: ${jira_issues_finally_resolved} ;;
    description: "Number of Jira issues resolved (and not reopened)"
  }

  measure: sum_jira_handlings {
    label: "Total # Issue Handlings"
    group_label: "Jira Actions"
    type: sum
    sql: ${jira_handlings} ;;
    description: "Number of times the agent handled Jira tickets"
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
