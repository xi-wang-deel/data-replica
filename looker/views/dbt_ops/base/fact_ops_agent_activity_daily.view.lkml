view: fact_ops_agent_activity_daily {
  sql_table_name:
   -- if dev -- dev_analytics.ops.fact_ops_agent_activity_daily
   -- if prod -- analytics.ops.fact_ops_agent_activity_daily
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HANNAH_WEBB' ;;
## Created date:08/29/24;;
## Updated date:08/29/24;;
## Description: Model to aggregate core Operations agent activity on an agent x daily level.
##              This bring metrics from Jira and Zendesk together;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key of the model, one row per user per day. Uses deel_user_id, jira_user_id, zendesk_user_id, date."
    primary_key: yes
  }

  dimension_group: reporting {
    type: time
    timeframes: [
      date,
      week,
      month
    ]
    sql: ${TABLE}.reporting_date ;;
    description: "Reporting Date"

  }

  dimension: deel_user_id {
    type: number
    sql: ${TABLE}.deel_user_id ;;
    description: "Unique ID of the deel user of the agent"
    group_label: "IDs"
  }

  dimension: zendesk_user_id {
    type: string
    sql: ${TABLE}.zendesk_user_id ;;
    description: "Unique Zendesk user ID of the agent"
    group_label: "IDs"
  }

  dimension: jira_user_id {
    type: string
    sql: ${TABLE}.jira_user_id ;;
    description: "Unique Jira user ID of the agent"
    group_label: "IDs"
  }

  dimension: deel_work_email {
    type: string
    sql: ${TABLE}.deel_work_email ;;
    description: "Deel email address of the agent"
    group_label: "Agent"
  }

  dimension: agent_name {
    type: string
    sql: ${TABLE}.agent_name ;;
    description: "Name of the agent"
    group_label: "Agent"
  }

  dimension: agent_department {
    type: string
    sql: ${TABLE}.agent_department ;;
    description: "Department of the agent"
    group_label: "Agent"
  }

  dimension: agent_team {
    type: string
    sql: ${TABLE}.agent_team ;;
    description: "Team of the agent, extracted from the department"
    group_label: "Agent"
  }

  dimension: agent_job_title {
    type: string
    sql: ${TABLE}.agent_job_title ;;
    description: "Job title of the agent"
    group_label: "Agent"
  }

  dimension: zd_tickets_assigned {
    label: "# Tickets Assigned"
    group_label: "ZD Actions"
    type: number
    sql: ${TABLE}.zd_tickets_assigned ;;
    description: "Number of Zendesk tickets the agent was assigned to on this day"
  }

  dimension: zd_tickets_solved {
    label: "# Tickets Solved"
    group_label: "ZD Actions"
    type: number
    sql: ${TABLE}.zd_tickets_finally_solved ;;
    description: "Number of Zendesk tickets the agent solved (and were not reopened again) on this day"
  }

  dimension: zd_tickets_with_csat {
    label: "# Tickets with CSAT"
    group_label: "ZD CSAT"
    type: number
    sql: ${TABLE}.zd_tickets_with_csat ;;
    description: "Number of Zendesk tickets with CSAT scores on this day"
  }

  dimension: zd_tickets_with_positive_csat {
    label: "# Positive CSAT Tickets"
    group_label: "ZD CSAT"
    type: number
    sql: ${TABLE}.zd_tickets_with_positive_csat ;;
    description: "Number of Zendesk tickets with positive CSAT scores on this day (4 or 5)"
  }

  dimension: zd_tickets_with_neutral_csat {
    label: "# Neutral CSAT Tickets"
    group_label: "ZD CSAT"
    type: number
    sql: ${TABLE}.zd_tickets_with_neutral_csat ;;
    description: "Number of Zendesk tickets with neutral CSAT scores on this day (3)"
  }

  dimension: zd_tickets_with_negative_csat {
    label: "# Negative CSAT Tickets"
    group_label: "ZD CSAT"
    type: number
    sql: ${TABLE}.zd_tickets_with_negative_csat ;;
    description: "Number of Zendesk tickets with negative CSAT scores on this day (1 or 2)"
  }

  dimension: zd_tickets_with_qa {
    label: "# Tickets with QA"
    group_label: "ZD QA"
    type: number
    sql: ${TABLE}.zd_tickets_with_qa ;;
    description: "Number of Zendesk tickets with QA evaluations on this day"
  }

  dimension: zd_tickets_with_passed_qa {
    label: "# Passed QA Tickets"
    group_label: "ZD QA"
    type: number
    sql: ${TABLE}.zd_tickets_with_passed_qa ;;
    description: "Number of Zendesk tickets with QA evaluations that passed on this day"
  }

  dimension: zd_handlings {
    label: "# Ticket Handlings"
    group_label: "ZD Actions"
    type: number
    sql: ${TABLE}.zd_handlings ;;
    description: "Number of times the agent handled Zendesk tickets during this day"
  }

  dimension: zd_csat_total {
    group_label: "ZD CSAT"
    hidden: yes
    type: number
    sql: ${TABLE}.zd_csat_total ;;
    description: "Total of CSAT score for this agent on this day"
  }

  dimension: zd_avg_csat_score {
    label: "Avg Daily CSAT Score"
    group_label: "ZD CSAT"
    type: number
    sql: ${TABLE}.zd_avg_csat_score ;;
    description: "Average CSAT score of Zendesk tickets for this agent on this day"
  }

  dimension: zd_qa_score_total {
    group_label: "ZD QA"
    hidden: yes
    type: number
    sql: ${TABLE}.zd_qa_score_total ;;
    description: "Total of QA scores for this agent on this day"
  }

  dimension: zd_avg_qa_score {
    label: "Avg Daily QA Score"
    group_label: "ZD QA"
    type: number
    sql: ${TABLE}.zd_avg_qa_score ;;
    description: "Average QA score for this agent on this day"
  }

  dimension: zd_frt_breaches {
    label: "# ZD FRT Breaches"
    group_label: "ZD SLA Breaches"
    type: number
    sql: ${TABLE}.zd_frt_breaches ;;
    description: "Number of times the agent breached the FRT SLA on this day"
  }

  dimension: zd_nrt_breaches {
    label: "# ZD NRT Breaches"
    group_label: "ZD SLA Breaches"
    type: number
    sql: ${TABLE}.zd_nrt_breaches ;;
    description: "Number of times the agent breached the NRT SLA on this day"
  }

  dimension: zd_tpt_breaches {
    label: "# ZD TPT Breaches"
    group_label: "ZD SLA Breaches"
    type: number
    sql: ${TABLE}.zd_tpt_breaches ;;
    description: "Number of times the agent breached the TPT SLA on this day"
  }

  dimension: zd_trt_breaches {
    label: "# ZD TRT Breaches"
    group_label: "ZD SLA Breaches"
    type: number
    sql: ${TABLE}.zd_trt_breaches ;;
    description: "Number of times the agent breached the TRT SLA on this day"
  }

  dimension: zd_tickets_with_frt_breach {
    label: "# ZD FRT Breach Tickets"
    group_label: "ZD SLA Breaches"
    type: number
    sql: ${TABLE}.zd_tickets_with_frt_breach ;;
    description: "Number of tickets the agent has breached FRT on this day
    This means that the ticket has breached FRT on this day, even if it is now replied.
    The associated agent is the person who was assigned to the ticket at the time that the FRT breached."
  }

  dimension: zd_tickets_with_nrt_breach {
    label: "# ZD NRT Breach Tickets"
    group_label: "ZD SLA Breaches"
    type: number
    sql: ${TABLE}.zd_tickets_with_nrt_breach ;;
    description: "Number of tickets the agent has breached NRT on this day
    This means that the ticket has breached NRT on this day, even if it is now replied.
    The associated agent is the person who was assigned to the ticket at the time that the NRT breached."
  }

  dimension: zd_tickets_with_tpt_breach {
    label: "# ZD TPT Breach Tickets"
    group_label: "ZD SLA Breaches"
    type: number
    sql: ${TABLE}.zd_tickets_with_tpt_breach ;;
    description: "Number of tickets the agent has breached TPT on this day
    This means that the ticket has breached TPT on this day, even if it is now replied.
    The associated agent is the person who was assigned to the ticket at the time that the TPT breached."
  }

  dimension: zd_tickets_with_trt_breach {
    label: "# ZD TRT Breach Tickets"
    group_label: "ZD SLA Breaches"
    type: number
    sql: ${TABLE}.zd_tickets_with_trt_breach ;;
    description: "Number of tickets the agent has breached TRT on this day
    This means that the ticket has breached TRT on this day, even if it is now replied.
    The associated agent is the person who was assigned to the ticket at the time that the TRT breached."
  }

  dimension: zd_tickets_with_frt_still_unreplied {
    label: "# FRT Falcon Flag Tickets"
    group_label: "ZD Falcon Overdue Flags"
    type: number
    sql: ${TABLE}.zd_tickets_with_frt_still_unreplied ;;
    description: "Number of times the agent has had an FRT REFLAG on this day.
    This means that the ticket has already been flagged as being still unreplied more than 24 hours since it breached, and it is being flagged again the next day; essentially the ticket breached FRT 2 days ago and it is still unreplied.
    The associated agent is the person who was assigned to the ticket at the end of the day that the reflag happened.
    This is a subset of the Overdue Flags."
  }

  dimension: zd_tickets_with_nrt_still_unreplied {
    label: "# NRT Falcon Flag Tickets"
    group_label: "ZD Falcon Overdue Flags"
    type: number
    sql: ${TABLE}.zd_tickets_with_nrt_still_unreplied ;;
    description: "Number of times the agent has had an NRT REFLAG on this day.
    This means that the ticket has already been flagged as being still unreplied more than 24 hours since it breached, and it is being flagged again the next day; essentially the ticket breached NRT 2 days ago and it is still unreplied.
    The associated agent is the person who was assigned to the ticket at the end of the day that the reflag happened.
    This is a subset of the Overdue Flags."
  }

  dimension: zd_tickets_with_tpt_still_unsolved {
    label: "# TPT Falcon Flag Tickets"
    group_label: "ZD Falcon Overdue Flags"
    type: number
    sql: ${TABLE}.zd_tickets_with_tpt_still_unsolved ;;
    description: "Number of tickets the agent has had an TPT FLAG on this day.
    This means that the ticket has breached TPT and is still unsolved. The day of the TPT breach and every day that the ticket remains unsolved at the end of the day will count as a flag towards the agent.
    The associated agent is the person who was assigned to the ticket at the end of the day that the flag happened.
    This is a subset of the Overdue Flags."
  }

  dimension: zd_tickets_with_frt_still_unreplied_at_least_24_hours_after_breach {
    label: "# FRT Falcon Reflag Tickets"
    group_label: "ZD Falcon Overdue Reflags"
    type: number
    sql: ${TABLE}.zd_tickets_with_frt_still_unreplied_at_least_24_hours_after_breach ;;
    description: "Number of times the agent has had an FRT FLAG on this day.
    This means that the ticket breached FRT at least 24 hours ago and is still unreplied. Every day that the ticket remains unreplied will count as a flag towards the agent.
    The associated agent is the person who was assigned to the ticket at the end of the day that the flag happened."
  }

  dimension: zd_tickets_with_nrt_still_unreplied_at_least_24_hours_after_breach {
    label: "# NRT Falcon Reflag Tickets"
    group_label: "ZD Falcon Overdue Reflags"
    type: number
    sql: ${TABLE}.zd_tickets_with_nrt_still_unreplied_at_least_24_hours_after_breach ;;
    description: "Number of times the agent has had an NRT FLAG on this day.
    This means that the ticket breached NRT at least 24 hours ago and is still unreplied. Every day that the ticket remains unreplied will count as a flag towards the agent.
    The associated agent is the person who was assigned to the ticket at the end of the day that the flag happened."
  }

  dimension: zd_tickets_with_tpt_still_unsolved_at_least_24_hours_after_breach {
    label: "# TPT Falcon Reflag Tickets"
    group_label: "ZD Falcon Overdue Reflags"
    type: number
    sql: ${TABLE}.zd_tickets_with_tpt_still_unsolved_at_least_24_hours_after_breach ;;
    description: "Number of tickets the agent has had a TPT REFLAG on this day.
    This means that the ticket breached TPT at least 24 hours ago and is still unsolved. Every day that the ticket remains unsolved will count as a flag towards the agent.
    The associated agent is the person who was assigned to the ticket at the end of the day that the flag happened."
  }

  dimension: jira_issues_assigned {
    label: "# Issues Assigned"
    group_label: "Jira Actions"
    type: number
    sql: ${TABLE}.jira_issues_assigned ;;
    description: "Number of Jira issues the agent was assigned to on this day"
  }

  dimension: jira_issues_finally_resolved {
    label: "# Issues Resolved"
    group_label: "Jira Actions"
    type: number
    sql: ${TABLE}.jira_issues_finally_resolved ;;
    description: "Number of Jira issues resolved (and not reopened) on this day"
  }

  dimension: jira_handlings {
    label: "# Issue Handlings"
    group_label: "Jira Actions"
    type: number
    sql: ${TABLE}.jira_handlings ;;
    description: "Number of times the agent handled Jira tickets during this day"
  }

#}

}
