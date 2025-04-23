include: "../base/fact_ops_agent_activity_daily.view.lkml"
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
  dimension: zd_tickets_with_frt_falcon_flag {
    hidden: yes
    label: "# FRT Falcon Flag Tickets"
    group_label: "ZD Falcon Overdue Flags"
    type: number
    sql: case when dayofweek(${reporting_raw}) between 1 and 5 then ${zd_tickets_with_frt_still_unreplied} else 0 end ;;
    description: "Number of tickets the agent has had an FRT FLAG on this day. This is only relevant for business days (ie. not weekends).
    This means that the ticket has breached FRT and is still unreplied to. The day of the FRT breach and every day that the ticket remains unreplied at the end of the day will count as a flag towards the agent.
    The associated agent is the person who was assigned to the ticket at the end of the day that the flag happened.
    This is a subset of the Overdue Flags."
  }

  dimension: zd_tickets_with_nrt_falcon_flag {
    hidden: yes
    label: "# NRT Falcon Flag Tickets"
    group_label: "ZD Falcon Overdue Flags"
    type: number
    sql: case when dayofweek(${reporting_raw}) between 1 and 5 then ${zd_tickets_with_nrt_still_unreplied} else 0 end ;;
    description: "Number of tickets the agent has had an NRT FLAG on this day. This is only relevant for business days (ie. not weekends).
    This means that the ticket has breached NRT and is still unreplied to. The day of the NRT breach and every day that the ticket remains unreplied at the end of the day will count as a flag towards the agent.
    The associated agent is the person who was assigned to the ticket at the end of the day that the flag happened.
    This is a subset of the Overdue Flags."
  }

  dimension: zd_tickets_with_tpt_falcon_flag {
    hidden: yes
    label: "# TPT Falcon Flag Tickets"
    group_label: "ZD Falcon Overdue Flags"
    type: number
    sql: case when dayofweek(${reporting_raw}) between 1 and 5 then ${zd_tickets_with_tpt_still_unsolved} else 0 end ;;
    description: "Number of tickets the agent has had an TPT FLAG on this day. This is only relevant for business days (ie. not weekends).
    This means that the ticket has breached TPT and is still unsolved. The day of the TPT breach and every day that the ticket remains unsolved at the end of the day will count as a flag towards the agent.
    The associated agent is the person who was assigned to the ticket at the end of the day that the flag happened.
    This is a subset of the Overdue Flags."
  }

  dimension: zd_tickets_with_frt_falcon_reflag {
    hidden: yes
    label: "# FRT Falcon Reflag Tickets"
    group_label: "ZD Falcon Overdue Reflags"
    type: number
    sql: case when dayofweek(${reporting_raw}) between 1 and 5 then ${zd_tickets_with_frt_still_unreplied_at_least_24_hours_after_breach} else 0 end ;;
    description: "Number of times the agent has had an FRT REFLAG on this day. This is only relevant for business days (ie. not weekends).
    This means that the ticket breached FRT at least 24 hours ago and is still unreplied. Every day that the ticket remains unreplied will count as a flag towards the agent.
    The associated agent is the person who was assigned to the ticket at the end of the day that the flag happened."
  }

  dimension: zd_tickets_with_nrt_falcon_reflag {
    hidden: yes
    label: "# NRT Falcon Reflag Tickets"
    group_label: "ZD Falcon Overdue Reflags"
    type: number
    sql: case when dayofweek(${reporting_raw}) between 1 and 5 then ${zd_tickets_with_nrt_still_unreplied_at_least_24_hours_after_breach} else 0 end ;;
    description: "Number of times the agent has had an NRT REFLAG on this day.
    This means that the ticket breached NRT at least 24 hours ago and is still unreplied. Every day that the ticket remains unreplied will count as a flag towards the agent.
    The associated agent is the person who was assigned to the ticket at the end of the day that the flag happened."
  }

  dimension: zd_tickets_with_tpt_falcon_reflag {
    hidden: yes
    label: "# TPT Falcon Reflag Tickets"
    group_label: "ZD Falcon Overdue Reflags"
    type: number
    sql: case when dayofweek(${reporting_raw}) between 1 and 5 then ${zd_tickets_with_tpt_still_unsolved_at_least_24_hours_after_breach} else 0 end ;;
    description: "Number of tickets the agent has had a TPT REFLAG on this day.
    This means that the ticket breached TPT at least 24 hours ago and is still unsolved. Every day that the ticket remains unsolved will count as a flag towards the agent.
    The associated agent is the person who was assigned to the ticket at the end of the day that the flag happened."
  }

  dimension: zd_escalations {
    hidden: yes
    type: number
    sql: ${zd_escalations_to_zd} + ${zd_escalations_to_jira} ;;
    description: "Number of escalations made by this agent on this day"
  }

  dimension: zd_incorrect_escalations {
    hidden: yes
    type: number
    sql: ${zd_incorrect_escalations_to_zd} + ${zd_incorrect_escalations_to_jira} ;;
    description: "Number of escalations that are declined (incorrect) made by this agent on this day"
  }

  dimension: zd_tickets_solved_bucket {
    label: "ZD - # Tickets Solved Bucket"
    group_label: "Buckets"
    type: tier
    tiers: [1,5,10,20]
    style: integer
    sql: ${zd_tickets_solved} ;;
    description: "Bucketed number of ZD tickets solved this day"
  }

  dimension: zd_tickets_handled_bucket {
    label: "ZD - # Tickets Handled Bucket"
    group_label: "Buckets"
    type: tier
    tiers: [1,5,10,20]
    style: integer
    sql: ${zd_tickets_handled} ;;
    description: "Bucketed number of ZD tickets handled this day"
  }

  dimension: zd_avg_csat_score_bucket {
    label: "ZD - Avg CSAT Score Bucket"
    group_label: "Buckets"
    type: tier
    tiers: [3,4,4.5,5]
    style: interval
    sql: ${zd_avg_csat_score} ;;
    description: "Bucketed avg CSAT score for ZD tickets on this day"
  }

  dimension: zd_avg_csat_score_sma28_bucket {
    label: "ZD - SMA28 Avg CSAT Score Bucket"
    group_label: "Buckets"
    type: tier
    tiers: [3,4,4.5,5]
    style: interval
    sql: ${zd_avg_csat_score_sma28} ;;
    description: "Bucketed avg CSAT score for ZD tickets over the past 28 days"
  }

  dimension: zd_avg_aisat_score_bucket {
    label: "ZD - Avg AISAT Score Bucket"
    group_label: "Buckets"
    type: tier
    tiers: [3,4,4.5,5]
    style: interval
    sql: ${zd_avg_aisat_score} ;;
    description: "Bucketed avg AISAT score for ZD tickets on this day"
  }

  dimension: zd_avg_aisat_score_sma28_bucket {
    label: "ZD - SMA28 Avg AISAT Score Bucket"
    group_label: "Buckets"
    type: tier
    tiers: [3,4,4.5,5]
    style: interval
    sql: ${zd_avg_aisat_score_sma28} ;;
    description: "Bucketed avg AISAT score for ZD tickets over the past 28 days"
  }

  dimension: jira_avg_csat_score_sma28_bucket {
    label: "Jira - SMA28 Avg CSAT Score Bucket"
    group_label: "Buckets"
    type: tier
    tiers: [3,4,4.5,5]
    style: interval
    sql: ${jira_avg_csat_score_sma28} ;;
    description: "Bucketed avg CSAT score for Jira issues over the past 28 days"
  }

  dimension: jira_issues_solved_bucket {
    label: "Jira - # Issues Solved Bucket"
    group_label: "Buckets"
    type: tier
    tiers: [1,5,10,20]
    style: integer
    sql: ${jira_issues_finally_resolved} ;;
    description: "Bucketed number of Jira issues solved this day"
  }

  dimension: jira_tickets_handled_bucket {
    label: "Jira - # Issues Handled Bucket"
    group_label: "Buckets"
    type: tier
    tiers: [1,5,10,20]
    style: integer
    sql: ${jira_issues_handled} ;;
    description: "Bucketed number of Jira issues handled this day"
  }

  dimension: jira_tickets_handled_bucket {
    label: "Jira - # Issues Handled Bucket"
    group_label: "Buckets"
    type: tier
    tiers: [1,5,10,20]
    style: integer
    sql: ${jira_issues_assigned} ;;
    description: "Bucketed number of Jira issues handled this day"
  }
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

  measure: pct_zd_assigned_tickets_solved {
    label: "% Solved"
    group_label: "ZD Actions"
    type: number
    sql: ${sum_zd_tickets_solved} / nullif(${sum_zd_tickets_assigned}, 0) ;;
    description: "Percentage of tickets assigned to this agent that were solved by this agent"
    value_format_name: percent_2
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

  measure: sum_zd_tickets_with_aisat {
    label: "Total # Tickets with AISAT"
    group_label: "ZD AISAT"
    type: sum
    sql: ${zd_tickets_with_aisat} ;;
    description: "Number of tickets with AISAT evaluations"
  }

  measure: sum_zd_tickets_with_positive_aisat {
    label: "Total # Positive AISAT Tickets"
    type: sum
    sql: ${zd_tickets_with_positive_aisat} ;;
    description: "Number of tickets with positive AISAT evaluations"
    group_label: "ZD AISAT"
  }

  measure: sum_zd_tickets_with_neutral_aisat {
    label: "Total # Neutral AISAT Tickets"
    group_label: "ZD AISAT"
    type: sum
    sql: ${zd_tickets_with_neutral_aisat} ;;
    description: "Number of tickets with neutral AISAT evaluations"
  }

  measure: sum_zd_tickets_with_negative_aisat {
    label: "Total # Negative AISAT Tickets"
    group_label: "ZD AISAT"
    type: sum
    sql: ${zd_tickets_with_negative_aisat} ;;
    description: "Number of tickets with negative AISAT evaluations"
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

  measure: sum_zd_aisat_total {
    type: sum
    hidden: yes
    sql: ${zd_aisat_total} ;;
    description: "Total of AISAT score for this agent"
    group_label: "ZD AISAT"
  }

  measure: sum_zd_qa_score_total {
    type: sum
    sql: ${zd_qa_score_total} ;;
    hidden: yes
    description: "Total of QA scores for this agent"
    group_label: "ZD QA"
  }

  measure: avg_zd_csat_score {
    label: "Avg ZD CSAT Score"
    group_label: "ZD CSAT"
    type: number
    sql: ${sum_zd_csat_total}/nullif(${sum_zd_tickets_with_csat}, 0) ;;
    description: "Average Zendesk CSAT score"
    value_format_name: decimal_2
  }

  measure: avg_zd_aisat_score {
    label: "Avg ZD AISAT Score"
    group_label: "ZD AISAT"
    type: number
    sql: ${sum_zd_aisat_total}/nullif(${sum_zd_tickets_with_aisat}, 0) ;;
    description: "Average Zendesk AISAT score"
    value_format_name: decimal_2
  }

  measure: avg_zd_qa_score {
    label: "Avg QA Score"
    group_label: "ZD QA"
    type: number
    sql: ${sum_zd_qa_score_total}/nullif(${sum_zd_tickets_with_qa}, 0) ;;
    description: "Average Zendesk QA score"
    value_format_name: decimal_2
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

  measure: sum_zd_frt_fulfillments {
    label: "Total # FRT Fulfillments"
    group_label: "ZD SLA Fulfillments"
    type: sum
    sql: ${zd_frt_fulfillments} ;;
    description: "Total number of FRT fulfillments by the agent"
  }

  measure: sum_zd_nrt_fulfillments {
    label: "Total # NRT Fulfillments"
    group_label: "ZD SLA Fulfillments"
    type: sum
    sql: ${zd_nrt_fulfillments} ;;
    description: "Total number of NRT breaches by the agent"
  }

  measure: sum_zd_tpt_fulfillments {
    label: "Total # TPT Fulfillments"
    group_label: "ZD SLA Fulfillments"
    type: sum
    sql: ${zd_tpt_fulfillments} ;;
    description: "Total number of TPT breaches by the agent"
  }

  measure: sum_zd_trt_fulfillments {
    label: "Total # TRT Fulfillments"
    group_label: "ZD SLA Fulfillments"
    type: sum
    sql: ${zd_trt_fulfillments} ;;
    description: "Total number of TRT breaches by the agent"
  }

  measure: sum_zd_frt_breached_fulfillments {
    label: "Total # FRT Breached Responses"
    group_label: "ZD SLA Breaches"
    type: sum
    sql: ${zd_frt_breached_fulfillments} ;;
    description: "Total number of FRT responses by the agent that they breached"
  }

  measure: sum_zd_nrt_breached_fulfillments {
    label: "Total # NRT Breached Responses"
    group_label: "ZD SLA Breaches"
    type: sum
    sql: ${zd_nrt_breached_fulfillments} ;;
    description: "Total number of NRT responses by the agent that they breached"
  }

  measure: sum_zd_total_business_seconds_used_to_fulfill_frt {
    label: "Total ZD FRT Business Seconds"
    group_label: "ZD Metric Times"
    type: sum
    sql: ${zd_total_business_seconds_used_to_fulfill_frt} ;;
    description: "Total number of business seconds used to fulfill FRT across all tickets"
    hidden: yes
  }

  measure: sum_zd_total_business_seconds_used_to_fulfill_nrt {
    label: "Total ZD NRT Business Seconds"
    group_label: "ZD Metric Times"
    type: sum
    sql: ${zd_total_business_seconds_used_to_fulfill_nrt} ;;
    description: "Total number of business seconds used to fulfill NRT across all tickets"
    hidden: yes
  }

  measure: sum_zd_total_business_seconds_used_to_fulfill_tpt {
    label: "Total ZD TPT Business Seconds"
    group_label: "ZD Metric Times"
    type: sum
    sql: ${zd_total_business_seconds_used_to_fulfill_tpt} ;;
    description: "Total number of business seconds used to fulfill TPT across all tickets"
    hidden: yes
  }

  measure: sum_zd_total_business_seconds_used_to_fulfill_trt {
    label: "Total ZD TRT Business Seconds"
    group_label: "ZD Metric Times"
    type: sum
    sql: ${zd_total_business_seconds_used_to_fulfill_trt} ;;
    description: "Total number of business seconds used to fulfill TRT across all tickets"
    hidden: yes
  }

  measure: sum_zd_public_comments {
    label: "Total # Public Comments"
    group_label: "ZD Comments"
    type: sum
    sql: ${zd_public_comments} ;;
    description: "Total number of public comments by the agent"
  }

  measure: sum_zd_internal_comments {
    label: "Total # Internal Comments"
    group_label: "ZD Comments"
    type: sum
    sql: ${zd_internal_comments} ;;
    description: "Total number of internal comments by the agent"
  }

  measure: sum_zd_tickets_with_frt_falcon_reflag_daily_drilldown {
    label: "Total # FRT Falcon Reflag Tickets (Daily drilldown)"
    group_label: "ZD Falcon Overdue Reflags (Daily drilldown)"
    type: sum
    sql: ${zd_tickets_with_frt_falcon_reflag} ;;
    description: "Total number of times the agent has had an FRT Falcon reflag. A reflag means that our Falcon controls have already flagged this ticket and it is still unreplied.
    eg. day 0 the FRT is breached and is flagged by Falcon, day 1 the ticket is still unreplied and is REFLAGGED. Every day that the FRT is still unfulfilled from day 1 onwards is a reflag.
    The associated agent is the person assigned to the ticket at the end of the day that the reflag happens."
    link: {
      label: "View Tickets with FRT Unreplied Reflags"
      url: "/explore/zendesk/zendesk_support_deel__daily_activity?fields=zendesk_support_deel__daily_activity.calendar_date_date,zendesk_support_deel__daily_activity.ticket_link,zendesk_support_deel__daily_activity.assigned_agent,zendesk_support_deel__daily_activity.frt_falcon_flags,zendesk_support_deel__daily_activity.nrt_falcon_flags,zendesk_support_deel__daily_activity.tpt_falcon_flags&f[zendesk_support_deel__daily_activity.assigned_agent]={{ agent_name._value }}&f[zendesk_support_deel__daily_activity.calendar_date_date]={{ reporting_date._value }}&f[zendesk_support_deel__daily_activity.frt_falcon_flags]=%3E%3D2&sorts=zendesk_support_deel__daily_activity.frt_falcon_flags+asc"
    }
  }

  measure: sum_zd_tickets_with_nrt_falcon_reflag_daily_drilldown {
    label: "Total # NRT Falcon Reflag Tickets (Daily drilldown)"
    group_label: "ZD Falcon Overdue Reflags (Daily drilldown)"
    type: sum
    sql: ${zd_tickets_with_nrt_falcon_reflag} ;;
    description: "Total number of times the agent has had an NRT Falcon reflag. A reflag means that our Falcon controls have already flagged this ticket and it is still unreplied.
    eg. day 0 the NRT is breached and is flagged by Falcon, day 1 the ticket is still unreplied and is REFLAGGED. Every day that the NRT is still unfulfilled from day 1 onwards is a reflag.
    The associated agent is the person assigned to the ticket at the end of the day that the reflag happens."
    link: {
      label: "View Tickets with NRT Unreplied Reflags"
      url: "/explore/zendesk/zendesk_support_deel__daily_activity?fields=zendesk_support_deel__daily_activity.calendar_date_date,zendesk_support_deel__daily_activity.ticket_link,zendesk_support_deel__daily_activity.assigned_agent,zendesk_support_deel__daily_activity.frt_falcon_flags,zendesk_support_deel__daily_activity.nrt_falcon_flags,zendesk_support_deel__daily_activity.tpt_falcon_flags&f[zendesk_support_deel__daily_activity.assigned_agent]={{ agent_name._value }}&f[zendesk_support_deel__daily_activity.calendar_date_date]={{ reporting_date._value }}&f[zendesk_support_deel__daily_activity.nrt_falcon_flags]=%3E%3D2&sorts=zendesk_support_deel__daily_activity.nrt_falcon_flags+asc"
    }
  }

  measure: sum_zd_tickets_with_tpt_falcon_reflag_daily_drilldown {
    label: "Total # TPT Falcon Reflag Tickets (Daily drilldown)"
    group_label: "ZD Falcon Overdue Reflags (Daily drilldown)"
    type: sum
    sql: ${zd_tickets_with_tpt_falcon_reflag} ;;
    description: "Total number of times the agent has had an TPT Falcon reflag. A reflag means that our Falcon controls have already flagged this ticket and it is still unreplied.
    eg. day 0 the TPT is breached and is flagged by Falcon, day 1 the ticket is still unreplied and is REFLAGGED. Every day that the TPT is still unfulfilled from day 1 onwards is a reflag.
    The associated agent is the person assigned to the ticket at the end of the day that the reflag happens."
    link: {
      label: "View Tickets with TPT Unsolved Reflags"
      url: "/explore/zendesk/zendesk_support_deel__daily_activity?fields=zendesk_support_deel__daily_activity.calendar_date_date,zendesk_support_deel__daily_activity.ticket_link,zendesk_support_deel__daily_activity.assigned_agent,zendesk_support_deel__daily_activity.frt_falcon_flags,zendesk_support_deel__daily_activity.nrt_falcon_flags,zendesk_support_deel__daily_activity.tpt_falcon_flags&f[zendesk_support_deel__daily_activity.assigned_agent]={{ agent_name._value }}&f[zendesk_support_deel__daily_activity.calendar_date_date]={{ reporting_date._value }}&&f[zendesk_support_deel__daily_activity.tpt_falcon_flags]=%3E%3D2&sorts=zendesk_support_deel__daily_activity.tpt_falcon_flags+asc"
    }
  }

  measure: sum_zd_tickets_with_frt_falcon_flag_daily_drilldown {
    label: "Total # FRT Falcon Flag Tickets (Daily drilldown)"
    group_label: "ZD Falcon Overdue Flags (Daily drilldown)"
    type: sum
    sql: ${zd_tickets_with_frt_falcon_flag} ;;
    description: "Total number of times the agent has had an FRT Falcon flag. This means the FRT breached.
    This measure sums the total tickets with this flag.
    eg. day 0 the FRT is breached and is FLAGGED by Falcon. Every day that the FRT is still unfulfilled from day 0 onwards is a flag.
    The associated agent is the person assigned to the ticket at the end of the day that the flag happens."
    link: {
      label: "View Tickets with FRT Unreplied Flags"
      url: "/explore/zendesk/zendesk_support_deel__daily_activity?fields=zendesk_support_deel__daily_activity.calendar_date_date,zendesk_support_deel__daily_activity.ticket_link,zendesk_support_deel__daily_activity.assigned_agent,zendesk_support_deel__daily_activity.frt_falcon_flags,zendesk_support_deel__daily_activity.nrt_falcon_flags,zendesk_support_deel__daily_activity.tpt_falcon_flags&f[zendesk_support_deel__daily_activity.assigned_agent]={{ agent_name._value }}&f[zendesk_support_deel__daily_activity.calendar_date_date]={{ reporting_date._value }}&f[zendesk_support_deel__daily_activity.frt_falcon_flags]=%3E%3D1&sorts=zendesk_support_deel__daily_activity.frt_falcon_flags+asc"
    }
  }

  measure: sum_zd_tickets_with_nrt_falcon_flag_daily_drilldown {
    label: "Total # NRT Falcon Flag Tickets (Daily drilldown)"
    group_label: "ZD Falcon Overdue Flags (Daily drilldown)"
    type: sum
    sql: ${zd_tickets_with_nrt_falcon_flag} ;;
    description: "Total number of times the agent has had an NRT Falcon flag. This means the NRT breached.
    This measure sums the total tickets with this flag.
    eg. day 0 the NRT is breached and is FLAGGED by Falcon. Every day that the NRT is still unfulfilled from day 0 onwards is a flag.
    The associated agent is the person assigned to the ticket at the end of the day that the flag happens."
    link: {
      label: "View Tickets with NRT Unreplied Flags"
      url: "/explore/zendesk/zendesk_support_deel__daily_activity?fields=zendesk_support_deel__daily_activity.calendar_date_date,zendesk_support_deel__daily_activity.ticket_link,zendesk_support_deel__daily_activity.assigned_agent,zendesk_support_deel__daily_activity.frt_falcon_flags,zendesk_support_deel__daily_activity.nrt_falcon_flags,zendesk_support_deel__daily_activity.tpt_falcon_flags&f[zendesk_support_deel__daily_activity.assigned_agent]={{ agent_name._value }}&f[zendesk_support_deel__daily_activity.calendar_date_date]={{ reporting_date._value }}&f[zendesk_support_deel__daily_activity.nrt_falcon_flags]=%3E%3D1&sorts=zendesk_support_deel__daily_activity.nrt_falcon_flags+asc"
    }
  }

  measure: sum_zd_tickets_with_tpt_falcon_flag_daily_drilldown {
    label: "Total # TPT Falcon Flag Tickets (Daily drilldown)"
    group_label: "ZD Falcon Overdue Flags (Daily drilldown)"
    type: sum
    sql: ${zd_tickets_with_tpt_falcon_flag} ;;
    description: "Total number of times the agent has had an TPT Falcon flag. This means the TPT breached.
    This measure sums the total tickets with this flag.
    eg. day 0 the TPT is breached and is FLAGGED by Falcon. Every day that the TPT is still unfulfilled from day 0 onwards is a flag.
    The associated agent is the person assigned to the ticket at the end of the day that the flag happens."
    link: {
      label: "View Tickets with TPT Unsolved Flags"
      url: "/explore/zendesk/zendesk_support_deel__daily_activity?fields=zendesk_support_deel__daily_activity.calendar_date_date,zendesk_support_deel__daily_activity.ticket_link,zendesk_support_deel__daily_activity.assigned_agent,zendesk_support_deel__daily_activity.frt_falcon_flags,zendesk_support_deel__daily_activity.nrt_falcon_flags,zendesk_support_deel__daily_activity.tpt_falcon_flags&f[zendesk_support_deel__daily_activity.assigned_agent]={{ agent_name._value }}&f[zendesk_support_deel__daily_activity.calendar_date_date]={{ reporting_date._value }}&&f[zendesk_support_deel__daily_activity.tpt_falcon_flags]=%3E%3D1&sorts=zendesk_support_deel__daily_activity.tpt_falcon_flags+asc"
    }
  }

  measure: sum_zd_tickets_with_frt_falcon_reflag {
    label: "Total # FRT Falcon Reflag Tickets"
    group_label: "ZD Falcon Overdue Reflags"
    type: sum
    sql: ${zd_tickets_with_frt_falcon_reflag} ;;
    description: "Total number of times the agent has had an FRT Falcon reflag. A reflag means that our Falcon controls have already flagged this ticket and it is still unreplied.
    eg. day 0 the FRT is breached and is flagged by Falcon, day 1 the ticket is still unreplied and is REFLAGGED. Every day that the FRT is still unfulfilled from day 1 onwards is a reflag.
    The associated agent is the person assigned to the ticket at the end of the day that the reflag happens."
  }

  measure: sum_zd_tickets_with_nrt_falcon_reflag {
    label: "Total # NRT Falcon Reflag Tickets"
    group_label: "ZD Falcon Overdue Reflags"
    type: sum
    sql: ${zd_tickets_with_nrt_falcon_reflag} ;;
    description: "Total number of times the agent has had an NRT Falcon reflag. A reflag means that our Falcon controls have already flagged this ticket and it is still unreplied.
    eg. day 0 the NRT is breached and is flagged by Falcon, day 1 the ticket is still unreplied and is REFLAGGED. Every day that the NRT is still unfulfilled from day 1 onwards is a reflag.
    The associated agent is the person assigned to the ticket at the end of the day that the reflag happens."
  }

  measure: sum_zd_tickets_with_tpt_falcon_reflag {
    label: "Total # TPT Falcon Reflag Tickets"
    group_label: "ZD Falcon Overdue Reflags"
    type: sum
    sql: ${zd_tickets_with_tpt_falcon_reflag} ;;
    description: "Total number of times the agent has had an TPT Falcon reflag. A reflag means that our Falcon controls have already flagged this ticket and it is still unreplied.
    eg. day 0 the TPT is breached and is flagged by Falcon, day 1 the ticket is still unreplied and is REFLAGGED. Every day that the TPT is still unfulfilled from day 1 onwards is a reflag.
    The associated agent is the person assigned to the ticket at the end of the day that the reflag happens."
  }

  measure: sum_zd_tickets_with_frt_falcon_flag {
    label: "Total # FRT Falcon Flag Tickets"
    group_label: "ZD Falcon Overdue Flags"
    type: sum
    sql: ${zd_tickets_with_frt_falcon_flag} ;;
    description: "Total number of times the agent has had an FRT Falcon flag. This means the FRT breached.
    This measure sums the total tickets with this flag.
    eg. day 0 the FRT is breached and is FLAGGED by Falcon. Every day that the FRT is still unfulfilled from day 0 onwards is a flag.
    The associated agent is the person assigned to the ticket at the end of the day that the flag happens."
  }

  measure: sum_zd_tickets_with_nrt_falcon_flag {
    label: "Total # NRT Falcon Flag Tickets"
    group_label: "ZD Falcon Overdue Flags"
    type: sum
    sql: ${zd_tickets_with_nrt_falcon_flag} ;;
    description: "Total number of times the agent has had an NRT Falcon flag. This means the NRT breached.
    This measure sums the total tickets with this flag.
    eg. day 0 the NRT is breached and is FLAGGED by Falcon. Every day that the NRT is still unfulfilled from day 0 onwards is a flag.
    The associated agent is the person assigned to the ticket at the end of the day that the flag happens."
  }

  measure: sum_zd_tickets_with_tpt_falcon_flag {
    label: "Total # TPT Falcon Flag Tickets"
    group_label: "ZD Falcon Overdue Flags"
    type: sum
    sql: ${zd_tickets_with_tpt_falcon_flag} ;;
    description: "Total number of times the agent has had an TPT Falcon flag. This means the TPT breached.
    This measure sums the total tickets with this flag.
    eg. day 0 the TPT is breached and is FLAGGED by Falcon. Every day that the TPT is still unfulfilled from day 0 onwards is a flag.
    The associated agent is the person assigned to the ticket at the end of the day that the flag happens."
  }


  measure: sum_zd_tickets_with_frt_still_unreplied_at_least_24_hours_after_breach {
    hidden: yes
    type: sum
    sql: ${zd_tickets_with_frt_still_unreplied_at_least_24_hours_after_breach} ;;
    description: "Total number of times the agent has had an FRT Falcon reflag. A reflag means that our Falcon controls have already flagged this ticket and it is still unreplied.
    eg. day 0 the FRT is breached and is flagged by Falcon, day 1 the ticket is still unreplied and is REFLAGGED. Every day that the FRT is still unfulfilled from day 1 onwards is a reflag.
    The associated agent is the person assigned to the ticket at the end of the day that the reflag happens."
  }

  measure: sum_zd_tickets_with_nrt_still_unreplied_at_least_24_hours_after_breach {
    hidden: yes
    type: sum
    sql: ${zd_tickets_with_nrt_still_unreplied_at_least_24_hours_after_breach} ;;
    description: "Total number of times the agent has had an NRT Falcon reflag. A reflag means that our Falcon controls have already flagged this ticket and it is still unreplied.
    eg. day 0 the NRT is breached and is flagged by Falcon, day 1 the ticket is still unreplied and is REFLAGGED. Every day that the NRT is still unfulfilled from day 1 onwards is a reflag.
    The associated agent is the person assigned to the ticket at the end of the day that the reflag happens."
  }

  measure: sum_zd_tickets_with_tpt_still_unsolved_at_least_24_hours_after_breach {
    hidden: yes
    type: sum
    sql: ${zd_tickets_with_tpt_still_unsolved_at_least_24_hours_after_breach} ;;
    description: "Total number of times the agent has had an TPT Falcon reflag. A reflag means that our Falcon controls have already flagged this ticket and it is still unreplied.
    eg. day 0 the TPT is breached and is flagged by Falcon, day 1 the ticket is still unreplied and is REFLAGGED. Every day that the TPT is still unfulfilled from day 1 onwards is a reflag.
    The associated agent is the person assigned to the ticket at the end of the day that the reflag happens."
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

  measure: pct_jira_assigned_issues_solved {
    label: "% Solved"
    group_label: "Jira Actions"
    type: number
    sql: ${sum_jira_issues_finally_resolved} / nullif(${sum_jira_handlings}, 0) ;;
    description: "Percentage of issues assigned to this agent that were solved by this agent"
    value_format_name: percent_2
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

  measure: pct_zd_tickets_with_positive_aisat {
    label: "% ZD Tickets with Positive AISAT"
    type: number
    value_format_name: percent_2
    sql: ${sum_zd_tickets_with_positive_aisat}/nullif(${sum_zd_tickets_with_aisat}, 0) ;;
    description: "Percentage of ZD tickets with AISAT that were positive (scored 4 or 5)"
    group_label: "ZD AISAT"
  }

  measure: pct_zd_tickets_with_negative_aisat {
    label: "% ZD Tickets with Negative AISAT"
    type: number
    value_format_name: percent_2
    sql: ${sum_zd_tickets_with_negative_aisat}/nullif(${sum_zd_tickets_with_aisat}, 0) ;;
    description: "Percentage of ZD tickets with AISAT that were negative (scored 1 or 2)"
    group_label: "ZD AISAT"
  }

  measure: pct_zd_frt_breached_responses {
    label: "% ZD FRT Responses with SLA Breach"
    type: number
    value_format_name: percent_2
    sql: ${sum_zd_frt_breached_fulfillments}/nullif(${sum_zd_frt_fulfillments}, 0) ;;
    description: "Percentage of ZD replies with FRT SLA breach"
    group_label: "ZD SLA Breaches"
  }

  measure: pct_zd_nrt_breached_responses {
    label: "% ZD NRT Responses with SLA Breach"
    type: number
    value_format_name: percent_2
    sql: ${sum_zd_nrt_breached_fulfillments}/nullif(${sum_zd_nrt_fulfillments}, 0) ;;
    description: "Percentage of ZD replies with NRT SLA breach"
    group_label: "ZD SLA Breaches"
  }

  measure: pct_zd_frt_adhered_responses {
    label: "% ZD FRT Response Adherence"
    type: number
    value_format_name: percent_2
    sql: 1- ${pct_zd_frt_breached_responses} ;;
    description: "Percentage of ZD replies with FRT SLA adhered to"
    group_label: "ZD SLA Fulfillments"
  }

  measure: pct_zd_nrt_adhered_responses {
    label: "% ZD NRT Response Adherence"
    type: number
    value_format_name: percent_2
    sql: 1- ${pct_zd_nrt_breached_responses} ;;
    description: "Percentage of ZD replies with NRT SLA adhered to"
    group_label: "ZD SLA Fulfillments"
  }

  measure: avg_business_seconds_used_to_fulfill_zd_frt {
    label: "Avg FRT (Business Seconds)"
    type: number
    value_format_name: decimal_2
    sql: ${sum_zd_total_business_seconds_used_to_fulfill_frt}/nullif(${sum_zd_frt_fulfillments}, 0) ;;
    description: "Average first reply time in business seconds on replies sent by the agent"
    group_label: "ZD Metric Times"
  }

  measure: avg_business_seconds_used_to_fulfill_zd_nrt {
    label: "Avg NRT (Business Seconds)"
    type: number
    value_format_name: decimal_2
    sql: ${sum_zd_total_business_seconds_used_to_fulfill_nrt}/nullif(${sum_zd_nrt_fulfillments}, 0) ;;
    description: "Average next reply time in business seconds on replies sent by the agent"
    group_label: "ZD Metric Times"
  }

  measure: avg_business_minutes_used_to_fulfill_zd_frt {
    label: "Avg FRT (Business Minutes)"
    type: number
    value_format_name: decimal_2
    sql: ${avg_business_seconds_used_to_fulfill_zd_frt}/60.0 ;;
    description: "Average next reply time in business minutes on replies sent by the agent"
    group_label: "ZD Metric Times"
  }

  measure: avg_business_minutes_used_to_fulfill_zd_nrt {
    label: "Avg NRT (Business Minutes)"
    type: number
    value_format_name: decimal_2
    sql: ${avg_business_seconds_used_to_fulfill_zd_nrt}/60.0 ;;
    description: "Average next reply time in business minutes on replies sent by the agent"
    group_label: "ZD Metric Times"
  }

  measure: avg_business_hours_used_to_fulfill_zd_frt {
    label: "Avg FRT (Business Hours)"
    type: number
    value_format_name: decimal_2
    sql: ${avg_business_seconds_used_to_fulfill_zd_frt}/3600.0 ;;
    description: "Average next reply time in business hours on replies sent by the agent"
    group_label: "ZD Metric Times"
  }

  measure: avg_business_hours_used_to_fulfill_zd_nrt {
    label: "Avg NRT (Business Hours)"
    type: number
    value_format_name: decimal_2
    sql: ${avg_business_seconds_used_to_fulfill_zd_nrt}/3600.0 ;;
    description: "Average next reply time in business hours on replies sent by the agent"
    group_label: "ZD Metric Times"
  }

  measure: sum_zd_escalations_to_zd {
    label: "Total # Escalations to ZD"
    group_label: "ZD Escalations"
    type: sum
    sql: ${zd_escalations_to_zd} ;;
    description: "Number of escalations made from Zendesk tickets to other Zendesk tickets"
  }

  measure: sum_zd_incorrect_escalations_to_zd {
    label: "Total # Incorrect Escalations to ZD"
    group_label: "ZD Escalations"
    type: sum
    sql: ${zd_incorrect_escalations_to_zd} ;;
    description: "Number of incorrect escalations made from Zendesk tickets to other Zendesk tickets"
  }

  measure: sum_zd_escalations_to_jira {
    label: "Total # Escalations to Jira"
    group_label: "ZD Escalations"
    type: sum
    sql: ${zd_escalations_to_jira} ;;
    description: "Number of escalations made from Zendesk tickets to Jira"
  }

  measure: sum_zd_incorrect_escalations_to_jira {
    label: "Total # Incorrect Escalations to Jira"
    group_label: "ZD Escalations"
    type: sum
    sql: ${zd_incorrect_escalations_to_jira} ;;
    description: "Number of escalations made from Zendesk tickets to Jira"
  }

  measure: sum_zd_escalations {
    label: "Total # Escalations"
    group_label: "ZD Escalations"
    type: sum
    sql: ${zd_escalations} ;;
    description: "Number of escalations made from Zendesk tickets to Jira or Zendesk"
  }

  measure: sum_zd_incorrect_escalations {
    label: "Total # Incorrect Escalations"
    group_label: "ZD Escalations"
    type: sum
    sql: ${zd_incorrect_escalations} ;;
    description: "Number of incorrect escalations made from Zendesk tickets to Jira or Zendesk"
  }

  measure: pct_assigned_tickets_escalated {
    label: "Escalation Rate"
    group_label: "ZD Escalations"
    type: number
    sql: ${sum_zd_escalations} / nullif(${sum_zd_tickets_assigned}, 0);;
    description: "Proportion of tickets assigned to the agent that were escalated by the agent."
    value_format_name: percent_2
  }

  measure: pct_incorrect_escalations {
    label: "Incorrect Escalation Rate"
    group_label: "ZD Escalations"
    type: number
    sql: ${sum_zd_incorrect_escalations} / nullif(${sum_zd_escalations}, 0);;
    description: "Proportion of escalations by the agent that were incorrect"
    value_format_name: percent_2
  }

  measure: count_distinct_zd_agents {
    label: "ZD Agent Count"
    group_label: "Agent Count"
    type: count_distinct
    sql: ${zendesk_user_id} ;;
    description: "Unique count of Zendesk Agents"
  }

  measure: count_distinct_jira_agents {
    label: "Jira Agent Count"
    group_label: "Agent Count"
    type: count_distinct
    sql: ${jira_user_id} ;;
    description: "Unique count of Jira Agents"
  }

  measure: pct_zd_assigned_tickets_solved {
    label: "% Resolved"
    group_label: "Jira Actions"
    type: number
    sql: ${sum_jira_issues_finally_resolved} / nullif(${sum_jira_issues_assigned}, 0) ;;
    description: "Percentage of issues assigned to this agent that were solved by this agent"
    value_format_name: percent_2
  }

  measure: sum_jira_issues_with_csat {
    label: "Total # Issues with CSAT"
    group_label: "Jira CSAT"
    type: sum
    sql: ${jira_issues_with_csat} ;;
    description: "Number of issues with CSAT evaluations"
  }

  measure: sum_jira_csat_total {
    type: sum
    hidden: yes
    sql: ${jira_csat_total} ;;
    description: "Total of Jira CSAT score for this agent"
    group_label: "Jira CSAT"
  }

  measure: avg_jira_csat_score {
    label: "Avg Jira CSAT Score"
    group_label: "Jira CSAT"
    type: number
    sql: ${sum_jira_csat_total}/nullif(${sum_jira_issues_with_csat}, 0) ;;
    description: "Average Zendesk CSAT score"
    value_format_name: decimal_2
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
