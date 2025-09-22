include: "../base/zendesk_support_deel__agent_tickets_daily_activity.view.lkml"
view: +zendesk_support_deel__agent_tickets_daily_activity {

############
#---SETS---#
############

#{
  set: ticket_details {
    fields: [
      ticket_id,
      tickets.via_channel_category,
    ]
  }

  set: csat_details {
    fields: [
      agent.email,
      ticket_id,
      sum_tickets_with_csat,
      sum_tickets_with_positive_csat,
      sum_tickets_with_negative_csat,
      avg_csat_score
    ]
  }

  set: aisat_details {
    fields: [
      agent.email,
      ticket_id,
      sum_tickets_with_aisat,
      sum_tickets_with_positive_aisat,
      sum_tickets_with_negative_aisat,
      avg_aisat_score
    ]
  }

  set: sla_details {
    fields: [
      agent.email,
      ticket_id,
      sum_frt_breaches,
      sum_nrt_breaches,
      sum_tpt_breaches,
      sum_trt_breaches,
      sum_frt_sla_fulfillments,
      sum_nrt_sla_fulfillments,
      sum_tpt_sla_fulfillments,
      sum_trt_sla_fulfillments
    ]
  }

  set: comment_details {
    fields: [
      agent.email,
      ticket_id,
      sum_public_comments,
      sum_internal_comments
    ]
  }

  set: metric_details {
    fields: [
      agent.email,
      ticket_id,
      avg_business_minutes_used_to_fulfill_frt,
      avg_business_minutes_used_to_fulfill_nrt,
      avg_business_hours_used_to_fulfill_frt,
      avg_business_hours_used_to_fulfill_nrt
    ]
  }

  set: escalation_details {
    fields: [
      agent.email,
      ticket_id,
      sum_escalations,
      sum_incorrect_escalations,
      count_tickets_assigned_to_agent,
      pct_assigned_tickets_escalated,
      pct_incorrect_escalations
    ]
  }
#}


################
#--DIMENSIONS--#
################

#{

dimension_group: cohort_since_today {
    label: "Since Agent Cohort"
    group_label: "Agent Cohort"
    type: duration
    intervals: [day, week, month]
    sql_start: ${agent_cohort} ;;
    sql_end: current_date() ;;
    description: "Time since the agent cohort date"
  }

  dimension_group: cohort_flag_since_today {
    label: "Since Agent Cohort Flag"
    group_label: "Agent Cohort"
    type: duration
    intervals: [day, week, month]
    sql_start: ${agent_cohort_starting_flag} ;;
    sql_end: current_date() ;;
    description: "Time since the 4-week training completion flag"
  }

  dimension_group: cohort_vs_reporting_date {
    label: "Cohort vs Reporting Date"
    group_label: "Agent Cohort"
    type: duration
    intervals: [day, week, month]
    sql_start: ${agent_cohort} ;;
    sql_end: ${reporting_date_date} ;;
    description: "Time between agent cohort and reporting_date"
  }

  dimension_group: cohort_flag_vs_reporting_date {
    label: "Cohort Flag vs Reporting Date"
    group_label: "Agent Cohort"
    type: duration
    intervals: [day, week, month]
    sql_start: ${agent_cohort_starting_flag} ;;
    sql_end: ${reporting_date_date} ;;
    description: "Time between agent cohort starting flag and reporting_date"
  }

#}

#################
#--- MEASURES ---#
#################

#{

  measure: sum_times_handled_by_agent {
    label: "Total # Ticket Handlings"
    group_label: "ZD Actions"
    type: sum
    sql: ${times_handled_by_agent} ;;
    description: "Number of times the agent handled Zendesk tickets"
    drill_fields: [ticket_details*]
  }

  measure: sum_times_assigned_to_agent {
    label: "Total # Tickets Assigned"
    group_label: "ZD Actions"
    type: sum
    sql: ${times_assigned_to_agent} ;;
    description: "Number of times the agent has been assigned to tickets"
    drill_fields: [ticket_details*]
  }

  measure: count_tickets_assigned_to_agent {
    label: "Distinct # Tickets Assigned"
    group_label: "ZD Actions"
    type: count_distinct
    sql: ${ticket_id} ;;
    filters: [times_assigned_to_agent: "> 0"]
    description: "Number of tickets the agent has been assigned to"
    drill_fields: [ticket_details*]
  }

  measure: sum_times_solved_by_agent {
    label: "Total # Tickets Solved"
    group_label: "ZD Actions"
    type: sum
    sql: ${times_solved_by_agent} ;;
    description: "Number of times tickets are solved by the agent, even if they're reopened"
    drill_fields: [ticket_details*]
  }

  measure: sum_productivity_actions_by_agent {
    label: "Total # Productivity Actions"
    group_label: "ZD Actions"
    type: sum
    sql: ${productivity_actions_by_agent} ;;
    description: "Number of productivity actions by the agent"
    drill_fields: [ticket_details*]
  }

  measure: count_tickets_solved_by_agent {
    label: "Distinct # Tickets Solved and Not Reopened"
    group_label: "ZD Actions"
    type: count_distinct
    sql: ${ticket_id} ;;
    filters: [was_finally_solved_by_agent: "yes"]
    description: "Number of tickets solved by the agent (and not reopened again)"
    drill_fields: [ticket_details*]
  }

  measure: pct_assigned_tickets_solved {
    label: "% Solved"
    group_label: "ZD Actions"
    type: number
    sql: ${count_tickets_solved_by_agent} / nullif(${count_tickets_assigned_to_agent}, 0) ;;
    description: "Percentage of tickets assigned to this agent that were solved by this agent"
    value_format_name: percent_2
    drill_fields: [ticket_details*]
  }

  measure: sum_tickets_with_csat {
    label: "Total # Tickets with CSAT"
    group_label: "ZD CSAT"
    type: count_distinct
    sql: ${ticket_id} ;;
    filters: [has_csat: "yes"]
    description: "Number of tickets with CSAT evaluations"
    drill_fields: [csat_details*]
  }

  measure: sum_tickets_with_positive_csat {
    label: "Total # Positive CSAT Tickets"
    type: count_distinct
    sql: ${ticket_id} ;;
    filters: [has_positive_csat: "yes"]
    description: "Number of tickets with positive CSAT evaluations"
    group_label: "ZD CSAT"
    drill_fields: [csat_details*]
  }

  measure: sum_tickets_with_neutral_csat {
    label: "Total # Neutral CSAT Tickets"
    group_label: "ZD CSAT"
    type: count_distinct
    sql: ${ticket_id} ;;
    filters: [has_neutral_csat: "yes"]
    description: "Number of tickets with neutral CSAT evaluations"
    drill_fields: [csat_details*]
  }

  measure: sum_tickets_with_negative_csat {
    label: "Total # Negative CSAT Tickets"
    group_label: "ZD CSAT"
    type: count_distinct
    sql: ${ticket_id} ;;
    filters: [has_negative_csat: "yes"]
    description: "Number of tickets with negative CSAT evaluations"
    drill_fields: [csat_details*]
  }

  measure: sum_tickets_with_aisat {
    label: "Total # Tickets with AISAT"
    group_label: "ZD AISAT"
    type: count_distinct
    sql: ${ticket_id} ;;
    filters: [has_aisat: "yes"]
    description: "Number of tickets with aiSAT evaluations"
    drill_fields: [aisat_details*]
  }

  measure: sum_tickets_with_positive_aisat {
    label: "Total # Positive AISAT Tickets"
    type: count_distinct
    sql: ${ticket_id} ;;
    filters: [has_positive_aisat: "yes"]
    description: "Number of tickets with positive AISAT evaluations"
    group_label: "ZD AISAT"
    drill_fields: [aisat_details*]
  }

  measure: sum_tickets_with_neutral_aisat {
    label: "Total # Neutral AISAT Tickets"
    group_label: "ZD AISAT"
    type: count_distinct
    sql: ${ticket_id} ;;
    filters: [has_neutral_aisat: "yes"]
    description: "Number of tickets with neutral AISAT evaluations"
    drill_fields: [aisat_details*]
  }

  measure: sum_tickets_with_negative_aisat {
    label: "Total # Negative AISAT Tickets"
    group_label: "ZD CSAT"
    type: count_distinct
    sql: ${ticket_id} ;;
    filters: [has_negative_aisat: "yes"]
    description: "Number of tickets with negative AISAT evaluations"
    drill_fields: [aisat_details*]
  }
  measure: sum_tickets_with_qa {
    label: "Total # Tickets with QA"
    group_label: "ZD QA"
    type: count_distinct
    sql: ${ticket_id} ;;
    filters: [has_qa: "yes"]
    description: "Number of Zendesk tickets with QA evaluations"
    drill_fields: [ticket_details*]
  }

  measure: sum_tickets_with_passed_qa {
    label: "Total # Passed QA Tickets"
    group_label: "ZD QA"
    type: count_distinct
    sql: ${ticket_id} ;;
    filters: [is_qa_passed: "yes"]
    description: "Number of Zendesk tickets with QA evaluations that passed"
    drill_fields: [ticket_details*]
  }

  measure: sum_ticket_csat_score {
    type: sum
    hidden: yes
    sql: ${ticket_csat_score_for_agent} ;;
    description: "Total of CSAT score for this agent"
    group_label: "ZD CSAT"
    drill_fields: [csat_details*]
  }

  measure: sum_ticket_aisat_score {
    type: sum
    hidden: yes
    sql: ${ticket_aisat_score_for_agent} ;;
    description: "Total of AISAT score for this agent"
    group_label: "ZD AISAT"
    drill_fields: [aisat_details*]
  }

  measure: sum_agent_qa_score {
    type: sum
    sql: ${agent_qa_score} ;;
    hidden: yes
    description: "Total of QA scores for this agent"
    group_label: "ZD QA"
    drill_fields: [ticket_details*]
  }

  measure: avg_csat_score {
    label: "Avg CSAT Score"
    group_label: "ZD CSAT"
    type: number
    sql: ${sum_ticket_csat_score}/nullif(${sum_tickets_with_csat}, 0) ;;
    description: "Average Zendesk CSAT score"
    value_format_name: decimal_2
    drill_fields: [csat_details*]
  }

  measure: avg_aisat_score {
    label: "Avg AISAT Score"
    group_label: "ZD AISAT"
    type: number
    sql: ${sum_ticket_aisat_score}/nullif(${sum_tickets_with_aisat}, 0) ;;
    description: "Average Zendesk AISAT score"
    value_format_name: decimal_2
    drill_fields: [aisat_details*]
  }

  measure: avg_qa_score {
    label: "Avg QA Score"
    group_label: "ZD QA"
    type: number
    sql: ${sum_agent_qa_score}/nullif(${sum_tickets_with_qa}, 0) ;;
    description: "Average Zendesk QA score"
    value_format_name: decimal_2
    drill_fields: [ticket_details*]
  }

  measure: sum_frt_breaches {
    label: "Total # FRT Breaches"
    group_label: "ZD SLA Breaches"
    type: sum
    sql: ${first_reply_breach_count_by_agent} ;;
    description: "Number of FRT breaches by the agent"
    drill_fields: [sla_details*]
  }

  measure: sum_nrt_breaches {
    label: "Total # NRT Breaches"
    group_label: "ZD SLA Breaches"
    type: sum
    sql: ${next_reply_breach_count_by_agent} ;;
    description: "Number of NRT breaches by the agent"
    drill_fields: [sla_details*]
  }

  measure: sum_tpt_breaches {
    label: "Total # TPT Breaches"
    group_label: "ZD SLA Breaches"
    type: sum
    sql: ${requester_wait_time_breach_count_by_agent} ;;
    description: "Number of TPT breaches by the agent"
    drill_fields: [sla_details*]
  }

  measure: sum_trt_breaches {
    label: "Total # TRT Breaches"
    group_label: "ZD SLA Breaches"
    type: sum
    sql: ${resolution_time_breach_count_by_agent} ;;
    description: "Number of TRT breaches by the agent"
    drill_fields: [sla_details*]
  }

  measure: sum_periodic_update_time_breaches {
    label: "Total # Periodic Update Breaches"
    group_label: "ZD SLA Breaches"
    type: sum
    sql: ${periodic_update_time_breach_count_by_agent} ;;
    description: "Number of Periodic Update Time breaches by the agent"
    drill_fields: [sla_details*]
  }

  measure: sum_response_breaches {
    label: "Total # Response Breaches"
    group_label: "ZD SLA Breaches"
    type: number
    sql: coalesce(${sum_periodic_update_time_breaches}, 0) + coalesce(${sum_frt_breaches}, 0) + coalesce(${sum_nrt_breaches}, 0);;
    description: "Number of Periodic Update Time, FRT and NRT breaches by the agent"
    drill_fields: [sla_details*]
  }

  measure: sum_frt_instances {
    label: "Total # FRT Instances"
    group_label: "ZD SLA Instances"
    type: sum
    sql: ${first_reply_time_instances_by_agent} ;;
    description: "Number of FRT instances by the agent. This is the total number of breaches by the agent, plus the number of fulfilments they made that they did not breach. If another agent breached the SLA before, then it still counts as a fulfillment."
    drill_fields: [sla_details*]
  }

  measure: sum_nrt_instances {
    label: "Total # NRT Instances"
    group_label: "ZD SLA Instances"
    type: sum
    sql: ${next_reply_time_instances_by_agent} ;;
    description: "Number of NRT breaches by the agent. This is the total number of breaches by the agent, plus the number of fulfilments they made that they did not breach. If another agent breached the SLA before, then it still counts as a fulfillment."
    drill_fields: [sla_details*]
  }

  measure: sum_periodic_update_time_instances {
    label: "Total # Periodic Update Instances"
    group_label: "ZD SLA Instances"
    type: sum
    sql: ${periodic_update_time_instances_by_agent} ;;
    description: "Number of Periodic Update Time breaches by the agent. This is the total number of breaches by the agent, plus the number of fulfilments they made that they did not breach. If another agent breached the SLA before, then it still counts as a fulfillment."
    drill_fields: [sla_details*]
  }

  measure: sum_response_instances {
    label: "Total # Response Instances"
    group_label: "ZD SLA Instances"
    type: number
    sql: coalesce(${sum_periodic_update_time_instances}, 0) + coalesce(${sum_frt_instances}, 0) + coalesce(${sum_nrt_instances}, 0);;
    description: "Number of Periodic Update Time, FRT and NRT instances by the agent, This is the total number of breaches by the agent, plus the number of fulfilments they made that they did not breach. If another agent breached the SLA before, then it still counts as a fulfillment."
    drill_fields: [sla_details*]
  }

  measure: sum_frt_metric_fulfillments {
    label: "Total # FRT Metric Fulfillments"
    group_label: "ZD Metric Fulfillments"
    type: sum
    sql: ${first_reply_time_fulfilled_metric_instances_by_agent} ;;
    description: "Total number of FRT metric fulfillments by the agent"
    drill_fields: [sla_details*]
  }

  measure: sum_nrt_metric_fulfillments {
    label: "Total # NRT Metric Fulfillments"
    group_label: "ZD Metric Fulfillments"
    type: sum
    sql: ${next_reply_time_fulfilled_metric_instances_by_agent} ;;
    description: "Total number of NRT metric fulfillments by the agent"
    drill_fields: [sla_details*]
  }

  measure: sum_speed_of_answer_metric_fulfillments {
    label: "Total # Speed of Answer Metric Fulfillments"
    group_label: "ZD Metric Fulfillments"
    type: sum
    sql: ${speed_of_answer_fulfilled_metric_instances_by_agent} ;;
    description: "Total number of Speed of Answer metric fulfillments by the agent"
    drill_fields: [sla_details*]
  }

  measure: sum_frt_sla_fulfillments {
    label: "Total # FRT SLA Fulfillments"
    group_label: "ZD SLA Fulfillments"
    type: sum
    sql: ${first_reply_time_sla_fulfilled_count_by_agent} ;;
    description: "Total number of fulfilled FRT SLA instances by the agent"
    drill_fields: [sla_details*]
  }

  measure: sum_nrt_sla_fulfillments {
    label: "Total # NRT SLA Fulfillments"
    group_label: "ZD SLA Fulfillments"
    type: sum
    sql: ${next_reply_time_sla_fulfilled_count_by_agent} ;;
    description: "Total number of fulfilled NRT SLA instances by the agent"
    drill_fields: [sla_details*]
  }

  measure: sum_tpt_sla_fulfillments {
    label: "Total # TPT SLA Fulfillments"
    group_label: "ZD SLA Fulfillments"
    type: sum
    sql: ${requester_wait_time_sla_fulfilled_count_by_agent} ;;
    description: "Total number of fulfilled TPT SLA instances by the agent"
    drill_fields: [sla_details*]
  }

  measure: sum_trt_sla_fulfillments {
    label: "Total # TRT SLA Fulfillments"
    group_label: "ZD SLA Fulfillments"
    type: sum
    sql: ${resolution_time_sla_fulfilled_count_by_agent} ;;
    description: "Total number of fulfilled TRT SLA instances by the agent"
    drill_fields: [sla_details*]
  }

  measure: sum_frt_breached_fulfillments {
    label: "Total # FRT Breached Responses"
    group_label: "ZD SLA Breaches"
    type: sum
    sql: ${first_reply_time_sla_breached_fulfillment_count_by_agent} ;;
    description: "Total number of FRT responses by the agent that they breached"
    drill_fields: [sla_details*]
  }

  measure: sum_nrt_breached_fulfillments {
    label: "Total # NRT Breached Responses"
    group_label: "ZD SLA Breaches"
    type: sum
    sql: ${next_reply_time_sla_breached_fulfillment_count_by_agent} ;;
    description: "Total number of NRT responses by the agent that they breached"
    drill_fields: [sla_details*]
  }

  measure: sum_total_business_seconds_used_to_fulfill_frt {
    label: "Total ZD FRT Business Seconds"
    group_label: "ZD Metric Times"
    type: sum
    sql: ${total_business_seconds_used_to_fulfill_frt_by_agent} ;;
    description: "Total number of business seconds used to fulfill FRT across all tickets"
    hidden: yes
  }

  measure: sum_total_business_seconds_used_to_fulfill_nrt {
    label: "Total ZD NRT Business Seconds"
    group_label: "ZD Metric Times"
    type: sum
    sql: ${total_business_seconds_used_to_fulfill_nrt_by_agent} ;;
    description: "Total number of business seconds used to fulfill NRT across all tickets"
    hidden: yes
  }

  measure: sum_total_business_seconds_used_to_fulfill_tpt {
    label: "Total ZD TPT Business Seconds"
    group_label: "ZD Metric Times"
    type: sum
    sql: ${total_business_seconds_used_to_fulfill_tpt_by_agent} ;;
    description: "Total number of business seconds used to fulfill TPT across all tickets"
    hidden: yes
  }

  measure: sum_total_business_seconds_used_to_fulfill_trt {
    label: "Total ZD TRT Business Seconds"
    group_label: "ZD Metric Times"
    type: sum
    sql: ${total_business_seconds_used_to_fulfill_trt_by_agent} ;;
    description: "Total number of business seconds used to fulfill TRT across all tickets"
    hidden: yes
  }

  measure: sum_total_business_seconds_used_to_fulfill_speed_of_answer {
    label: "Total ZD Speed of Answer Business Seconds"
    group_label: "ZD Metric Times"
    type: sum
    sql: ${total_business_seconds_used_to_fulfill_speed_of_answer_by_agent} ;;
    description: "Total number of business seconds used to fulfill speed of answer across all tickets"
    hidden: yes
  }

  measure: sum_public_comments {
    label: "Total # Public Comments"
    group_label: "ZD Comments"
    type: sum
    sql: ${public_comment_count_by_agent} ;;
    description: "Total number of public comments by the agent"
    drill_fields: [comment_details*]
  }

  measure: sum_internal_comments {
    label: "Total # Internal Comments"
    group_label: "ZD Comments"
    type: sum
    sql: ${internal_comment_count_by_agent} ;;
    description: "Total number of internal comments by the agent"
    drill_fields: [comment_details*]
  }

  measure: pct_tickets_with_passed_qa {
    label: "% ZD Tickets with Passed QA"
    type: number
    value_format_name: percent_2
    sql: ${sum_tickets_with_passed_qa}/nullif(${sum_tickets_with_qa}, 0) ;;
    description: "Percentage of ZD tickets that were assessed for QA, that passed"
    group_label: "ZD QA"
    drill_fields: [ticket_details*]
  }

  measure: pct_tickets_with_positive_csat {
    label: "% ZD Tickets with Positive CSAT"
    type: number
    value_format_name: percent_2
    sql: ${sum_tickets_with_positive_csat}/nullif(${sum_tickets_with_csat}, 0) ;;
    description: "Percentage of ZD tickets with CSAT that were positive (scored 4 or 5)"
    group_label: "ZD CSAT"
    drill_fields: [csat_details*]
  }

  measure: pct_tickets_with_negative_csat {
    label: "% ZD Tickets with Negative CSAT"
    type: number
    value_format_name: percent_2
    sql: ${sum_tickets_with_negative_csat}/nullif(${sum_tickets_with_csat}, 0) ;;
    description: "Percentage of ZD tickets with CSAT that were negative (scored 1 or 2)"
    group_label: "ZD CSAT"
    drill_fields: [csat_details*]
  }

  measure: pct_tickets_with_positive_aisat {
    label: "% ZD Tickets with Positive AISAT"
    type: number
    value_format_name: percent_2
    sql: ${sum_tickets_with_positive_aisat}/nullif(${sum_tickets_with_aisat}, 0) ;;
    description: "Percentage of ZD tickets with AISAT that were positive (scored 4 or 5)"
    group_label: "ZD AISAT"
    drill_fields: [aisat_details*]
  }

  measure: pct_tickets_with_negative_aisat {
    label: "% ZD Tickets with Negative AISAT"
    type: number
    value_format_name: percent_2
    sql: ${sum_tickets_with_negative_aisat}/nullif(${sum_tickets_with_aisat}, 0) ;;
    description: "Percentage of ZD tickets with AISAT that were negative (scored 1 or 2)"
    group_label: "ZD AISAT"
    drill_fields: [aisat_details*]
  }

  measure: pct_frt_breached_instances {
    label: "% ZD FRT Breached Instances"
    type: number
    value_format_name: percent_2
    sql: ${sum_frt_breaches}/nullif(${sum_frt_instances}, 0) ;;
    description: "Percentage of FRT instances assigned to this agent that they breached."
    group_label: "ZD SLA Breaches"
    drill_fields: [sla_details*]
  }

  measure: pct_nrt_breached_instances {
    label: "% ZD NRT Breached Instances"
    type: number
    value_format_name: percent_2
    sql: ${sum_nrt_breaches}/nullif(${sum_nrt_instances}, 0) ;;
    description: "Percentage of NRT instances assigned to this agent that they breached."
    group_label: "ZD SLA Breaches"
    drill_fields: [sla_details*]
  }

  measure: pct_periodic_update_time_breached_instances {
    label: "% ZD Periodic Update Breached Instances"
    type: number
    value_format_name: percent_2
    sql: ${sum_periodic_update_time_breaches}/nullif(${sum_periodic_update_time_instances}, 0) ;;
    description: "Percentage of Periodic Update instances assigned to this agent that they breached."
    group_label: "ZD SLA Breaches"
    drill_fields: [sla_details*]
  }

  measure: pct_response_breached_instances {
    label: "% ZD Response Breached Instances"
    type: number
    value_format_name: percent_2
    sql: ${sum_response_breaches}/nullif(${sum_response_instances}, 0) ;;
    description: "Percentage of Periodic Update, FRT and NRT instances assigned to this agent that they breached."
    group_label: "ZD SLA Breaches"
    drill_fields: [sla_details*]
  }

  measure: pct_frt_breached_responses {
    label: "% ZD FRT Responses with SLA Breach"
    type: number
    value_format_name: percent_2
    sql: ${sum_frt_breached_fulfillments}/nullif(${sum_frt_sla_fulfillments}, 0) ;;
    description: "Percentage of ZD replies with FRT SLA breach"
    group_label: "ZD SLA Breaches"
    drill_fields: [sla_details*]
  }

  measure: pct_nrt_breached_responses {
    label: "% ZD NRT Responses with SLA Breach"
    type: number
    value_format_name: percent_2
    sql: ${sum_nrt_breached_fulfillments}/nullif(${sum_nrt_sla_fulfillments}, 0) ;;
    description: "Percentage of ZD replies with NRT SLA breach"
    group_label: "ZD SLA Breaches"
    drill_fields: [sla_details*]
  }

  measure: pct_frt_adhered_responses {
    label: "% ZD FRT Response Adherence"
    type: number
    value_format_name: percent_2
    sql: 1- ${pct_frt_breached_responses} ;;
    description: "Percentage of ZD replies with FRT SLA adhered to"
    group_label: "ZD SLA Fulfillments"
    drill_fields: [sla_details*]
  }

  measure: pct_nrt_adhered_responses {
    label: "% ZD NRT Response Adherence"
    type: number
    value_format_name: percent_2
    sql: 1- ${pct_nrt_breached_responses} ;;
    description: "Percentage of ZD replies with NRT SLA adhered to"
    group_label: "ZD SLA Fulfillments"
    drill_fields: [sla_details*]
  }

  measure: avg_business_seconds_used_to_fulfill_frt {
    label: "Avg FRT (Business Seconds)"
    type: number
    value_format_name: decimal_2
    sql: ${sum_total_business_seconds_used_to_fulfill_frt}/nullif(${sum_frt_metric_fulfillments}, 0) ;;
    description: "Average first reply time in business seconds on replies sent by the agent"
    group_label: "ZD Metric Times"
    drill_fields: [metric_details*]
  }

  measure: avg_business_seconds_used_to_fulfill_nrt {
    label: "Avg NRT (Business Seconds)"
    type: number
    value_format_name: decimal_2
    sql: ${sum_total_business_seconds_used_to_fulfill_nrt}/nullif(${sum_nrt_metric_fulfillments}, 0) ;;
    description: "Average next reply time in business seconds on replies sent by the agent"
    group_label: "ZD Metric Times"
    drill_fields: [metric_details*]
  }

  measure: avg_business_seconds_used_to_fulfill_speed_of_answer {
    label: "Avg Speed of Answer (Business Seconds)"
    type: number
    value_format_name: decimal_2
    sql: ${sum_total_business_seconds_used_to_fulfill_speed_of_answer}/nullif(${sum_speed_of_answer_metric_fulfillments}, 0) ;;
    description: "Average speed of answer in business seconds on replies sent by the agent. This is only counted for the first reply instance on the ticket, and is counted towards the agent assigned at the time of this reply. The calculation starts when this agent is assigned."
    group_label: "ZD Metric Times"
    drill_fields: [metric_details*]
  }

  measure: avg_business_minutes_used_to_fulfill_frt {
    label: "Avg FRT (Business Minutes)"
    type: number
    value_format_name: decimal_2
    sql: ${avg_business_seconds_used_to_fulfill_frt}/60.0 ;;
    description: "Average next reply time in business minutes on replies sent by the agent"
    group_label: "ZD Metric Times"
    drill_fields: [metric_details*]
  }

  measure: avg_business_minutes_used_to_fulfill_nrt {
    label: "Avg NRT (Business Minutes)"
    type: number
    value_format_name: decimal_2
    sql: ${avg_business_seconds_used_to_fulfill_nrt}/60.0 ;;
    description: "Average next reply time in business minutes on replies sent by the agent"
    group_label: "ZD Metric Times"
    drill_fields: [metric_details*]
  }

  measure: avg_business_minutes_used_to_fulfill_speed_of_answer {
    label: "Avg Speed of Answer (Business Minutes)"
    type: number
    value_format_name: decimal_2
    sql: ${avg_business_seconds_used_to_fulfill_speed_of_answer}/60.0 ;;
    description: "Average speed of answer in business minutes on replies sent by the agent. This is only counted for the first reply instance on the ticket, and is counted towards the agent assigned at the time of this reply. The calculation starts when this agent is assigned."
    group_label: "ZD Metric Times"
    drill_fields: [metric_details*]
  }

  measure: avg_business_hours_used_to_fulfill_frt {
    label: "Avg FRT (Business Hours)"
    type: number
    value_format_name: decimal_2
    sql: ${avg_business_seconds_used_to_fulfill_frt}/3600.0 ;;
    description: "Average next reply time in business hours on replies sent by the agent"
    group_label: "ZD Metric Times"
    drill_fields: [metric_details*]
  }

  measure: avg_business_hours_used_to_fulfill_nrt {
    label: "Avg NRT (Business Hours)"
    type: number
    value_format_name: decimal_2
    sql: ${avg_business_seconds_used_to_fulfill_nrt}/3600.0 ;;
    description: "Average next reply time in business hours on replies sent by the agent"
    group_label: "ZD Metric Times"
    drill_fields: [metric_details*]
  }

  measure: avg_business_hours_used_to_fulfill_speed_of_answer {
    label: "Avg Speed of Answer (Business Hours)"
    type: number
    value_format_name: decimal_2
    sql: ${avg_business_seconds_used_to_fulfill_speed_of_answer}/3600.0 ;;
    description: "Average speed of answer in business hours on replies sent by the agent. This is only counted for the first reply instance on the ticket, and is counted towards the agent assigned at the time of this reply. The calculation starts when this agent is assigned."
    group_label: "ZD Metric Times"
    drill_fields: [metric_details*]
  }

  measure: sum_escalations_to_zd {
    label: "Total # Escalations to ZD"
    group_label: "ZD Escalations"
    type: sum
    sql: ${escalations_to_zd_by_agent} ;;
    description: "Number of escalations made from Zendesk tickets to other Zendesk tickets"
    drill_fields: [escalation_details*]
  }

  measure: sum_incorrect_escalations_to_zd {
    label: "Total # Incorrect Escalations to ZD"
    group_label: "ZD Escalations"
    type: sum
    sql: ${incorrect_escalations_to_zd_by_agent} ;;
    description: "Number of incorrect escalations made from Zendesk tickets to other Zendesk tickets"
    drill_fields: [escalation_details*]
  }

  measure: sum_escalations_to_jira {
    label: "Total # Escalations to Jira"
    group_label: "ZD Escalations"
    type: sum
    sql: ${escalations_to_jira_by_agent} ;;
    description: "Number of escalations made from Zendesk tickets to Jira"
    drill_fields: [escalation_details*]
  }

  measure: sum_incorrect_escalations_to_jira {
    label: "Total # Incorrect Escalations to Jira"
    group_label: "ZD Escalations"
    type: sum
    sql: ${incorrect_escalations_to_jira_by_agent} ;;
    description: "Number of escalations made from Zendesk tickets to Jira"
    drill_fields: [escalation_details*]
  }

  measure: sum_escalations {
    label: "Total # Escalations"
    group_label: "ZD Escalations"
    type: sum
    sql: ${escalations_by_agent} ;;
    description: "Number of escalations made from Zendesk tickets to Jira or Zendesk"
    drill_fields: [escalation_details*]
  }

  measure: count_tickets_with_escalations {
    label: "Distinct # Tickets with Escalations"
    group_label: "ZD Escalations"
    type: count_distinct
    sql: ${ticket_id} ;;
    filters: [escalations_by_agent: "> 0"]
    description: "Number of tickets with escalations to Jira or Zendesk"
    drill_fields: [escalation_details*]
  }

  measure: sum_incorrect_escalations {
    label: "Total # Incorrect Escalations"
    group_label: "ZD Escalations"
    type: sum
    sql: ${incorrect_escalations_by_agent} ;;
    description: "Number of incorrect escalations made from Zendesk tickets to Jira or Zendesk"
    drill_fields: [escalation_details*]
  }

  measure: count_tickets_with_assistance_ih_requests {
    label: "Distinct # Tickets with Assistance IH"
    group_label: "ZD Internal Help"
    type: count_distinct
    sql: ${ticket_id} ;;
    filters: [assistance_ih_requests_by_agent: "> 0"]
    description: "Number of tickets with Assistance IH requests"
    drill_fields: [escalation_details*]
  }

  measure: count_tickets_with_reassignment_ih_requests {
    label: "Distinct # Tickets with Reassignments IH"
    group_label: "ZD Internal Help"
    type: count_distinct
    sql: ${ticket_id} ;;
    filters: [reassignment_ih_requests_by_agent: "> 0"]
    description: "Number of tickets with Reassignments IH requests"
    drill_fields: [escalation_details*]
  }

  measure: pct_assigned_tickets_escalated {
    label: "Escalation Rate"
    group_label: "ZD Escalations"
    type: number
    sql: ${count_tickets_with_escalations} / nullif(${count_tickets_assigned_to_agent}, 0);;
    description: "Proportion of tickets assigned to the agent that were escalated by the agent."
    value_format_name: percent_2
    drill_fields: [escalation_details*]
  }

  measure: pct_assigned_tickets_assistance_ih_requested {
    label: "IH Assistance Rate"
    group_label: "ZD Internal Help"
    type: number
    sql: ${count_tickets_with_assistance_ih_requests} / nullif(${count_tickets_assigned_to_agent}, 0);;
    description: "Proportion of tickets assigned to the agent that had assistance IH requests"
    value_format_name: percent_2
    drill_fields: [escalation_details*]
  }

  measure: pct_assigned_tickets_reassignment_ih_requested {
    label: "IH Reassignment Rate"
    group_label: "ZD Internal Help"
    type: number
    sql: ${count_tickets_with_reassignment_ih_requests} / nullif(${count_tickets_assigned_to_agent}, 0);;
    description: "Proportion of tickets assigned to the agent that had reassignments IH requests"
    value_format_name: percent_2
    drill_fields: [escalation_details*]
  }

  measure: pct_incorrect_escalations {
    label: "Incorrect Escalation Rate"
    group_label: "ZD Escalations"
    type: number
    sql: ${sum_incorrect_escalations} / nullif(${sum_escalations}, 0);;
    description: "Proportion of escalations by the agent that were incorrect"
    value_format_name: percent_2
    drill_fields: [escalation_details*]
  }

#}
}
