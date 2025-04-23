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
      raw,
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

  dimension: manager_deel_work_email {
    type: string
    sql: ${TABLE}.manager_deel_work_email ;;
    description: "Deel email address of the agent's manager"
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

  dimension: ops_formatted_department {
    label: "Ops Department"
    type: string
    sql: ${TABLE}.ops_formatted_department ;;
    description: "Widely recognised ops department"
    group_label: "Agent"
  }

  dimension: agent_job_title {
    type: string
    sql: ${TABLE}.agent_job_title ;;
    description: "Job title of the agent"
    group_label: "Agent"
  }

  dimension: zd_tickets_assigned {
    hidden: yes
    label: "# Tickets Assigned"
    group_label: "ZD Actions"
    type: number
    sql: ${TABLE}.zd_tickets_assigned ;;
    description: "Number of Zendesk tickets the agent was assigned to on this day"
  }

  dimension: zd_tickets_handled {
    hidden: yes
    label: "# Tickets Handled"
    group_label: "ZD Actions"
    type: number
    sql: ${TABLE}.zd_tickets_handled ;;
    description: "Number of Zendesk tickets the agent handled on this day"
  }

  dimension: zd_tickets_solved {
    hidden: yes
    label: "# Tickets Solved"
    group_label: "ZD Actions"
    type: number
    sql: ${TABLE}.zd_tickets_finally_solved ;;
    description: "Number of Zendesk tickets the agent solved (and were not reopened again) on this day"
  }

  dimension: zd_tickets_with_csat {
    hidden: yes
    label: "# Tickets with CSAT"
    group_label: "ZD CSAT"
    type: number
    sql: ${TABLE}.zd_tickets_with_csat ;;
    description: "Number of Zendesk tickets with CSAT scores on this day"
  }

  dimension: zd_tickets_with_positive_csat {
    hidden: yes
    label: "# Positive CSAT Tickets"
    group_label: "ZD CSAT"
    type: number
    sql: ${TABLE}.zd_tickets_with_positive_csat ;;
    description: "Number of Zendesk tickets with positive CSAT scores on this day (4 or 5)"
  }

  dimension: zd_tickets_with_neutral_csat {
    hidden: yes
    label: "# Neutral CSAT Tickets"
    group_label: "ZD CSAT"
    type: number
    sql: ${TABLE}.zd_tickets_with_neutral_csat ;;
    description: "Number of Zendesk tickets with neutral CSAT scores on this day (3)"
  }

  dimension: zd_tickets_with_negative_csat {
    hidden: yes
    label: "# Negative CSAT Tickets"
    group_label: "ZD CSAT"
    type: number
    sql: ${TABLE}.zd_tickets_with_negative_csat ;;
    description: "Number of Zendesk tickets with negative CSAT scores on this day (1 or 2)"
  }

  dimension: zd_tickets_with_aisat {
    hidden: yes
    label: "# Tickets with AISAT"
    group_label: "ZD AISAT"
    type: number
    sql: ${TABLE}.zd_tickets_with_aisat ;;
    description: "Number of Zendesk tickets with AISAT scores on this day"
  }

  dimension: zd_tickets_with_positive_aisat {
    hidden: yes
    label: "# Positive AISAT Tickets"
    group_label: "ZD AISAT"
    type: number
    sql: ${TABLE}.zd_tickets_with_positive_aisat ;;
    description: "Number of Zendesk tickets with positive AISAT scores on this day (4 or 5)"
  }

  dimension: zd_tickets_with_neutral_aisat {
    hidden: yes
    label: "# Neutral AISAT Tickets"
    group_label: "ZD AISAT"
    type: number
    sql: ${TABLE}.zd_tickets_with_neutral_aisat ;;
    description: "Number of Zendesk tickets with neutral AISAT scores on this day (3)"
  }

  dimension: zd_tickets_with_negative_aisat {
    hidden: yes
    label: "# Negative AISAT Tickets"
    group_label: "ZD AISAT"
    type: number
    sql: ${TABLE}.zd_tickets_with_negative_aisat ;;
    description: "Number of Zendesk tickets with negative AISAT scores on this day (1 or 2)"
  }

  dimension: zd_tickets_with_qa {
    hidden: yes
    label: "# Tickets with QA"
    group_label: "ZD QA"
    type: number
    sql: ${TABLE}.zd_tickets_with_qa ;;
    description: "Number of Zendesk tickets with QA evaluations on this day"
  }

  dimension: zd_tickets_with_passed_qa {
    hidden: yes
    label: "# Passed QA Tickets"
    group_label: "ZD QA"
    type: number
    sql: ${TABLE}.zd_tickets_with_passed_qa ;;
    description: "Number of Zendesk tickets with QA evaluations that passed on this day"
  }

  dimension: zd_handlings {
    hidden: yes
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
    hidden: yes
    label: "Avg Daily CSAT Score"
    group_label: "ZD CSAT"
    type: number
    sql: ${TABLE}.zd_avg_csat_score ;;
    description: "Average CSAT score of Zendesk tickets for this agent on this day"
  }

  dimension: zd_avg_csat_score_sma28 {
    hidden: yes
    label: "Avg Daily CSAT Score SMA28"
    group_label: "ZD CSAT"
    type: number
    sql: ${TABLE}.zd_avg_csat_score_sma28 ;;
    description: "Average CSAT score of Zendesk tickets for this agent over the past 28 days"
  }

  dimension: zd_aisat_total {
    group_label: "ZD AISAT"
    hidden: yes
    type: number
    sql: ${TABLE}.zd_aisat_total ;;
    description: "Total of AISAT score for this agent on this day"
  }

  dimension: zd_avg_aisat_score {
    hidden: yes
    label: "Avg Daily AISAT Score"
    group_label: "ZD AISAT"
    type: number
    sql: ${TABLE}.zd_avg_aisat_score ;;
    description: "Average AISAT score of Zendesk tickets for this agent on this day"
  }

  dimension: zd_avg_aisat_score_sma28 {
    hidden: yes
    label: "Avg Daily AISAT Score SMA28"
    group_label: "ZD AISAT"
    type: number
    sql: ${TABLE}.zd_avg_aisat_score_sma28 ;;
    description: "Average AISAT score of Zendesk tickets for this agent over the past 28 days"
  }

  dimension: zd_qa_score_total {
    group_label: "ZD QA"
    hidden: yes
    type: number
    sql: ${TABLE}.zd_qa_score_total ;;
    description: "Total of QA scores for this agent on this day"
  }

  dimension: zd_avg_qa_score {
    hidden: yes
    label: "Avg Daily QA Score"
    group_label: "ZD QA"
    type: number
    sql: ${TABLE}.zd_avg_qa_score ;;
    description: "Average QA score for this agent on this day"
  }

  dimension: zd_frt_breaches {
    hidden: yes
    label: "# ZD FRT Breaches"
    group_label: "ZD SLA Breaches"
    type: number
    sql: ${TABLE}.zd_frt_breaches ;;
    description: "Number of times the agent breached the FRT SLA on this day"
  }

  dimension: zd_nrt_breaches {
    hidden: yes
    label: "# ZD NRT Breaches"
    group_label: "ZD SLA Breaches"
    type: number
    sql: ${TABLE}.zd_nrt_breaches ;;
    description: "Number of times the agent breached the NRT SLA on this day"
  }

  dimension: zd_tpt_breaches {
    hidden: yes
    label: "# ZD TPT Breaches"
    group_label: "ZD SLA Breaches"
    type: number
    sql: ${TABLE}.zd_tpt_breaches ;;
    description: "Number of times the agent breached the TPT SLA on this day"
  }

  dimension: zd_trt_breaches {
    hidden: yes
    label: "# ZD TRT Breaches"
    group_label: "ZD SLA Breaches"
    type: number
    sql: ${TABLE}.zd_trt_breaches ;;
    description: "Number of times the agent breached the TRT SLA on this day"
  }

  dimension: zd_frt_breached_fulfillments {
    hidden: yes
    label: "# ZD FRT Breached Responses"
    group_label: "ZD SLA Breaches"
    type: number
    sql: ${TABLE}.zd_frt_breached_fulfillments ;;
    description: "Number of times the agent fulfilled the FRT SLA on this day, but the SLA had previously been breached by the agent. This can be used to count a breach %."
  }

  dimension: zd_nrt_breached_fulfillments {
    hidden: yes
    label: "# ZD NRT Breached Responses"
    group_label: "ZD SLA Breaches"
    type: number
    sql: ${TABLE}.zd_nrt_breached_fulfillments ;;
    description: "Number of times the agent fulfilled the NRT SLA on this day, but the SLA had previously been breached by the agent. This can be used to count a breach %."
  }

  dimension: zd_tpt_breached_fulfillments {
    hidden: yes
    label: "# ZD TPT Breached Responses"
    group_label: "ZD SLA Breaches"
    type: number
    sql: ${TABLE}.zd_tpt_breached_fulfillments ;;
    description: "Number of times the agent fulfilled the TPT SLA on this day, but the SLA had previously been breached by the agent. This can be used to count a breach %."
  }

  dimension: zd_trt_breached_fulfillments {
    hidden: yes
    label: "# ZD TRT Breached Responses"
    group_label: "ZD SLA Breaches"
    type: number
    sql: ${TABLE}.zd_trt_breached_fulfillments ;;
    description: "Number of times the agent fulfilled the TRT SLA on this day, but the SLA had previously been breached by the agent. This can be used to count a breach %."
  }

  dimension: zd_frt_fulfillments {
    hidden: yes
    label: "# ZD FRT Fulfillments"
    group_label: "ZD SLA Fulfillments"
    type: number
    sql: ${TABLE}.zd_frt_fulfillments ;;
    description: "Number of times the agent fulfilled the FRT SLA on this day"
  }

  dimension: zd_nrt_fulfillments {
    hidden: yes
    label: "# ZD NRT Fulfillments"
    group_label: "ZD SLA Fulfillments"
    type: number
    sql: ${TABLE}.zd_nrt_fulfillments ;;
    description: "Number of times the agent fulfilled the NRT SLA on this day"
  }

  dimension: zd_tpt_fulfillments {
    hidden: yes
    label: "# ZD TPT Fulfillments"
    group_label: "ZD SLA Fulfillments"
    type: number
    sql: ${TABLE}.zd_tpt_fulfillments ;;
    description: "Number of times the agent fulfilled the TPT SLA on this day"
  }

  dimension: zd_trt_fulfillments {
    hidden: yes
    label: "# ZD TRT Fulfillments"
    group_label: "ZD SLA Fulfillments"
    type: number
    sql: ${TABLE}.zd_trt_fulfillments ;;
    description: "Number of times the agent fulfilled the TRT SLA on this day"
  }

  dimension: zd_total_business_seconds_used_to_fulfill_frt {
    hidden: yes
    label: "ZD FRT Business Seconds"
    group_label: "ZD Metric Times"
    type: number
    sql: ${TABLE}.zd_total_business_seconds_used_to_fulfill_frt ;;
    description: "Total number of business seconds used to fulfill FRT across all tickets on this day"
  }

  dimension: zd_total_business_seconds_used_to_fulfill_nrt {
    hidden: yes
    label: "ZD NRT Business Seconds"
    group_label: "ZD Metric Times"
    type: number
    sql: ${TABLE}.zd_total_business_seconds_used_to_fulfill_nrt ;;
    description: "Total number of business seconds used to fulfill NRT across all tickets on this day"
  }

  dimension: zd_total_business_seconds_used_to_fulfill_tpt {
    hidden: yes
    label: "ZD TPT Business Seconds"
    group_label: "ZD Metric Times"
    type: number
    sql: ${TABLE}.zd_total_business_seconds_used_to_fulfill_tpt ;;
    description: "Total number of business seconds used to fulfill TPT across all tickets on this day"
  }

  dimension: zd_total_business_seconds_used_to_fulfill_trt {
    hidden: yes
    label: "ZD TRT Business Seconds"
    group_label: "ZD Metric Times"
    type: number
    sql: ${TABLE}.zd_total_business_seconds_used_to_fulfill_trt ;;
    description: "Total number of business seconds used to fulfill TRT across all tickets on this day"
  }

  dimension: zd_public_comments {
    hidden: yes
    label: "# ZD Public Comments"
    group_label: "ZD Comments"
    type: number
    sql: ${TABLE}.zd_public_comments ;;
    description: "Number of times the agent left a public comment on this day"
  }

  dimension: zd_internal_comments {
    hidden: yes
    label: "# ZD Internal Comments"
    group_label: "ZD Comments"
    type: number
    sql: ${TABLE}.zd_internal_comments ;;
    description: "Number of times the agent left an internal comment on this day"
  }

  dimension: zd_tickets_with_frt_breach {
    hidden: yes
    label: "# ZD FRT Breach Tickets"
    group_label: "ZD SLA Breaches"
    type: number
    sql: ${TABLE}.zd_tickets_with_frt_breach ;;
    description: "Number of tickets the agent has breached FRT on this day
    This means that the ticket has breached FRT on this day, even if it is now replied.
    The associated agent is the person who was assigned to the ticket at the time that the FRT breached."
  }

  dimension: zd_tickets_with_nrt_breach {
    hidden: yes
    label: "# ZD NRT Breach Tickets"
    group_label: "ZD SLA Breaches"
    type: number
    sql: ${TABLE}.zd_tickets_with_nrt_breach ;;
    description: "Number of tickets the agent has breached NRT on this day
    This means that the ticket has breached NRT on this day, even if it is now replied.
    The associated agent is the person who was assigned to the ticket at the time that the NRT breached."
  }

  dimension: zd_tickets_with_tpt_breach {
    hidden: yes
    label: "# ZD TPT Breach Tickets"
    group_label: "ZD SLA Breaches"
    type: number
    sql: ${TABLE}.zd_tickets_with_tpt_breach ;;
    description: "Number of tickets the agent has breached TPT on this day
    This means that the ticket has breached TPT on this day, even if it is now replied.
    The associated agent is the person who was assigned to the ticket at the time that the TPT breached."
  }

  dimension: zd_tickets_with_trt_breach {
    hidden: yes
    label: "# ZD TRT Breach Tickets"
    group_label: "ZD SLA Breaches"
    type: number
    sql: ${TABLE}.zd_tickets_with_trt_breach ;;
    description: "Number of tickets the agent has breached TRT on this day
    This means that the ticket has breached TRT on this day, even if it is now replied.
    The associated agent is the person who was assigned to the ticket at the time that the TRT breached."
  }

  dimension: zd_tickets_with_frt_still_unreplied {
    hidden: yes
    type: number
    sql: ${TABLE}.zd_tickets_with_frt_still_unreplied ;;
    description: "Number of tickets the agent is assigned to this day that have breached the FRT SLA (today or previously) and still not been replied to."
  }

  dimension: zd_tickets_with_nrt_still_unreplied {
    hidden: yes
    type: number
    sql: ${TABLE}.zd_tickets_with_nrt_still_unreplied ;;
    description: "Number of tickets the agent is assigned to this day that have breached the NRT SLA (today or previously) and still not been replied to."
  }

  dimension: zd_tickets_with_tpt_still_unsolved {
    hidden: yes
    type: number
    sql: ${TABLE}.zd_tickets_with_tpt_still_unsolved ;;
    description: "Number of tickets the agent is assigned to this day that have breached the TPT SLA (today or previously) and still not been solved."
  }

  dimension: zd_tickets_with_frt_still_unreplied_at_least_24_hours_after_breach {
    hidden: yes
    type: number
    sql: ${TABLE}.zd_tickets_with_frt_still_unreplied_at_least_24_hours_after_breach ;;
    description: "Number of tickets the agent is assigned to this day that have breached the FRT SLA on a previous day and still not been replied to."
  }

  dimension: zd_tickets_with_nrt_still_unreplied_at_least_24_hours_after_breach {
    hidden: yes
    type: number
    sql: ${TABLE}.zd_tickets_with_nrt_still_unreplied_at_least_24_hours_after_breach ;;
    description: "Number of tickets the agent is assigned to this day that have breached the NRT SLA on a previous day and still not been replied to."
  }

  dimension: zd_tickets_with_tpt_still_unsolved_at_least_24_hours_after_breach {
    hidden: yes
    type: number
    sql: ${TABLE}.zd_tickets_with_tpt_still_unsolved_at_least_24_hours_after_breach ;;
    description: "Number of tickets the agent is assigned to this day that have breached the TPT SLA on a previous day and still not been solved."
  }

  dimension: zd_escalations_to_zd {
    hidden: yes
    type: number
    sql: ${TABLE}.zd_escalations_to_zd ;;
    description: "Number of escalations to ZD tickets made by this agent on this day"
  }

  dimension: zd_escalations_to_jira {
    hidden: yes
    type: number
    sql: ${TABLE}.zd_escalations_to_jira ;;
    description: "Number of escalations to Jira issues made by this agent on this day"
  }

  dimension: zd_incorrect_escalations_to_zd {
    hidden: yes
    type: number
    sql: ${TABLE}.zd_incorrect_escalations_to_zd ;;
    description: "Number of escalations to ZD tickets that are declined (incorrect) made by this agent on this day"
  }

  dimension: zd_incorrect_escalations_to_jira {
    hidden: yes
    type: number
    sql: ${TABLE}.zd_incorrect_escalations_to_jira ;;
    description: "Number of escalations to Jira issues that are declined (incorrect) made by this agent on this day"
  }

  dimension: jira_issues_assigned {
    hidden: yes
    label: "# Issues Assigned"
    group_label: "Jira Actions"
    type: number
    sql: ${TABLE}.jira_issues_assigned ;;
    description: "Number of Jira issues the agent was assigned to on this day"
  }

  dimension: jira_issues_handled {
    hidden: yes
    label: "# Issues Handled"
    group_label: "Jira Actions"
    type: number
    sql: ${TABLE}.jira_issues_handled ;;
    description: "Number of Jira issues the agent handled on this day"
  }

  dimension: jira_csat_total {
    hidden: yes
    label: "Jira CSAT Total Score"
    group_label: "Jira CSAT"
    type: number
    sql: ${TABLE}.jira_csat_total ;;
    description: "Total score for Jira CSATs on this day"
  }

  dimension: jira_issues_with_csat {
    hidden: yes
    label: "# Issues with CSAT"
    group_label: "Jira CSAT"
    type: number
    sql: ${TABLE}.jira_issues_with_csat ;;
    description: "Number of Jira issues with a CSAT rating on this day"
  }

  dimension: jira_avg_csat_score_sma28 {
    hidden: yes
    label: "Avg Jira Daily CSAT Score SMA28"
    group_label: "Jira CSAT"
    type: number
    sql: ${TABLE}.jira_avg_csat_score_sma28 ;;
    description: "Average CSAT score of Jira issues for this agent over the past 28 days"
  }

  dimension: jira_issues_finally_resolved {
    hidden: yes
    label: "# Issues Resolved"
    group_label: "Jira Actions"
    type: number
    sql: ${TABLE}.jira_issues_finally_resolved ;;
    description: "Number of Jira issues resolved (and not reopened) on this day"
  }

  dimension: jira_handlings {
    hidden: yes
    label: "# Issue Handlings"
    group_label: "Jira Actions"
    type: number
    sql: ${TABLE}.jira_handlings ;;
    description: "Number of times the agent handled Jira tickets during this day"
  }

#}

}
