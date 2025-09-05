include: "../base/fact_ops_support_cases.view.lkml"
view: +fact_ops_support_cases {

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

  parameter: percentile_picker {
    label: "Percentile Picker"
    group_label: "Parameters"
    type: unquoted

    allowed_value: {label: "p99" value: "0.99"}
    allowed_value: {label: "p95" value: "0.95"}
    allowed_value: {label: "p90" value: "0.90"}
    allowed_value: {label: "p85" value: "0.85"}
    allowed_value: {label: "p80" value: "0.80"}
    allowed_value: {label: "p75 (Q3)" value: "0.75"}
    allowed_value: {label: "p70" value: "0.70"}
    allowed_value: {label: "p65" value: "0.65"}
    allowed_value: {label: "p60" value: "0.60"}
    allowed_value: {label: "p55" value: "0.55"}
    allowed_value: {label: "p50 (Median)" value: "0.50"}
    allowed_value: {label: "p45" value: "0.45"}
    allowed_value: {label: "p40" value: "0.40"}
    allowed_value: {label: "p35" value: "0.35"}
    allowed_value: {label: "p30" value: "0.30"}
    allowed_value: {label: "p25 (Q1)" value: "0.25"}
    allowed_value: {label: "p20" value: "0.20"}
    allowed_value: {label: "p15" value: "0.15"}
    allowed_value: {label: "p10" value: "0.10"}
    allowed_value: {label: "p5" value: "0.05"}

    default_value: "0" ##to force users choose a value
  }

#}

############
#---SETS---#
############

#{
  set: support_case_overview {
    fields: [
      root_ticket_id,
      created_at_date,
      requester_email,
      support_case_initiated_with,
      support_case_closed_by,
      support_case_status,
      support_root_cause,
      final_escalation_group
    ]
  }

  set: ai_case_overview {
    fields: [
      deel_ai_conversation_id,
      created_at_date,
      support_case_initiated_with,
      support_case_closed_by,
      support_case_status,
      support_root_cause,
      final_escalation_group
    ]
  }

  set: escalations {
    fields: [
      root_ticket_id,
      created_at_date,
      was_escalated_from_ai,
      escalations,
      follow_ups,
      transfers,
      ih_requests,
      escalated_groups_list,
      ticket_ids
    ]
  }

  set: csats {
    fields: [
      root_ticket_id,
      created_at_date,
      count_negative_zd_csats_submitted,
      count_zd_csats_submitted,
      pct_negative_zd_csats,
      support_case_avg_csat
    ]
  }

  set: aisats {
    fields: [
      root_ticket_id,
      deel_ai_conversation_id,
      created_at_date,
      avg_agents_aisat_score,
      avg_ai_aisat_score,
      avg_combined_aisat_score,
    ]
  }

  set: slas {
    fields: [
      root_ticket_id,
      created_at_date,
      support_case_status,
      was_escalated_from_ai,
      frt_business_minutes,
      frt_calendar_minutes,
      tpt_business_minutes,
      tpt_calendar_minutes,
      time_to_close_business_minutes,
      time_to_close_calendar_minutes
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: csats_submitted {
    hidden: yes
    group_label: "CSAT"
    type: number
    sql: ${zd_csats_submitted} + ${deel_ai_csats_submitted} ;;
    description: "Total number of CSATs on the support case, including Deel AI and Zendesk"
  }

  dimension: negative_csats_submitted {
    hidden: yes
    group_label: "CSAT"
    type: number
    sql: ${negative_zd_csats_submitted} + ${negative_deel_ai_csats_submitted} ;;
    description: "Total number of negative CSATs on the support case, including Deel AI and Zendesk"
  }

  dimension: has_zendesk_escalations {
    group_label: "Movements"
    type: yesno
    sql: ${escalations} > 0 ;;
    description: "Boolean to show if the support case has zendesk escalations (ie. an agent escalated the case in Zendesk)"
  }

  dimension: has_zendesk_ih_requests {
    group_label: "Movements"
    type: yesno
    sql: ${ih_requests} > 0 ;;
    description: "Boolean to show if the support case has zendesk IH requests (ie. an agent requested help from another agent)"
  }

  dimension: has_zendesk_transfers {
    group_label: "Movements"
    type: yesno
    sql: ${transfers} > 0 ;;
    description: "Boolean to show if the support case has zendesk transfers (ie. an agent transferred the case to another team in ZD)"
  }

  dimension: has_zendesk_follow_ups {
    group_label: "Movements"
    type: yesno
    sql: ${follow_ups} > 0 ;;
    description: "Boolean to show if the support case has zendesk escalations (ie. the case was reopened as a followup)"
  }

  dimension: has_zendesk_reopenings_by_end_user {
    group_label: "Reopenings"
    type: yesno
    sql: ${follow_ups_by_end_user} > 0 or ${reopenings_by_end_user} > 0;;
    description: "Boolean to show if the support case was reopened by the end user"
  }

  dimension: was_escalated_from_ai {
    group_label: "Movements"
    type: yesno
    sql: ${support_case_initiated_with} = 'AI' and ${support_case_closed_by} = 'agent';;
    description: "Boolean to show if the support case was escalated from Deel AI"
  }

  dimension: is_closed {
    group_label: "Status"
    type: yesno
    sql: ${support_case_status} in ('closed_by_ai', 'closed_by_agent');;
    description: "Boolean to show if the support case is closed"
  }

  dimension: is_solved_with_first_contact {
    group_label: "Status"
    sql: ${is_closed} and ${distinct_agents} < 2 ;;
    type: yesno
    description: "Boolean to indicate if the support case was solved by just one agent being assigned (to any of the linked tickets)"
  }

  dimension: was_fully_handled_by_ai {
    group_label: "Case Handled By"
    sql: ${support_case_initiated_with} = 'AI' and ${support_case_closed_by} = 'AI' ;;
    type: yesno
    description: "Boolean to indicate if the support case was handled end to end by AI"
  }

  dimension: was_fully_handled_by_agent {
    group_label: "Case Handled By"
    sql: ${support_case_initiated_with} = 'agent' and ${support_case_closed_by} = 'agent' ;;
    type: yesno
    description: "Boolean to indicate if the support case was handled end to end by and agent"
  }

  dimension: was_agent_involved {
    group_label: "Case Handled By"
    sql: ${distinct_zd_tickets} > 0 ;;
    type: yesno
    description: "Boolean to indicate if the support case was handled by an agent at some point"
  }

  dimension: single_poc_resolution {
    type: yesno
    group_label: "Case Handled By"
    label: "Single POC Resolution"
    sql: case
          when ${escalations} = 0 and ${distinct_agents_root_ticket} = 1 then true
          when ${escalations} > 0 and ${distinct_agents_escalated_tickets} = 1 then true
          else false
        end ;;
    description: "Indicates whether a support case was resolved by a single agent.
    If there were no Zendesk escalations and exactly one agent handled the root ticket, or
    if there were escalations and exactly one agent handled all escalated tickets, this field is TRUE. Otherwise, it is FALSE."
  }

  dimension: avg_support_case_nrt_business_seconds {
    group_label: "SLAs - NRT"
    label: "Avg NRT Business Seconds"
    group_item_label: "Avg Business Seconds"
    sql: ${total_nrt_business_seconds}/nullif(${nrt_instances}, 0) ;;
    type: number
    description: "Average number of business seconds (excluding weekends) for all NRT instances across the support case."
    value_format_name: decimal_1
  }

  dimension: total_nrt_business_minutes {
    hidden: yes
    group_label: "SLAs - NRT"
    label: "Total NRT Business Minutes"
    group_item_label: "Business Minutes"
    sql: ${total_nrt_business_seconds}/60.0 ;;
    type: number
    description: "This is the total number of business minutes (excluding weekends) for all NRT instances across the support case. This can be used alongside 'nrt instances' to calculate the average."
    value_format_name: decimal_1
  }

  dimension: total_nrt_business_hours {
    hidden: yes
    group_label: "SLAs - NRT"
    label: "Total NRT Business Hours"
    group_item_label: "Business Hours"
    sql: ${total_nrt_business_seconds}/3600.0 ;;
    type: number
    description: "This is the total number of business hours (excluding weekends) for all NRT instances across the support case. This can be used alongside 'nrt instances' to calculate the average."
    value_format_name: decimal_1
  }

  dimension: avg_support_case_nrt_business_minutes {
    group_label: "SLAs - NRT"
    label: "Avg NRT Business Minutes"
    group_item_label: "Avg Business Minutes"
    sql: ${total_nrt_business_minutes}/nullif(${nrt_instances}, 0) ;;
    type: number
    description: "Average number of business minutes (excluding weekends) for all NRT instances across the support case."
    value_format_name: decimal_1
  }

  dimension: frt_business_minutes {
    group_label: "SLAs - FRT"
    label: "FRT Business Minutes"
    group_item_label: "Business Minutes"
    sql: ${frt_business_seconds}/60.0 ;;
    type: number
    description: "First reply time of the support case in business minutes (excluding weekends).
    This is the embedded ZD calc of the FRT on the root ticket."
    value_format_name: decimal_1
  }

  dimension: nrt_business_minutes {
    group_label: "SLAs - NRT"
    label: "NRT Business Minutes"
    group_item_label: "Business Minutes"
    sql: ${total_nrt_business_seconds}/60.0 ;;
    type: number
    description: "Next reply time of the support case in business minutes (excluding weekends).
    This is the embedded ZD calc of the FRT on the root ticket."
    value_format_name: decimal_1
  }

  dimension: tpt_business_minutes {
    group_label: "SLAs - TPT"
    label: "TPT Business Minutes"
    group_item_label: "Business Minutes"
    sql: ${tpt_business_seconds}/60.0 ;;
    type: number
    description: "Total number of seconds spent on TPT across all metrics linked to the support case, excluding weekends"
    value_format_name: decimal_1
  }

  dimension: time_to_close_business_minutes {
    label: "Time to Close Business Minutes"
    group_label: "SLAs - TTC"
    group_item_label: "Business Minutes"
    sql: ${time_to_close_business_seconds}/60.0 ;;
    type: number
    description: "Minutes between created at and solved at, excluding weekends"
    value_format_name: decimal_1
  }

  dimension: agent_time_to_close_business_minutes {
    label: "Agent Time to Close Business Minutes"
    group_label: "SLAs - TTC"
    group_item_label: "Agent Business Minutes"
    sql: ${agent_time_to_close_business_seconds}/60.0 ;;
    type: number
    description: "Minutes between created at and solved at, excluding weekends"
    value_format_name: decimal_1
  }

  dimension: ai_time_to_close_business_minutes {
    label: "AI Time to Close Business Minutes"
    group_label: "SLAs - TTC"
    group_item_label: "AI Business Minutes"
    sql: ${ai_time_to_close_business_seconds}/60.0 ;;
    type: number
    description: "Minutes between created at and solved at, excluding weekends"
    value_format_name: decimal_1
  }

  dimension: avg_support_case_nrt_calendar_seconds {
    group_label: "SLAs - NRT"
    label: "Avg NRT Calendar Seconds"
    group_item_label: "Avg Calendar Seconds"
    sql: ${total_nrt_calendar_seconds}/nullif(${nrt_instances}, 0) ;;
    type: number
    description: "Average number of calendar seconds (including weekends) for all NRT instances across the support case."
    value_format_name: decimal_1
  }

  dimension: total_nrt_calendar_minutes {
    hidden: yes
    group_label: "SLAs - NRT"
    label: "Total NRT Calendar Minutes"
    group_item_label: "Calendar Minutes"
    sql: ${total_nrt_calendar_seconds}/60.0 ;;
    type: number
    description: "This is the total number of calendar minutes (including weekends) for all NRT instances across the support case. This can be used alongside 'nrt instances' to calculate the average."
    value_format_name: decimal_1
  }

  dimension: total_nrt_calendar_hours {
    hidden: yes
    group_label: "SLAs - NRT"
    label: "Total NRT Calendar Hours"
    group_item_label: "Calendar Hours"
    sql: ${total_nrt_calendar_seconds}/3600.0 ;;
    type: number
    description: "This is the total number of calendar hours (including weekends) for all NRT instances across the support case. This can be used alongside 'nrt instances' to calculate the average."
    value_format_name: decimal_1
  }

  dimension: avg_support_case_nrt_calendar_minutes {
    group_label: "SLAs - NRT"
    label: "Avg NRT Calendar Minutes"
    group_item_label: "Avg Calendar Minutes"
    sql: ${total_nrt_calendar_minutes}/nullif(${nrt_instances}, 0) ;;
    type: number
    description: "Average number of calendar minutes (including weekends) for all NRT instances across the support case."
    value_format_name: decimal_1
  }

  dimension: frt_calendar_minutes {
    group_label: "SLAs - FRT"
    label: "FRT Calendar Minutes"
    group_item_label: "Calendar Minutes"
    sql: ${frt_calendar_seconds}/60.0 ;;
    type: number
    description: "First reply time of the support case in calendar minutes (including weekends).
    This is the embedded ZD calc of the FRT on the root ticket."
    value_format_name: decimal_1
  }

  dimension: nrt_calendar_minutes {
    group_label: "SLAs - NRT"
    label: "NRT Calendar Minutes"
    group_item_label: "Calendar Minutes"
    sql: ${total_nrt_calendar_seconds}/60.0 ;;
    type: number
    description: "Next reply time of the support case in calendar minutes (including weekends).
    This is the embedded ZD calc of the FRT on the root ticket."
    value_format_name: decimal_1
  }

  dimension: tpt_calendar_minutes {
    group_label: "SLAs - TPT"
    label: "TPT Calendar Minutes"
    group_item_label: "Calendar Minutes"
    sql: ${tpt_calendar_seconds}/60.0 ;;
    type: number
    description: "Total number of minutes spent on TPT across all metrics linked to the support case, including weekends"
    value_format_name: decimal_1
  }

  dimension: time_to_close_calendar_minutes {
    label: "Time to Close Calendar Minutes"
    group_label: "SLAs - TTC"
    group_item_label: "Calendar Minutes"
    sql: ${time_to_close_calendar_seconds}/60.0 ;;
    type: number
    description: "Minutes between created at and solved at, including weekends"
    value_format_name: decimal_1
  }

  dimension: agent_time_to_close_calendar_minutes {
    label: "Agent Time to Close Calendar Minutes"
    group_label: "SLAs - TTC"
    group_item_label: "Agent Calendar Minutes"
    sql: ${agent_time_to_close_calendar_seconds}/60.0 ;;
    type: number
    description: "Minutes between created at and solved at, including weekends"
    value_format_name: decimal_1
  }

  dimension: ai_time_to_close_calendar_minutes {
    label: "AI Time to Close Calendar Minutes"
    group_label: "SLAs - TTC"
    group_item_label: "AI Calendar Minutes"
    sql: ${ai_time_to_close_calendar_seconds}/60.0 ;;
    type: number
    description: "Minutes between created at and solved at, including weekends"
    value_format_name: decimal_1
  }

  dimension: frt_business_hours {
    group_label: "SLAs - FRT"
    label: "FRT Business Hours"
    group_item_label: "Business Hours"
    sql: ${frt_business_seconds}/3600.0 ;;
    type: number
    description: "First reply time of the support case in business hours (excluding weekends).
    This is the embedded ZD calc of the FRT on the root ticket."
    value_format_name: decimal_1
  }

  dimension: frt_calendar_hours {
    group_label: "SLAs - FRT"
    label: "FRT Calendar Hours"
    group_item_label: "Calendar Hours"
    sql: ${frt_calendar_seconds}/3600.0 ;;
    type: number
    description: "First reply time of the support case in calendar hours (including weekends).
    This is the embedded ZD calc of the FRT on the root ticket."
    value_format_name: decimal_1
  }

  dimension: pending_business_hours {
    group_label: "SLAs - Pending"
    label: "Pending Business Hours"
    group_item_label: "Business Hours"
    sql: ${pending_business_seconds}/3600.0 ;;
    type: number
    description: "Business hours that tickets linked to the support case spent in pending"
    value_format_name: decimal_1
  }

  dimension: pending_calendar_hours {
    group_label: "SLAs - Pending"
    label: "Pending Calendar Hours"
    group_item_label: "Calendar Hours"
    sql: ${pending_calendar_seconds}/3600.0 ;;
    type: number
    description: "Hours that tickets linked to the support case spent in pending"
    value_format_name: decimal_1
  }

  dimension: tpt_business_hours {
    group_label: "SLAs - TPT"
    label: "TPT Business Hours"
    group_item_label: "Business Hours"
    sql: ${tpt_business_seconds}/3600.0 ;;
    type: number
    description: "Total number of hours spent on TPT across all metrics linked to the support case, excluding weekends"
    value_format_name: decimal_1
  }

  dimension: time_to_close_business_hours {
    label: "Time to Close Business Hours"
    group_label: "SLAs - TTC"
    group_item_label: "Business hours"
    sql: ${time_to_close_business_seconds}/3600.0 ;;
    type: number
    description: "Hours between created at and solved at, excluding weekends"
    value_format_name: decimal_1
  }

  dimension: agent_time_to_close_business_hours {
    label: "Agent Time to Close Business Hours"
    group_label: "SLAs - TTC"
    group_item_label: "Agent Business hours"
    sql: ${agent_time_to_close_business_seconds}/3600.0 ;;
    type: number
    description: "Hours between agent support started at and agent support solved at, excluding weekends"
    value_format_name: decimal_1
  }

  dimension: ai_time_to_close_business_hours {
    label: "AI Time to Close Business Hours"
    group_label: "SLAs - TTC"
    group_item_label: "AI Business hours"
    sql: ${ai_time_to_close_business_seconds}/3600.0 ;;
    type: number
    description: "Hours between AI support started at and AI support solved at, excluding weekends"
    value_format_name: decimal_1
  }

  dimension: tpt_calendar_hours {
    group_label: "SLAs - TPT"
    label: "TPT Calendar Hours"
    group_item_label: "Calendar Hours"
    sql: ${tpt_calendar_seconds}/3600.0 ;;
    type: number
    description: "Total number of hours spent on TPT across all metrics linked to the support case, including weekends"
    value_format_name: decimal_1
  }

  dimension: time_to_close_calendar_hours {
    label: "Time to Close Calendar Hours"
    group_label: "SLAs - TTC"
    group_item_label: "Calendar hours"
    sql: ${time_to_close_calendar_seconds}/3600.0 ;;
    type: number
    description: "Hours between created at and solved at, including weekends"
    value_format_name: decimal_1
  }

  dimension: agent_time_to_close_calendar_hours {
    label: "Agent Time to Close Calendar Hours"
    group_label: "SLAs - TTC"
    group_item_label: "Agent Calendar hours"
    sql: ${agent_time_to_close_calendar_seconds}/3600.0 ;;
    type: number
    description: "Hours between agent support created at and agent support solved at, including weekends"
    value_format_name: decimal_1
  }

  dimension: ai_time_to_close_calendar_hours {
    label: "AI Time to Close Calendar Hours"
    group_label: "SLAs - TTC"
    group_item_label: "AI Calendar hours"
    sql: ${ai_time_to_close_calendar_seconds}/3600.0 ;;
    type: number
    description: "Hours between AI support created at and AI support solved at, including weekends"
    value_format_name: decimal_1
  }

  dimension: number_of_requester_public_comments {
    group_label: "Messages"
    type: number
    hidden: yes
    sql: coalesce(${ai_number_of_requester_public_comments}, 0) + coalesce(${zd_number_of_requester_public_comments}, 0) ;;
    description: "Total of all public messages sent by the customer across both AI conversations and Zendesk tickets, linked to the root ticket."
  }

  dimension: number_of_agent_internal_comments {
    group_label: "Messages"
    type: number
    hidden: yes
    sql: coalesce(${zd_number_of_agent_internal_comments}, 0) + coalesce(${jira_number_of_agent_internal_comments}, 0) ;;
    description: "Total of all internal agent messages from both Zendesk and Jira, linked to the root ticket."
  }

  dimension: number_of_agent_comments {
    group_label: "Messages"
    type: number
    hidden: yes
    sql: coalesce(${zd_number_of_agent_internal_comments}, 0) + coalesce(${jira_number_of_agent_internal_comments}, 0) + coalesce(${zd_number_of_agent_public_comments}, 0) ;;
    description: "Total of both public and internal messages from agents across Zendesk and Jira, linked to the root ticket."
  }

  dimension: requester_contact_number_rolling_30d_grouped {
    label: "Requester Support Case Number Rolling 30 Days"
    group_label: "Requester"
    type: string
    sql: iff(${requester_contact_number_rolling_30d} >= 4, 'More than 4', ${requester_contact_number_rolling_30d}::string) ;;
    description: "Rolling 30-day count of support cases opened by the requester"
  }


#}

#################
#--- MEASURES ---#
#################

#{
  measure: count_support_cases {
    type: count_distinct
    sql: ${support_case_id} ;;
    group_label: "Count Support Cases"
    group_item_label: "All"
    description: "Unique count of support cases"
    drill_fields: [support_case_overview*]
  }

  measure: count_inbound_support_cases {
    type: count_distinct
    sql: ${support_case_id} ;;
    group_label: "Count Support Cases"
    group_item_label: "Inbound"
    description: "Unique count of INBOUND support cases"
    filters: [is_outbound: "no"]
    drill_fields: [support_case_overview*]
  }

  measure: count_inbound_payroll_support_cases {
    type: count_distinct
    sql: ${support_case_id} ;;
    group_label: "Count Support Cases"
    group_item_label: "Payroll Inbound"
    description: "Unique count of INBOUND Payroll support cases, means finally solved by Payroll"
    filters: [is_outbound: "no", final_group_category: "Payroll"]
    drill_fields: [support_case_overview*]
  }

  measure: count_inbound_payroll_client_support_cases {
    type: count_distinct
    sql: ${support_case_id} ;;
    group_label: "Count Support Cases"
    group_item_label: "Payroll Client Inbound"
    description: "Unique count of INBOUND Payroll support cases coming from a Client, and finally solved by Payroll"
    filters: [is_outbound: "no", final_group_category: "Payroll", worker_type: "client"]
    drill_fields: [support_case_overview*, ai_ticket_issue_summary, ai_ticket_issue_itemised]
  }

  measure: count_outbound_support_cases {
    type: count_distinct
    sql: ${support_case_id} ;;
    group_label: "Count Support Cases"
    group_item_label: "Outbound"
    description: "Unique count of OUTBOUND support cases"
    filters: [is_outbound: "yes"]
    drill_fields: [support_case_overview*]
  }

  measure: count_support_cases_from_ai {
    type: count_distinct
    sql: ${support_case_id} ;;
    group_label: "Count Support Cases"
    group_item_label: "Initiated with AI"
    filters: [support_case_initiated_with: "AI"]
    description: "Unique count of support cases that started from Deel AI"
    drill_fields: [support_case_overview*]
  }

  measure: count_support_cases_from_zendesk {
    type: count_distinct
    sql: ${support_case_id} ;;
    group_label: "Count Support Cases"
    group_item_label: "Initiated with Agent"
    filters: [support_case_initiated_with: "agent"]
    description: "Unique count of support cases that started with an agent"
    drill_fields: [support_case_overview*]
  }

  measure: count_support_cases_handled_by_agent {
    type: count_distinct
    sql: ${support_case_id} ;;
    group_label: "Count Support Cases"
    group_item_label: "Closed by Agent"
    filters: [support_case_closed_by: "agent"]
    description: "Unique count of support cases that were handled by an agent"
    drill_fields: [support_case_overview*]
  }

  measure: count_support_cases_handled_by_ai {
    type: count_distinct
    sql: ${support_case_id} ;;
    group_label: "Count Support Cases"
    group_item_label: "Closed by AI"
    filters: [support_case_closed_by: "AI"]
    description: "Unique count of support cases that were handled by an AI, and not escalated to an agent"
    drill_fields: [ai_case_overview*]
  }

  measure: count_support_cases_single_poc {
    type: count_distinct
    sql: ${support_case_id} ;;
    filters: [single_poc_resolution: "Yes"]
    group_label: "Count Support Cases"
    group_item_label: "Single POC Resolved"
    description: "Unique count of support cases that were resolved with a single point of contact (POC)."
    drill_fields: [support_case_overview*]
  }

  measure: pct_support_cases_closed_by_agent {
    label: "% Support Cases Closed by Agent"
    type: number
    sql: ${count_support_cases_handled_by_agent}/ nullif(${count_support_cases},0) ;;
    group_label: "Count Support Cases"
    group_item_label: "% Closed by Agent"
    description: "% of support cases that were closed by an agent."
    drill_fields: [support_case_overview*]
    value_format_name: percent_2
  }

  measure: pct_support_cases_closed_by_ai {
    label: "% Support Cases Closed by AI"
    type: number
    sql: ${count_support_cases_handled_by_ai}/ nullif(${count_support_cases},0) ;;
    group_label: "Count Support Cases"
    group_item_label: "% Closed by AI"
    description: "% of support cases that were closed by AI."
    drill_fields: [ai_case_overview*]
    value_format_name: percent_2
  }

  measure: pct_support_cases_single_poc {
    type: number
    label: "% Support Cases Single POC"
    sql: ${count_support_cases_single_poc} / nullif(${count_support_cases}, 0) ;;
    group_label: "Count Support Cases"
    group_item_label: "% Single POC Resolved"
    description: "% of total support cases that were resolved with a single point of contact (POC)."
    drill_fields: [support_case_overview*]
    value_format_name: percent_2
  }

  measure: count_support_cases_with_zd_escalation {
    label: "Count Cases with Agent Escalation"
    type: count_distinct
    sql: ${support_case_id} ;;
    group_label: "Escalations (Agent)"
    filters: [has_zendesk_escalations: "yes"]
    description: "Unique count of support cases that were escalated by an agent in Zendesk."
    drill_fields: [escalations*]
  }

  measure: count_support_cases_with_zd_transfers {
    label: "Count Cases with ZD Transfers"
    type: count_distinct
    sql: ${support_case_id} ;;
    group_label: "Transfers"
    filters: [has_zendesk_transfers: "yes"]
    description: "Unique count of support cases that were transferred by an agent in Zendesk."
    drill_fields: [escalations*]
  }

  measure: count_support_cases_with_zd_ih_requests {
    label: "Count Cases with ZD IH Requests"
    type: count_distinct
    sql: ${support_case_id} ;;
    group_label: "Internal Help"
    filters: [has_zendesk_ih_requests: "yes"]
    description: "Unique count of support cases that had internal help requested on them."
    drill_fields: [escalations*]
  }

  measure: count_support_cases_with_zd_follow_ups {
    label: "Count Cases with ZD Follow-ups"
    type: count_distinct
    sql: ${support_case_id} ;;
    group_label: "Follow-ups"
    filters: [has_zendesk_follow_ups: "yes"]
    description: "Unique count of support cases that have a followup"
    drill_fields: [escalations*]
  }

  measure: count_support_cases_with_reopenings_by_end_user {
    label: "Count Cases with ZD End-User Reopenings"
    type: count_distinct
    sql: ${support_case_id} ;;
    group_label: "Reopenings"
    filters: [has_zendesk_reopenings_by_end_user: "yes"]
    description: "Unique count of support cases that have a reopening by the end user"
    drill_fields: [escalations*]
  }

  measure: pct_support_cases_with_reopenings {
    label: "% Reopen Rate"
    type: number
    sql: ${count_support_cases_with_reopenings_by_end_user}/nullif(${count_support_cases_from_zendesk}, 0) ;;
    group_label: "Reopenings"
    description: "Percentage of support cases that went to Zendesk, that were reopened by the end user"
    value_format_name: percent_2
    drill_fields: [escalations*]
  }

  measure: count_support_cases_with_ai_escalation {
    label: "Count Cases with AI Escalation"
    type: count_distinct
    sql: ${support_case_id} ;;
    group_label: "Escalations (AI)"
    filters: [was_escalated_from_ai: "yes"]
    description: "Unique count of support cases that were escalated to an agent by ai"
    drill_fields: [escalations*]
  }

  measure: sum_zd_escalations {
    label: "Count ZD Escalations"
    type: sum
    sql: ${escalations} ;;
    group_label: "Escalations (Agent)"
    description: "Total number of ZD escalations across the support cases"
    drill_fields: [escalations*]
  }

  measure: sum_zd_transfers {
    label: "Count ZD Transfers"
    type: sum
    sql: ${transfers} ;;
    group_label: "Transfers"
    description: "Total number of ZD transfers across the support cases"
    drill_fields: [escalations*]
  }

  measure: sum_zd_ih_requests {
    label: "Count ZD IH Requests"
    type: sum
    sql: ${ih_requests} ;;
    group_label: "Internal Help"
    description: "Total number of ZD IH requests across the support cases"
    drill_fields: [escalations*]
  }

  measure: sum_zd_follow_ups {
    label: "Count ZD Follow-ups"
    type: sum
    sql: ${follow_ups} ;;
    group_label: "Follow-ups"
    description: "Total number of ZD follow-ups across the support cases"
    drill_fields: [escalations*]
  }

  measure: sum_zd_follow_ups_by_end_user {
    label: "Count ZD Follow-ups by End-User"
    type: sum
    sql: ${follow_ups_by_end_user} ;;
    group_label: "Reopenings"
    description: "Total number of ZD follow-ups by the end user across the support cases"
    drill_fields: [escalations*]
  }

  measure: sum_zd_reopenings_by_end_user {
    label: "Count ZD Reopenings by End-User"
    type: sum
    sql: ${reopenings_by_end_user} ;;
    group_label: "Reopenings"
    description: "Total number of times tickets are reopened by the end user according to the CX volume logic"
    drill_fields: [escalations*]
  }

  measure: sum_zd_openings_from_hold {
    label: "Count ZD Openings from Hold"
    type: sum
    sql: ${openings_from_hold} ;;
    group_label: "Reopenings"
    description: "Total number of times tickets are opened from hold according to the CX volume logic"
    drill_fields: [escalations*]
  }

  measure: count_solved_by_first_contact {
    type: count_distinct
    sql: ${support_case_id} ;;
    group_label: "FCR"
    filters: [is_solved_with_first_contact: "yes"]
    description: "Unique count of support cases that were solved by just one agent"
    drill_fields: [support_case_overview*]
  }

  measure: count_closed_cases {
    type: count_distinct
    sql: ${support_case_id} ;;
    group_label: "Count Support Cases"
    filters: [is_closed: "yes"]
    description: "Unique count of support cases that are closed"
    drill_fields: [support_case_overview*]
  }

  measure: count_zd_csats_submitted {
    label: "Count ZD CSATs"
    type: sum
    sql: ${zd_csats_submitted} ;;
    group_label: "CSAT"
    description: "Number of ZD CSATs submitted"
    drill_fields: [csats*]
  }

  measure: count_negative_zd_csats_submitted {
    label: "Count Negative ZD CSATs"
    type: sum
    sql: ${negative_zd_csats_submitted} ;;
    group_label: "CSAT"
    description: "Number of negative ZD CSATs submitted"
    drill_fields: [csats*]
  }

  measure: sum_zd_csat_total_score {
    hidden: yes
    label: "Sum ZD CSATs"
    type: sum
    sql: ${zd_csat_total_score} ;;
    group_label: "CSAT"
    description: "Number of ZD CSATs submitted"
    drill_fields: [csats*]
  }

  measure: support_case_avg_csat {
    label: "Avg CSAT Score"
    type: number
    sql: ${sum_zd_csat_total_score} / NULLIF(${count_zd_csats_submitted}, 0) ;;
    value_format_name: "decimal_2"
    group_label: "CSAT"
    description: "Average CSATs score per support case (total score divided by number of submitted CSATs)"
  }

  measure: sum_agent_aisats_submitted {
    hidden: yes
    label: "Sum Agent AISAT Score"
    type: sum
    sql: ${agent_aisat_total_score} ;;
    group_label: "AISAT"
    description: "Total Agent AISAT score for cases handled by an agent"
    drill_fields: [aisats*]
  }

  measure: count_agent_aisats_submitted {
    hidden: yes
    label: "Count Agents AISATs "
    type: sum
    sql: ${agent_aisats_submitted} ;;
    group_label: "AISAT"
    description: "Number of Agent ZD AISATs submitted for cases handled by an agent"
    drill_fields: [aisats*]
  }

  measure: count_negative_ai_aisats_submitted {
    hidden: yes
    label: "Count Negative AI AISATs"
    type: sum
    sql: ${negative_agent_aisats_submitted} ;;
    group_label: "AISAT"
    description: "Number of negative AISATs submitted"
    drill_fields: [aisats*]
  }


  measure: sum_ai_aisats_submitted {
    hidden: yes
    label: "Sum AI AISAT Scores"
    type: sum
    sql: ${ai_aisat_total_score} ;;
    value_format: "0.00"
    group_label: "AISAT"
    description: "Total AISAT score for cases handled by AI"
    drill_fields: [aisats*]
  }

  measure: count_ai_aisats_submitted {
    hidden: yes
    label: "Count AI AISATs"
    type: sum
    sql: ${ai_aisats_submitted} ;;
    group_label: "AISAT"
    description: "Number of AISATs submitted for cases handled by AI"
    drill_fields: [aisats*]
  }

  measure: count_negative_ai_aisats_submitted {
    hidden: yes
    label: "Count Negative AI AISATs"
    type: sum
    sql: ${negative_ai_aisats_submitted} ;;
    group_label: "AISAT"
    description: "Number of negative AISATs submitted"
    drill_fields: [aisats*]
  }

  measure: avg_agents_aisat_score {
    type: number
    sql: ${sum_agent_aisats_submitted} / NULLIF(${count_agent_aisats_submitted}, 0) ;;
    value_format: "0.00"
    group_label: "AISAT"
    label: "Agents AISAT Score Avg"
    description: "Average ZD AISATs submitted for cases that were handled by an agent"
    drill_fields: [aisats*]
  }

  measure: avg_ai_aisat_score {
    type: number
    sql: ${sum_ai_aisats_submitted} / NULLIF(${count_ai_aisats_submitted}, 0) ;;
    value_format: "0.00"
    group_label: "AISAT"
    label: "AI AISAT Score Avg"
    description: "Average AI AISATs submitted for cases that were handled by an AI"
    drill_fields: [aisats*]
  }

  measure: sum_combined_aisats_submitted {
    hidden: yes
    label: "Combined(AI+Agent) AISAT Score Sum"
    type: number
    sql: ${sum_agent_aisats_submitted} + ${sum_ai_aisats_submitted} ;;
    group_label: "AISAT"
    description: "Total AISAT score for both Agent and AI-handled cases"
    value_format: "0.00"
    drill_fields: [aisats*]
  }

  measure: count_combined_aisats_submitted {
    hidden: yes
    label: "Combined(AI+Agent) AISAT Count"
    type: number
    sql: ${count_agent_aisats_submitted} + ${count_ai_aisats_submitted} ;;
    group_label: "AISAT"
    description: "Number of AISATs submitted for both Agent and AI-handled cases"
    drill_fields: [aisats*]
  }

  measure: avg_combined_aisat_score {
    label: "Combined(AI+Agent) AISAT Score Avg"
    type: number
    sql: ${sum_combined_aisats_submitted} / NULLIF(${count_combined_aisats_submitted}, 0) ;;
    value_format: "0.00"
    group_label: "AISAT"
    description: "Average AISAT score across all Agent and AI-handled cases"
    drill_fields: [aisats*]
  }

  measure: count_deel_ai_csats_submitted {
    hidden: yes
    label: "Count Deel AI CSATs"
    type: sum
    sql: ${deel_ai_csats_submitted} ;;
    group_label: "CSAT"
    description: "Number of Deel AI CSATs submitted"
  }

  measure: count_negative_deel_ai_csats_submitted {
    hidden: yes
    label: "Count Negative Deel AI CSATs"
    type: sum
    sql: ${negative_deel_ai_csats_submitted} ;;
    group_label: "CSAT"
    description: "Number of negative Deel AI CSATs submitted"
  }

  measure: count_csats_submitted {
    hidden: yes
    label: "Count CSATs"
    type: sum
    sql: ${csats_submitted} ;;
    group_label: "CSAT"
    description: "Number of CSATs submitted"
  }

  measure: count_negative_csats_submitted {
    hidden: yes
    label: "Count Negative CSATs"
    type: sum
    sql: ${negative_csats_submitted} ;;
    group_label: "CSAT"
    description: "Number of negative CSATs submitted"
  }

  measure: agent_escalation_rate {
    group_label: "Escalations (Agent)"
    type: number
    sql: ${count_support_cases_with_zd_escalation}/nullif(${count_support_cases_handled_by_agent}, 0) ;;
    value_format_name: percent_2
    description: "Percentage of support cases handled by an AGENT that are escalated"
    drill_fields: [escalations*]
  }

  measure: ai_escalation_rate {
    group_label: "Escalations (AI)"
    type: number
    sql: ${count_support_cases_with_ai_escalation}/nullif(${count_support_cases_from_ai}, 0) ;;
    value_format_name: percent_2
    description: "Percentage of support cases handled by AI that are escalated to an agent"
    drill_fields: [escalations*]
  }

  measure: first_contact_resolution_rate {
    label: "First Contact Resolution %"
    group_label: "FCR"
    type: number
    sql: ${count_solved_by_first_contact}/nullif(${count_closed_cases}, 0) ;;
    value_format_name: percent_2
    drill_fields: [support_case_overview*]
  }

  measure: sum_nrt_instances {
    hidden: yes
    label: "Sum of NRT Instances"
    group_label: "SLAs - NRT"
    type: sum
    sql: ${nrt_instances} ;;
  }

  measure: sum_total_nrt_business_seconds {
    hidden: yes
    label: "Sum of NRT Instances"
    group_label: "SLAs - NRT"
    type: sum
    sql: ${total_nrt_business_seconds} ;;
  }

  measure: sum_total_nrt_calendar_seconds {
    hidden: yes
    label: "Sum of NRT Instances"
    group_label: "SLAs - NRT"
    type: sum
    sql: ${total_nrt_calendar_seconds} ;;
  }

  measure: sum_total_nrt_business_minutes {
    hidden: yes
    label: "Sum of NRT Instances"
    group_label: "SLAs - NRT"
    type: sum
    sql: ${total_nrt_business_minutes} ;;
  }

  measure: sum_total_nrt_calendar_minutes {
    hidden: yes
    label: "Sum of NRT Instances"
    group_label: "SLAs - NRT"
    type: sum
    sql: ${total_nrt_calendar_minutes} ;;
  }

  measure: sum_total_nrt_business_hours {
    hidden: yes
    label: "Sum of NRT Instances"
    group_label: "SLAs - NRT"
    type: sum
    sql: ${total_nrt_business_hours} ;;
  }

  measure: sum_total_nrt_calendar_hours {
    hidden: yes
    label: "Sum of NRT Instances"
    group_label: "SLAs - NRT"
    type: sum
    sql: ${total_nrt_calendar_hours} ;;
  }

######################################################
#  Calendar Times - Totals
######################################################

measure: total_time_to_close_calendar_seconds {
  hidden: yes
  label: "Total Time to Close Calendar Seconds"
  group_label: "SLAs - TTC"
  group_item_label: "Total Calendar Seconds"
  type: sum
  sql: ${time_to_close_calendar_seconds} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

measure: total_agent_time_to_close_calendar_seconds {
  hidden: yes
  label: "Total Agent Time to Close Calendar Seconds"
  group_label: "SLAs - TTC"
  group_item_label: "Agent Total Calendar Seconds"
  type: sum
  sql: ${agent_time_to_close_calendar_seconds} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

measure: total_ai_time_to_close_calendar_seconds {
  hidden: yes
  label: "Total AI Time to Close Calendar Seconds"
  group_label: "SLAs - TTC"
  group_item_label: "AI Total Calendar Seconds"
  type: sum
  sql: ${ai_time_to_close_calendar_seconds} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

measure: pct_time_in_ai {
  label: "% Time in AI"
  group_label: "AI Time vs Agent Time"
  type: number
  sql: ${total_ai_time_to_close_calendar_seconds}/nullif(${total_time_to_close_calendar_seconds}, 0) ;;
  value_format_name: percent_2
  drill_fields: [slas*]
}

measure: pct_time_in_agent {
  label: "% Time in Agent"
  group_label: "AI Time vs Agent Time"
  type: number
  sql: ${total_agent_time_to_close_calendar_seconds}/nullif(${total_time_to_close_calendar_seconds}, 0) ;;
  value_format_name: percent_2
  drill_fields: [slas*]
}

######################################################
#  Calendar Minutes - Averages
######################################################

measure: avg_nrt_calendar_minutes {
  label: "Average NRT Calendar Minutes"
  group_label: "SLAs - NRT"
  group_item_label: "Average Calendar Minutes"
  type: number
  sql: ${sum_total_nrt_calendar_minutes}/nullif(${sum_nrt_instances},0) ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

measure: avg_frt_calendar_minutes {
  label: "Average FRT Calendar Minutes"
  group_label: "SLAs - FRT"
  group_item_label: "Average Calendar Minutes"
  type: average
  sql: ${frt_calendar_minutes} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

measure: avg_tpt_calendar_minutes {
  label: "Average TPT Calendar Minutes"
  group_label: "SLAs - TPT"
  group_item_label: "Average Calendar Minutes"
  type: average
  sql: ${tpt_calendar_minutes} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

measure: avg_time_to_close_calendar_minutes {
  label: "Average Time to Close Calendar Minutes"
  group_label: "SLAs - TTC"
  group_item_label: "Average Calendar Minutes"
  type: average
  sql: ${time_to_close_calendar_minutes} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

measure: avg_agent_time_to_close_calendar_minutes {
  label: "Average Agent Time to Close Calendar Minutes"
  group_label: "SLAs - TTC"
  group_item_label: "Agent Average Calendar Minutes"
  type: average
  sql: ${agent_time_to_close_calendar_minutes} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

measure: avg_ai_time_to_close_calendar_minutes {
  label: "Average AI Time to Close Calendar Minutes"
  group_label: "SLAs - TTC"
  group_item_label: "AI Average Calendar Minutes"
  type: average
  sql: ${ai_time_to_close_calendar_minutes} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

######################################################
#  Calendar Minutes - Medians
######################################################

measure: median_frt_calendar_minutes {
  label: "Median FRT Calendar Minutes"
  group_label: "SLAs - FRT"
  group_item_label: "Median Calendar Minutes"
  type: median
  sql: ${frt_calendar_minutes} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

  measure: median_nrt_calendar_minutes {
    label: "Median NRT Calendar Minutes"
    group_label: "SLAs - FRT"
    group_item_label: "Median Calendar Minutes"
    type: median
    sql: ${nrt_calendar_minutes} ;;
    value_format_name: decimal_1
    drill_fields: [slas*]
  }

measure: median_tpt_calendar_minutes {
  label: "Median TPT Calendar Minutes"
  group_label: "SLAs - TPT"
  group_item_label: "Median Calendar Minutes"
  type: median
  sql: ${tpt_calendar_minutes} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

measure: median_time_to_close_calendar_minutes {
  label: "Median Time to Close Calendar Minutes"
  group_label: "SLAs - TTC"
  group_item_label: "Median Calendar Minutes"
  type: median
  sql: ${time_to_close_calendar_minutes} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

measure: median_agent_time_to_close_calendar_minutes {
  label: "Median Agent Time to Close Calendar Minutes"
  group_label: "SLAs - TTC"
  group_item_label: "Agent Median Calendar Minutes"
  type: median
  sql: ${agent_time_to_close_calendar_minutes} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

  measure: median_ai_time_to_close_calendar_minutes {
    label: "Median AI Time to Close Calendar Minutes"
    group_label: "SLAs - TTC"
    group_item_label: "AI Median Calendar Minutes"
    type: median
    sql: ${ai_time_to_close_calendar_minutes} ;;
    value_format_name: decimal_1
    drill_fields: [slas*]
  }

######################################################
#  Calendar Minutes - Percentiles
######################################################

  measure: frt_calendar_minutes_percentile {
    label: "{% if percentile_picker._parameter_value == '0.99' %}p99{%
    elsif percentile_picker._parameter_value == '0.95' %}p95{%
    elsif percentile_picker._parameter_value == '0.90' %}p90{%
    elsif percentile_picker._parameter_value == '0.85' %}p85{%
    elsif percentile_picker._parameter_value == '0.80' %}p80{%
    elsif percentile_picker._parameter_value == '0.75' %}p75 (Q3){%
    elsif percentile_picker._parameter_value == '0.70' %}p70{%
    elsif percentile_picker._parameter_value == '0.65' %}p65{%
    elsif percentile_picker._parameter_value == '0.60' %}p60{%
    elsif percentile_picker._parameter_value == '0.55' %}p55{%
    elsif percentile_picker._parameter_value == '0.5' %}p50 (Median){%
    elsif percentile_picker._parameter_value == '0.45' %}p45{%
    elsif percentile_picker._parameter_value == '0.40' %}p40{%
    elsif percentile_picker._parameter_value == '0.35' %}p35{%
    elsif percentile_picker._parameter_value == '0.30' %}p30{%
    elsif percentile_picker._parameter_value == '0.25' %}p25 (Q1){%
    elsif percentile_picker._parameter_value == '0.20' %}p20{%
    elsif percentile_picker._parameter_value == '0.15' %}p15{%
    elsif percentile_picker._parameter_value == '0.10' %}p10{%
    elsif percentile_picker._parameter_value == '0.05' %}p5{%
    else %}⚠️ Select Percentile with Picker! ⚠️{% endif %} for FRT Calendar Minutes"
    group_label: "SLAs - FRT"
    group_item_label: "Percentiles Calendar Minutes (Use with Percentile Picker Filter)"
    type: number
    sql: approx_percentile(${frt_calendar_minutes}, {% parameter percentile_picker %}) ;;
    value_format_name: decimal_2
    drill_fields: [slas*]
    description: "Calculates the percentile of FRT Calendar Minutes based on the 'Percentile Picker' parameter. Use the parameter to select which percentile to display (e.g., p50, p75, p95)."
  }

  measure: nrt_calendar_minutes_percentile {
    label: "{% if percentile_picker._parameter_value == '0.99' %}p99{%
    elsif percentile_picker._parameter_value == '0.95' %}p95{%
    elsif percentile_picker._parameter_value == '0.90' %}p90{%
    elsif percentile_picker._parameter_value == '0.85' %}p85{%
    elsif percentile_picker._parameter_value == '0.80' %}p80{%
    elsif percentile_picker._parameter_value == '0.75' %}p75 (Q3){%
    elsif percentile_picker._parameter_value == '0.70' %}p70{%
    elsif percentile_picker._parameter_value == '0.65' %}p65{%
    elsif percentile_picker._parameter_value == '0.60' %}p60{%
    elsif percentile_picker._parameter_value == '0.55' %}p55{%
    elsif percentile_picker._parameter_value == '0.5' %}p50 (Median){%
    elsif percentile_picker._parameter_value == '0.45' %}p45{%
    elsif percentile_picker._parameter_value == '0.40' %}p40{%
    elsif percentile_picker._parameter_value == '0.35' %}p35{%
    elsif percentile_picker._parameter_value == '0.30' %}p30{%
    elsif percentile_picker._parameter_value == '0.25' %}p25 (Q1){%
    elsif percentile_picker._parameter_value == '0.20' %}p20{%
    elsif percentile_picker._parameter_value == '0.15' %}p15{%
    elsif percentile_picker._parameter_value == '0.10' %}p10{%
    elsif percentile_picker._parameter_value == '0.05' %}p5{%
    else %}⚠️ Select Percentile with Picker! ⚠️{% endif %} for NRT Calendar Minutes"
    group_label: "SLAs - NRT"
    group_item_label: "Percentiles Calendar Minutes (Use with Percentile Picker Filter)"
    type: number
    sql: approx_percentile(${nrt_calendar_minutes}, {% parameter percentile_picker %}) ;;
    value_format_name: decimal_2
    drill_fields: [slas*]
    description: "Calculates the percentile of NRT Calendar Minutes based on the 'Percentile Picker' parameter. Use the parameter to select which percentile to display (e.g., p50, p75, p95)."
  }

  measure: tpt_calendar_minutes_percentile {
    label: "{% if percentile_picker._parameter_value == '0.99' %}p99{%
    elsif percentile_picker._parameter_value == '0.95' %}p95{%
    elsif percentile_picker._parameter_value == '0.90' %}p90{%
    elsif percentile_picker._parameter_value == '0.85' %}p85{%
    elsif percentile_picker._parameter_value == '0.80' %}p80{%
    elsif percentile_picker._parameter_value == '0.75' %}p75 (Q3){%
    elsif percentile_picker._parameter_value == '0.70' %}p70{%
    elsif percentile_picker._parameter_value == '0.65' %}p65{%
    elsif percentile_picker._parameter_value == '0.60' %}p60{%
    elsif percentile_picker._parameter_value == '0.55' %}p55{%
    elsif percentile_picker._parameter_value == '0.5' %}p50 (Median){%
    elsif percentile_picker._parameter_value == '0.45' %}p45{%
    elsif percentile_picker._parameter_value == '0.40' %}p40{%
    elsif percentile_picker._parameter_value == '0.35' %}p35{%
    elsif percentile_picker._parameter_value == '0.30' %}p30{%
    elsif percentile_picker._parameter_value == '0.25' %}p25 (Q1){%
    elsif percentile_picker._parameter_value == '0.20' %}p20{%
    elsif percentile_picker._parameter_value == '0.15' %}p15{%
    elsif percentile_picker._parameter_value == '0.10' %}p10{%
    elsif percentile_picker._parameter_value == '0.05' %}p5{%
    else %}⚠️ Select Percentile with Picker! ⚠️{% endif %} for TPT Calendar Minutes"
    group_label: "SLAs - TPT"
    group_item_label: "Percentiles Calendar Minutes (Use with Percentile Picker Filter)"
    type: number
    sql: approx_percentile(${tpt_calendar_minutes}, {% parameter percentile_picker %}) ;;
    value_format_name: decimal_2
    drill_fields: [slas*]
    description: "Calculates the percentile of TPT Calendar Minutes based on the 'Percentile Picker' parameter. Use the parameter to select which percentile to display (e.g., p50, p75, p95)."
  }

  measure: time_to_close_calendar_minutes_percentile {
    label: "{% if percentile_picker._parameter_value == '0.99' %}p99{%
    elsif percentile_picker._parameter_value == '0.95' %}p95{%
    elsif percentile_picker._parameter_value == '0.90' %}p90{%
    elsif percentile_picker._parameter_value == '0.85' %}p85{%
    elsif percentile_picker._parameter_value == '0.80' %}p80{%
    elsif percentile_picker._parameter_value == '0.75' %}p75 (Q3){%
    elsif percentile_picker._parameter_value == '0.70' %}p70{%
    elsif percentile_picker._parameter_value == '0.65' %}p65{%
    elsif percentile_picker._parameter_value == '0.60' %}p60{%
    elsif percentile_picker._parameter_value == '0.55' %}p55{%
    elsif percentile_picker._parameter_value == '0.5' %}p50 (Median){%
    elsif percentile_picker._parameter_value == '0.45' %}p45{%
    elsif percentile_picker._parameter_value == '0.40' %}p40{%
    elsif percentile_picker._parameter_value == '0.35' %}p35{%
    elsif percentile_picker._parameter_value == '0.30' %}p30{%
    elsif percentile_picker._parameter_value == '0.25' %}p25 (Q1){%
    elsif percentile_picker._parameter_value == '0.20' %}p20{%
    elsif percentile_picker._parameter_value == '0.15' %}p15{%
    elsif percentile_picker._parameter_value == '0.10' %}p10{%
    elsif percentile_picker._parameter_value == '0.05' %}p5{%
    else %}⚠️ Select Percentile with Picker! ⚠️{% endif %} for Time to Close Calendar Minutes"
    group_label: "SLAs - TTC"
    group_item_label: "Percentiles Calendar Minutes (Use with Percentile Picker Filter)"
    type: number
    sql: approx_percentile(${time_to_close_calendar_minutes}, {% parameter percentile_picker %}) ;;
    value_format_name: decimal_2
    drill_fields: [slas*]
    description: "Calculates the percentile of Time to Close Calendar Minutes based on the 'Percentile Picker' parameter. Use the parameter to select which percentile to display (e.g., p50, p75, p95)."
  }

  measure: agent_time_to_close_calendar_minutes_percentile {
    label: "{% if percentile_picker._parameter_value == '0.99' %}p99{%
    elsif percentile_picker._parameter_value == '0.95' %}p95{%
    elsif percentile_picker._parameter_value == '0.90' %}p90{%
    elsif percentile_picker._parameter_value == '0.85' %}p85{%
    elsif percentile_picker._parameter_value == '0.80' %}p80{%
    elsif percentile_picker._parameter_value == '0.75' %}p75 (Q3){%
    elsif percentile_picker._parameter_value == '0.70' %}p70{%
    elsif percentile_picker._parameter_value == '0.65' %}p65{%
    elsif percentile_picker._parameter_value == '0.60' %}p60{%
    elsif percentile_picker._parameter_value == '0.55' %}p55{%
    elsif percentile_picker._parameter_value == '0.5' %}p50 (Median){%
    elsif percentile_picker._parameter_value == '0.45' %}p45{%
    elsif percentile_picker._parameter_value == '0.40' %}p40{%
    elsif percentile_picker._parameter_value == '0.35' %}p35{%
    elsif percentile_picker._parameter_value == '0.30' %}p30{%
    elsif percentile_picker._parameter_value == '0.25' %}p25 (Q1){%
    elsif percentile_picker._parameter_value == '0.20' %}p20{%
    elsif percentile_picker._parameter_value == '0.15' %}p15{%
    elsif percentile_picker._parameter_value == '0.10' %}p10{%
    elsif percentile_picker._parameter_value == '0.05' %}p5{%
    else %}⚠️ Select Percentile with Picker! ⚠️{% endif %} for Agent Time to Close Calendar Minutes"
    group_label: "SLAs - TTC"
    group_item_label: "Agent Percentiles Calendar Minutes (Use with Percentile Picker Filter)"
    type: number
    sql: approx_percentile(${agent_time_to_close_calendar_minutes}, {% parameter percentile_picker %}) ;;
    value_format_name: decimal_2
    drill_fields: [slas*]
    description: "Calculates the percentile of Agent Time to Close Calendar Minutes based on the 'Percentile Picker' parameter. Use the parameter to select which percentile to display (e.g., p50, p75, p95)."
  }

  measure: ai_time_to_close_calendar_minutes_percentile {
    label: "{% if percentile_picker._parameter_value == '0.99' %}p99{%
    elsif percentile_picker._parameter_value == '0.95' %}p95{%
    elsif percentile_picker._parameter_value == '0.90' %}p90{%
    elsif percentile_picker._parameter_value == '0.85' %}p85{%
    elsif percentile_picker._parameter_value == '0.80' %}p80{%
    elsif percentile_picker._parameter_value == '0.75' %}p75 (Q3){%
    elsif percentile_picker._parameter_value == '0.70' %}p70{%
    elsif percentile_picker._parameter_value == '0.65' %}p65{%
    elsif percentile_picker._parameter_value == '0.60' %}p60{%
    elsif percentile_picker._parameter_value == '0.55' %}p55{%
    elsif percentile_picker._parameter_value == '0.5' %}p50 (Median){%
    elsif percentile_picker._parameter_value == '0.45' %}p45{%
    elsif percentile_picker._parameter_value == '0.40' %}p40{%
    elsif percentile_picker._parameter_value == '0.35' %}p35{%
    elsif percentile_picker._parameter_value == '0.30' %}p30{%
    elsif percentile_picker._parameter_value == '0.25' %}p25 (Q1){%
    elsif percentile_picker._parameter_value == '0.20' %}p20{%
    elsif percentile_picker._parameter_value == '0.15' %}p15{%
    elsif percentile_picker._parameter_value == '0.10' %}p10{%
    elsif percentile_picker._parameter_value == '0.05' %}p5{%
    else %}⚠️ Select Percentile with Picker! ⚠️{% endif %} for AI Time to Close Calendar Minutes"
    group_label: "SLAs - TTC"
    group_item_label: "AI Percentiles Calendar Minutes (Use with Percentile Picker Filter)"
    type: number
    sql: approx_percentile(${ai_time_to_close_calendar_minutes}, {% parameter percentile_picker %}) ;;
    value_format_name: decimal_2
    drill_fields: [slas*]
    description: "Calculates the percentile of AI Time to Close Calendar Minutes based on the 'Percentile Picker' parameter. Use the parameter to select which percentile to display (e.g., p50, p75, p95)."
  }




######################################################
#  Business Minutes - Averages
######################################################

measure: avg_nrt_business_minutes {
  label: "Average NRT Business Minutes"
  group_label: "SLAs - NRT"
  group_item_label: "Average Business Minutes"
  type: number
  sql: ${sum_total_nrt_business_minutes}/nullif(${sum_nrt_instances},0) ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

measure: avg_frt_business_minutes {
  label: "Average FRT Business Minutes"
  group_label: "SLAs - FRT"
  group_item_label: "Average Business Minutes"
  type: average
  sql: ${frt_business_minutes} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

measure: avg_tpt_business_minutes {
  label: "Average TPT Business Minutes"
  group_label: "SLAs - TPT"
  group_item_label: "Average Business Minutes"
  type: average
  sql: ${tpt_business_minutes} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

measure: avg_time_to_close_business_minutes {
  label: "Average Time to Close Business Minutes"
  group_label: "SLAs - TTC"
  group_item_label: "Average Business Minutes"
  type: average
  sql: ${time_to_close_business_minutes} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

measure: avg_agent_time_to_close_business_minutes {
  label: "Average Agent Time to Close Business Minutes"
  group_label: "SLAs - TTC"
  group_item_label: "Agent Average Business Minutes"
  type: average
  sql: ${agent_time_to_close_business_minutes} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

measure: avg_ai_time_to_close_business_minutes {
  label: "Average AI Time to Close Business Minutes"
  group_label: "SLAs - TTC"
  group_item_label: "AI Average Business Minutes"
  type: average
  sql: ${ai_time_to_close_business_minutes} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

######################################################
#  Business Minutes - Medians
######################################################

measure: median_frt_business_minutes {
  label: "Median FRT Business Minutes"
  group_label: "SLAs - FRT"
  group_item_label: "Median Business Minutes"
  type: median
  sql: ${frt_business_minutes} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

  measure: median_nrt_business_minutes {
    label: "Median NRT Business Minutes"
    group_label: "SLAs - NRT"
    group_item_label: "Median Business Minutes"
    type: median
    sql: ${nrt_business_minutes} ;;
    value_format_name: decimal_1
    drill_fields: [slas*]
  }

measure: median_tpt_business_minutes {
  label: "Median TPT Business Minutes"
  group_label: "SLAs - TPT"
  group_item_label: "Median Business Minutes"
  type: median
  sql: ${tpt_business_minutes} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

measure: median_time_to_close_business_minutes {
  label: "Median Time to Close Business Minutes"
  group_label: "SLAs - TTC"
  group_item_label: "Median Business Minutes"
  type: median
  sql: ${time_to_close_business_minutes} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

measure: median_agent_time_to_close_business_minutes {
  label: "Median Agent Time to Close Business Minutes"
  group_label: "SLAs - TTC"
  group_item_label: "Agent Median Business Minutes"
  type: median
  sql: ${agent_time_to_close_business_minutes} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

measure: median_ai_time_to_close_business_minutes {
  label: "Median AI Time to Close Business Minutes"
  group_label: "SLAs - TTC"
  group_item_label: "AI Median Business Minutes"
  type: median
  sql: ${ai_time_to_close_business_minutes} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

#####################################################
#  Business Minutes - Percentiles
######################################################

  measure: frt_business_minutes_percentile {
    label: "{% if percentile_picker._parameter_value == '0.99' %}p99{%
    elsif percentile_picker._parameter_value == '0.95' %}p95{%
    elsif percentile_picker._parameter_value == '0.90' %}p90{%
    elsif percentile_picker._parameter_value == '0.85' %}p85{%
    elsif percentile_picker._parameter_value == '0.80' %}p80{%
    elsif percentile_picker._parameter_value == '0.75' %}p75 (Q3){%
    elsif percentile_picker._parameter_value == '0.70' %}p70{%
    elsif percentile_picker._parameter_value == '0.65' %}p65{%
    elsif percentile_picker._parameter_value == '0.60' %}p60{%
    elsif percentile_picker._parameter_value == '0.55' %}p55{%
    elsif percentile_picker._parameter_value == '0.5' %}p50 (Median){%
    elsif percentile_picker._parameter_value == '0.45' %}p45{%
    elsif percentile_picker._parameter_value == '0.40' %}p40{%
    elsif percentile_picker._parameter_value == '0.35' %}p35{%
    elsif percentile_picker._parameter_value == '0.30' %}p30{%
    elsif percentile_picker._parameter_value == '0.25' %}p25 (Q1){%
    elsif percentile_picker._parameter_value == '0.20' %}p20{%
    elsif percentile_picker._parameter_value == '0.15' %}p15{%
    elsif percentile_picker._parameter_value == '0.10' %}p10{%
    elsif percentile_picker._parameter_value == '0.05' %}p5{%
    else %}⚠️ Select Percentile with Picker! ⚠️{% endif %} for FRT Business Minutes"
    group_label: "SLAs - FRT"
    group_item_label: "Percentiles Business Minutes (Use with Percentile Picker Filter)"
    type: number
    sql: approx_percentile(${frt_business_minutes}, {% parameter percentile_picker %}) ;;
    value_format_name: decimal_2
    drill_fields: [slas*]
    description: "Calculates the percentile of FRT Business Minutes based on the 'Percentile Picker' parameter. Use the parameter to select which percentile to display (e.g., p50, p75, p95)."
  }

  measure: nrt_business_minutes_percentile {
    label: "{% if percentile_picker._parameter_value == '0.99' %}p99{%
    elsif percentile_picker._parameter_value == '0.95' %}p95{%
    elsif percentile_picker._parameter_value == '0.90' %}p90{%
    elsif percentile_picker._parameter_value == '0.85' %}p85{%
    elsif percentile_picker._parameter_value == '0.80' %}p80{%
    elsif percentile_picker._parameter_value == '0.75' %}p75 (Q3){%
    elsif percentile_picker._parameter_value == '0.70' %}p70{%
    elsif percentile_picker._parameter_value == '0.65' %}p65{%
    elsif percentile_picker._parameter_value == '0.60' %}p60{%
    elsif percentile_picker._parameter_value == '0.55' %}p55{%
    elsif percentile_picker._parameter_value == '0.5' %}p50 (Median){%
    elsif percentile_picker._parameter_value == '0.45' %}p45{%
    elsif percentile_picker._parameter_value == '0.40' %}p40{%
    elsif percentile_picker._parameter_value == '0.35' %}p35{%
    elsif percentile_picker._parameter_value == '0.30' %}p30{%
    elsif percentile_picker._parameter_value == '0.25' %}p25 (Q1){%
    elsif percentile_picker._parameter_value == '0.20' %}p20{%
    elsif percentile_picker._parameter_value == '0.15' %}p15{%
    elsif percentile_picker._parameter_value == '0.10' %}p10{%
    elsif percentile_picker._parameter_value == '0.05' %}p5{%
    else %}⚠️ Select Percentile with Picker! ⚠️{% endif %} for NRT Business Minutes"
    group_label: "SLAs - NRT"
    group_item_label: "Percentiles Business Minutes (Use with Percentile Picker Filter)"
    type: number
    sql: approx_percentile(${nrt_business_minutes}, {% parameter percentile_picker %}) ;;
    value_format_name: decimal_2
    drill_fields: [slas*]
    description: "Calculates the percentile of NRT Business Minutes based on the 'Percentile Picker' parameter. Use the parameter to select which percentile to display (e.g., p50, p75, p95)."
  }

  measure: tpt_business_minutes_percentile {
    label: "{% if percentile_picker._parameter_value == '0.99' %}p99{%
    elsif percentile_picker._parameter_value == '0.95' %}p95{%
    elsif percentile_picker._parameter_value == '0.90' %}p90{%
    elsif percentile_picker._parameter_value == '0.85' %}p85{%
    elsif percentile_picker._parameter_value == '0.80' %}p80{%
    elsif percentile_picker._parameter_value == '0.75' %}p75 (Q3){%
    elsif percentile_picker._parameter_value == '0.70' %}p70{%
    elsif percentile_picker._parameter_value == '0.65' %}p65{%
    elsif percentile_picker._parameter_value == '0.60' %}p60{%
    elsif percentile_picker._parameter_value == '0.55' %}p55{%
    elsif percentile_picker._parameter_value == '0.5' %}p50 (Median){%
    elsif percentile_picker._parameter_value == '0.45' %}p45{%
    elsif percentile_picker._parameter_value == '0.40' %}p40{%
    elsif percentile_picker._parameter_value == '0.35' %}p35{%
    elsif percentile_picker._parameter_value == '0.30' %}p30{%
    elsif percentile_picker._parameter_value == '0.25' %}p25 (Q1){%
    elsif percentile_picker._parameter_value == '0.20' %}p20{%
    elsif percentile_picker._parameter_value == '0.15' %}p15{%
    elsif percentile_picker._parameter_value == '0.10' %}p10{%
    elsif percentile_picker._parameter_value == '0.05' %}p5{%
    else %}⚠️ Select Percentile with Picker! ⚠️{% endif %} for TPT Business Minutes"
    group_label: "SLAs - TPT"
    group_item_label: "Percentiles Business Minutes (Use with Percentile Picker Filter)"
    type: number
    sql: approx_percentile(${tpt_business_minutes}, {% parameter percentile_picker %}) ;;
    value_format_name: decimal_2
    drill_fields: [slas*]
    description: "Calculates the percentile of TPT Business Minutes based on the 'Percentile Picker' parameter. Use the parameter to select which percentile to display (e.g., p50, p75, p95)."
  }

  measure: time_to_close_business_minutes_percentile {
    label: "{% if percentile_picker._parameter_value == '0.99' %}p99{%
    elsif percentile_picker._parameter_value == '0.95' %}p95{%
    elsif percentile_picker._parameter_value == '0.90' %}p90{%
    elsif percentile_picker._parameter_value == '0.85' %}p85{%
    elsif percentile_picker._parameter_value == '0.80' %}p80{%
    elsif percentile_picker._parameter_value == '0.75' %}p75 (Q3){%
    elsif percentile_picker._parameter_value == '0.70' %}p70{%
    elsif percentile_picker._parameter_value == '0.65' %}p65{%
    elsif percentile_picker._parameter_value == '0.60' %}p60{%
    elsif percentile_picker._parameter_value == '0.55' %}p55{%
    elsif percentile_picker._parameter_value == '0.5' %}p50 (Median){%
    elsif percentile_picker._parameter_value == '0.45' %}p45{%
    elsif percentile_picker._parameter_value == '0.40' %}p40{%
    elsif percentile_picker._parameter_value == '0.35' %}p35{%
    elsif percentile_picker._parameter_value == '0.30' %}p30{%
    elsif percentile_picker._parameter_value == '0.25' %}p25 (Q1){%
    elsif percentile_picker._parameter_value == '0.20' %}p20{%
    elsif percentile_picker._parameter_value == '0.15' %}p15{%
    elsif percentile_picker._parameter_value == '0.10' %}p10{%
    elsif percentile_picker._parameter_value == '0.05' %}p5{%
    else %}⚠️ Select Percentile with Picker! ⚠️{% endif %} for Time to Close Business Minutes"
    group_label: "SLAs - TTC"
    group_item_label: "Percentiles Business Minutes (Use with Percentile Picker Filter)"
    type: number
    sql: approx_percentile(${time_to_close_business_minutes}, {% parameter percentile_picker %}) ;;
    value_format_name: decimal_2
    drill_fields: [slas*]
    description: "Calculates the percentile of Time to Close Business Minutes based on the 'Percentile Picker' parameter. Use the parameter to select which percentile to display (e.g., p50, p75, p95)."
  }

  measure: agent_time_to_close_business_minutes_percentile {
    label: "{% if percentile_picker._parameter_value == '0.99' %}p99{%
    elsif percentile_picker._parameter_value == '0.95' %}p95{%
    elsif percentile_picker._parameter_value == '0.90' %}p90{%
    elsif percentile_picker._parameter_value == '0.85' %}p85{%
    elsif percentile_picker._parameter_value == '0.80' %}p80{%
    elsif percentile_picker._parameter_value == '0.75' %}p75 (Q3){%
    elsif percentile_picker._parameter_value == '0.70' %}p70{%
    elsif percentile_picker._parameter_value == '0.65' %}p65{%
    elsif percentile_picker._parameter_value == '0.60' %}p60{%
    elsif percentile_picker._parameter_value == '0.55' %}p55{%
    elsif percentile_picker._parameter_value == '0.5' %}p50 (Median){%
    elsif percentile_picker._parameter_value == '0.45' %}p45{%
    elsif percentile_picker._parameter_value == '0.40' %}p40{%
    elsif percentile_picker._parameter_value == '0.35' %}p35{%
    elsif percentile_picker._parameter_value == '0.30' %}p30{%
    elsif percentile_picker._parameter_value == '0.25' %}p25 (Q1){%
    elsif percentile_picker._parameter_value == '0.20' %}p20{%
    elsif percentile_picker._parameter_value == '0.15' %}p15{%
    elsif percentile_picker._parameter_value == '0.10' %}p10{%
    elsif percentile_picker._parameter_value == '0.05' %}p5{%
    else %}⚠️ Select Percentile with Picker! ⚠️{% endif %} for Agent Time to Close Business Minutes"
    group_label: "SLAs - TTC"
    group_item_label: "Agent Percentiles Business Minutes (Use with Percentile Picker Filter)"
    type: number
    sql: approx_percentile(${agent_time_to_close_business_minutes}, {% parameter percentile_picker %}) ;;
    value_format_name: decimal_2
    drill_fields: [slas*]
    description: "Calculates the percentile of Agent Time to Close Business Minutes based on the 'Percentile Picker' parameter. Use the parameter to select which percentile to display (e.g., p50, p75, p95)."
  }

  measure: ai_time_to_close_business_minutes_percentile {
    label: "{% if percentile_picker._parameter_value == '0.99' %}p99{%
    elsif percentile_picker._parameter_value == '0.95' %}p95{%
    elsif percentile_picker._parameter_value == '0.90' %}p90{%
    elsif percentile_picker._parameter_value == '0.85' %}p85{%
    elsif percentile_picker._parameter_value == '0.80' %}p80{%
    elsif percentile_picker._parameter_value == '0.75' %}p75 (Q3){%
    elsif percentile_picker._parameter_value == '0.70' %}p70{%
    elsif percentile_picker._parameter_value == '0.65' %}p65{%
    elsif percentile_picker._parameter_value == '0.60' %}p60{%
    elsif percentile_picker._parameter_value == '0.55' %}p55{%
    elsif percentile_picker._parameter_value == '0.5' %}p50 (Median){%
    elsif percentile_picker._parameter_value == '0.45' %}p45{%
    elsif percentile_picker._parameter_value == '0.40' %}p40{%
    elsif percentile_picker._parameter_value == '0.35' %}p35{%
    elsif percentile_picker._parameter_value == '0.30' %}p30{%
    elsif percentile_picker._parameter_value == '0.25' %}p25 (Q1){%
    elsif percentile_picker._parameter_value == '0.20' %}p20{%
    elsif percentile_picker._parameter_value == '0.15' %}p15{%
    elsif percentile_picker._parameter_value == '0.10' %}p10{%
    elsif percentile_picker._parameter_value == '0.05' %}p5{%
    else %}⚠️ Select Percentile with Picker! ⚠️{% endif %} for AI Time to Close Business Minutes"
    group_label: "SLAs - TTC"
    group_item_label: "AI Percentiles Business Minutes (Use with Percentile Picker Filter)"
    type: number
    sql: approx_percentile(${ai_time_to_close_business_minutes}, {% parameter percentile_picker %}) ;;
    value_format_name: decimal_2
    drill_fields: [slas*]
    description: "Calculates the percentile of AI Time to Close Business Minutes based on the 'Percentile Picker' parameter. Use the parameter to select which percentile to display (e.g., p50, p75, p95)."
  }



######################################################
#  Calendar Hours - Averages
######################################################

measure: avg_nrt_calendar_hours {
  label: "Average NRT Calendar Hours"
  group_label: "SLAs - NRT"
  group_item_label: "Average Calendar Hours"
  type: number
  sql: ${sum_total_nrt_calendar_hours}/nullif(${sum_nrt_instances},0) ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

measure: avg_frt_calendar_hours {
  label: "Average FRT Calendar Hours"
  group_label: "SLAs - FRT"
  group_item_label: "Average Calendar Hours"
  type: average
  sql: ${frt_calendar_hours} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

measure: avg_tpt_calendar_hours {
  label: "Average TPT Calendar Hours"
  group_label: "SLAs - TPT"
  group_item_label: "Average Calendar Hours"
  type: average
  sql: ${tpt_calendar_hours} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

measure: avg_time_to_close_calendar_hours {
  label: "Average Time to Close Calendar Hours"
  group_label: "SLAs - TTC"
  group_item_label: "Average Calendar Hours"
  type: average
  sql: ${time_to_close_calendar_hours} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

measure: avg_agent_time_to_close_calendar_hours {
  label: "Average Agent Time to Close Calendar Hours"
  group_label: "SLAs - TTC"
  group_item_label: "Agent Average Calendar Hours"
  type: average
  sql: ${agent_time_to_close_calendar_hours} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

measure: avg_ai_time_to_close_calendar_hours {
  label: "Average AI Time to Close Calendar Hours"
  group_label: "SLAs - TTC"
  group_item_label: "AI Average Calendar Hours"
  type: average
  sql: ${ai_time_to_close_calendar_hours} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

######################################################
#  Calendar Hours - Medians
######################################################

measure: median_frt_calendar_hours {
  label: "Median FRT Calendar Hours"
  group_label: "SLAs - FRT"
  group_item_label: "Median Calendar Hours"
  type: median
  sql: ${frt_calendar_hours} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

  measure: median_nrt_calendar_hours {
    label: "Median NRT Calendar Hours"
    group_label: "SLAs - NRT"
    group_item_label: "Median Calendar Hours"
    type: median
    sql: ${total_nrt_calendar_hours} ;;
    value_format_name: decimal_1
    drill_fields: [slas*]
  }

measure: median_tpt_calendar_hours {
  label: "Median TPT Calendar Hours"
  group_label: "SLAs - TPT"
  group_item_label: "Median Calendar Hours"
  type: median
  sql: ${tpt_calendar_hours} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

measure: median_time_to_close_calendar_hours {
  label: "Median Time to Close Calendar Hours"
  group_label: "SLAs - TTC"
  group_item_label: "Median Calendar Hours"
  type: median
  sql: ${time_to_close_calendar_hours} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

measure: median_agent_time_to_close_calendar_hours {
  label: "Median Agent Time to Close Calendar Hours"
  group_label: "SLAs - TTC"
  group_item_label: "Agent Median Calendar Hours"
  type: median
  sql: ${agent_time_to_close_calendar_hours} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

measure: median_ai_time_to_close_calendar_hours {
  label: "Median AI Time to Close Calendar Hours"
  group_label: "SLAs - TTC"
  group_item_label: "AI Median Calendar Hours"
  type: median
  sql: ${ai_time_to_close_calendar_hours} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

######################################################
#  Calendar Hours - Percentiles
######################################################

  measure: frt_calendar_hours_percentile {
    label: "{% if percentile_picker._parameter_value == '0.99' %}p99{%
    elsif percentile_picker._parameter_value == '0.95' %}p95{%
    elsif percentile_picker._parameter_value == '0.90' %}p90{%
    elsif percentile_picker._parameter_value == '0.85' %}p85{%
    elsif percentile_picker._parameter_value == '0.80' %}p80{%
    elsif percentile_picker._parameter_value == '0.75' %}p75 (Q3){%
    elsif percentile_picker._parameter_value == '0.70' %}p70{%
    elsif percentile_picker._parameter_value == '0.65' %}p65{%
    elsif percentile_picker._parameter_value == '0.60' %}p60{%
    elsif percentile_picker._parameter_value == '0.55' %}p55{%
    elsif percentile_picker._parameter_value == '0.5' %}p50 (Median){%
    elsif percentile_picker._parameter_value == '0.45' %}p45{%
    elsif percentile_picker._parameter_value == '0.40' %}p40{%
    elsif percentile_picker._parameter_value == '0.35' %}p35{%
    elsif percentile_picker._parameter_value == '0.30' %}p30{%
    elsif percentile_picker._parameter_value == '0.25' %}p25 (Q1){%
    elsif percentile_picker._parameter_value == '0.20' %}p20{%
    elsif percentile_picker._parameter_value == '0.15' %}p15{%
    elsif percentile_picker._parameter_value == '0.10' %}p10{%
    elsif percentile_picker._parameter_value == '0.05' %}p5{%
    else %}⚠️ Select Percentile with Picker! ⚠️{% endif %} for FRT Calendar Hours"
    group_label: "SLAs - FRT"
    group_item_label: "Percentiles Calendar Hours (Use with Percentile Picker Filter)"
    type: number
    sql: approx_percentile(${frt_calendar_hours}, {% parameter percentile_picker %}) ;;
    value_format_name: decimal_2
    drill_fields: [slas*]
    description: "Calculates the percentile of FRT Calendar Hours based on the 'Percentile Picker' parameter. Use the parameter to select which percentile to display (e.g., p50, p75, p95)."
  }

  measure: nrt_calendar_hours_percentile {
    label: "{% if percentile_picker._parameter_value == '0.99' %}p99{%
    elsif percentile_picker._parameter_value == '0.95' %}p95{%
    elsif percentile_picker._parameter_value == '0.90' %}p90{%
    elsif percentile_picker._parameter_value == '0.85' %}p85{%
    elsif percentile_picker._parameter_value == '0.80' %}p80{%
    elsif percentile_picker._parameter_value == '0.75' %}p75 (Q3){%
    elsif percentile_picker._parameter_value == '0.70' %}p70{%
    elsif percentile_picker._parameter_value == '0.65' %}p65{%
    elsif percentile_picker._parameter_value == '0.60' %}p60{%
    elsif percentile_picker._parameter_value == '0.55' %}p55{%
    elsif percentile_picker._parameter_value == '0.5' %}p50 (Median){%
    elsif percentile_picker._parameter_value == '0.45' %}p45{%
    elsif percentile_picker._parameter_value == '0.40' %}p40{%
    elsif percentile_picker._parameter_value == '0.35' %}p35{%
    elsif percentile_picker._parameter_value == '0.30' %}p30{%
    elsif percentile_picker._parameter_value == '0.25' %}p25 (Q1){%
    elsif percentile_picker._parameter_value == '0.20' %}p20{%
    elsif percentile_picker._parameter_value == '0.15' %}p15{%
    elsif percentile_picker._parameter_value == '0.10' %}p10{%
    elsif percentile_picker._parameter_value == '0.05' %}p5{%
    else %}⚠️ Select Percentile with Picker! ⚠️{% endif %} for NRT Calendar Hours"
    group_label: "SLAs - NRT"
    group_item_label: "Percentiles Calendar Hours (Use with Percentile Picker Filter)"
    type: number
    sql: approx_percentile(${total_nrt_calendar_hours}, {% parameter percentile_picker %}) ;;
    value_format_name: decimal_2
    drill_fields: [slas*]
    description: "Calculates the percentile of NRT Calendar Hours based on the 'Percentile Picker' parameter. Use the parameter to select which percentile to display (e.g., p50, p75, p95)."
  }


measure: tpt_calendar_hours_percentile {
  label: "{% if percentile_picker._parameter_value == '0.99' %}p99{%
           elsif percentile_picker._parameter_value == '0.95' %}p95{%
           elsif percentile_picker._parameter_value == '0.90' %}p90{%
           elsif percentile_picker._parameter_value == '0.85' %}p85{%
           elsif percentile_picker._parameter_value == '0.80' %}p80{%
           elsif percentile_picker._parameter_value == '0.75' %}p75 (Q3){%
           elsif percentile_picker._parameter_value == '0.70' %}p70{%
           elsif percentile_picker._parameter_value == '0.65' %}p65{%
           elsif percentile_picker._parameter_value == '0.60' %}p60{%
           elsif percentile_picker._parameter_value == '0.55' %}p55{%
           elsif percentile_picker._parameter_value == '0.5' %}p50 (Median){%
           elsif percentile_picker._parameter_value == '0.45' %}p45{%
           elsif percentile_picker._parameter_value == '0.40' %}p40{%
           elsif percentile_picker._parameter_value == '0.35' %}p35{%
           elsif percentile_picker._parameter_value == '0.30' %}p30{%
           elsif percentile_picker._parameter_value == '0.25' %}p25 (Q1){%
           elsif percentile_picker._parameter_value == '0.20' %}p20{%
           elsif percentile_picker._parameter_value == '0.15' %}p15{%
           elsif percentile_picker._parameter_value == '0.10' %}p10{%
          elsif percentile_picker._parameter_value == '0.05' %}p5{%
           else %}⚠️ Select Percentile with Picker! ⚠️{% endif %} for TPT Calendar Hours"
  group_label: "SLAs - TPT"
  group_item_label: "Percentiles Calendar Hours (Use with Percentile Picker Filter)"
  type: number
  sql: approx_percentile(${tpt_calendar_hours}, {% parameter percentile_picker %}) ;;
  value_format_name: decimal_2
  drill_fields: [slas*]
  description: "Calculates the percentile of TPT Calendar Hours based on the 'Percentile Picker' parameter. Use the parameter to select which percentile to display (e.g., p50, p75, p95)."
  }

  measure: time_to_close_calendar_hours_percentile {
    label: "{% if percentile_picker._parameter_value == '0.99' %}p99{%
    elsif percentile_picker._parameter_value == '0.95' %}p95{%
    elsif percentile_picker._parameter_value == '0.90' %}p90{%
    elsif percentile_picker._parameter_value == '0.85' %}p85{%
    elsif percentile_picker._parameter_value == '0.80' %}p80{%
    elsif percentile_picker._parameter_value == '0.75' %}p75 (Q3){%
    elsif percentile_picker._parameter_value == '0.70' %}p70{%
    elsif percentile_picker._parameter_value == '0.65' %}p65{%
    elsif percentile_picker._parameter_value == '0.60' %}p60{%
    elsif percentile_picker._parameter_value == '0.55' %}p55{%
    elsif percentile_picker._parameter_value == '0.5' %}p50 (Median){%
    elsif percentile_picker._parameter_value == '0.45' %}p45{%
    elsif percentile_picker._parameter_value == '0.40' %}p40{%
    elsif percentile_picker._parameter_value == '0.35' %}p35{%
    elsif percentile_picker._parameter_value == '0.30' %}p30{%
    elsif percentile_picker._parameter_value == '0.25' %}p25 (Q1){%
    elsif percentile_picker._parameter_value == '0.20' %}p20{%
    elsif percentile_picker._parameter_value == '0.15' %}p15{%
    elsif percentile_picker._parameter_value == '0.10' %}p10{%
    elsif percentile_picker._parameter_value == '0.05' %}p5{%
    else %}⚠️ Select Percentile with Picker! ⚠️{% endif %} for Time to Close Calendar Hours"
    group_label: "SLAs - TTC"
    group_item_label: "Percentiles Calendar Hours (Use with Percentile Picker Filter)"
    type: number
    sql: approx_percentile(${time_to_close_calendar_hours}, {% parameter percentile_picker %}) ;;
    value_format_name: decimal_2
    drill_fields: [slas*]
    description: "Calculates the percentile of Time to Close Calendar Hours based on the 'Percentile Picker' parameter. Use the parameter to select which percentile to display (e.g., p50, p75, p95)."
  }

  measure: agent_time_to_close_calendar_hours_percentile {
    label: "{% if percentile_picker._parameter_value == '0.99' %}p99{%
    elsif percentile_picker._parameter_value == '0.95' %}p95{%
    elsif percentile_picker._parameter_value == '0.90' %}p90{%
    elsif percentile_picker._parameter_value == '0.85' %}p85{%
    elsif percentile_picker._parameter_value == '0.80' %}p80{%
    elsif percentile_picker._parameter_value == '0.75' %}p75 (Q3){%
    elsif percentile_picker._parameter_value == '0.70' %}p70{%
    elsif percentile_picker._parameter_value == '0.65' %}p65{%
    elsif percentile_picker._parameter_value == '0.60' %}p60{%
    elsif percentile_picker._parameter_value == '0.55' %}p55{%
    elsif percentile_picker._parameter_value == '0.5' %}p50 (Median){%
    elsif percentile_picker._parameter_value == '0.45' %}p45{%
    elsif percentile_picker._parameter_value == '0.40' %}p40{%
    elsif percentile_picker._parameter_value == '0.35' %}p35{%
    elsif percentile_picker._parameter_value == '0.30' %}p30{%
    elsif percentile_picker._parameter_value == '0.25' %}p25 (Q1){%
    elsif percentile_picker._parameter_value == '0.20' %}p20{%
    elsif percentile_picker._parameter_value == '0.15' %}p15{%
    elsif percentile_picker._parameter_value == '0.10' %}p10{%
    elsif percentile_picker._parameter_value == '0.05' %}p5{%
    else %}⚠️ Select Percentile with Picker! ⚠️{% endif %} for Agent Time to Close Calendar Hours"
    group_label: "SLAs - TTC"
    group_item_label: "Agent Percentiles Calendar Hours (Use with Percentile Picker Filter)"
    type: number
    sql: approx_percentile(${agent_time_to_close_calendar_hours}, {% parameter percentile_picker %}) ;;
    value_format_name: decimal_2
    drill_fields: [slas*]
    description: "Calculates the percentile of Agent Time to Close Calendar Hours based on the 'Percentile Picker' parameter. Use the parameter to select which percentile to display (e.g., p50, p75, p95)."
  }

  measure: ai_time_to_close_calendar_hours_percentile {
    label: "{% if percentile_picker._parameter_value == '0.99' %}p99{%
    elsif percentile_picker._parameter_value == '0.95' %}p95{%
    elsif percentile_picker._parameter_value == '0.90' %}p90{%
    elsif percentile_picker._parameter_value == '0.85' %}p85{%
    elsif percentile_picker._parameter_value == '0.80' %}p80{%
    elsif percentile_picker._parameter_value == '0.75' %}p75 (Q3){%
    elsif percentile_picker._parameter_value == '0.70' %}p70{%
    elsif percentile_picker._parameter_value == '0.65' %}p65{%
    elsif percentile_picker._parameter_value == '0.60' %}p60{%
    elsif percentile_picker._parameter_value == '0.55' %}p55{%
    elsif percentile_picker._parameter_value == '0.5' %}p50 (Median){%
    elsif percentile_picker._parameter_value == '0.45' %}p45{%
    elsif percentile_picker._parameter_value == '0.40' %}p40{%
    elsif percentile_picker._parameter_value == '0.35' %}p35{%
    elsif percentile_picker._parameter_value == '0.30' %}p30{%
    elsif percentile_picker._parameter_value == '0.25' %}p25 (Q1){%
    elsif percentile_picker._parameter_value == '0.20' %}p20{%
    elsif percentile_picker._parameter_value == '0.15' %}p15{%
    elsif percentile_picker._parameter_value == '0.10' %}p10{%
    elsif percentile_picker._parameter_value == '0.05' %}p5{%
    else %}⚠️ Select Percentile with Picker! ⚠️{% endif %} for AI Time to Close Calendar Hours"
    group_label: "SLAs - TTC"
    group_item_label: "AI Percentiles Calendar Hours (Use with Percentile Picker Filter)"
    type: number
    sql: approx_percentile(${ai_time_to_close_calendar_hours}, {% parameter percentile_picker %}) ;;
    value_format_name: decimal_2
    drill_fields: [slas*]
    description: "Calculates the percentile of AI Time to Close Calendar Hours based on the 'Percentile Picker' parameter. Use the parameter to select which percentile to display (e.g., p50, p75, p95)."
  }



######################################################
#  Business Hours - Averages
######################################################

measure: avg_nrt_business_hours {
  label: "Average NRT Business Hours"
  group_label: "SLAs - NRT"
  group_item_label: "Average Business Hours"
  type: number
  sql: ${sum_total_nrt_business_hours}/nullif(${sum_nrt_instances},0) ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

measure: avg_frt_business_hours {
  label: "Average FRT Business Hours"
  group_label: "SLAs - FRT"
  group_item_label: "Average Business Hours"
  type: average
  sql: ${frt_business_hours} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

measure: avg_tpt_business_hours {
  label: "Average TPT Business Hours"
  group_label: "SLAs - TPT"
  group_item_label: "Average Business Hours"
  type: average
  sql: ${tpt_business_hours} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

measure: avg_time_to_close_business_hours {
  label: "Average Time to Close Business Hours"
  group_label: "SLAs - TTC"
  group_item_label: "Average Business Hours"
  type: average
  sql: ${time_to_close_business_hours} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

######################################################
#  Business Hours - Medians
######################################################

measure: median_frt_business_hours {
  label: "Median FRT Business Hours"
  group_label: "SLAs - FRT"
  group_item_label: "Median Business Hours"
  type: median
  sql: ${frt_business_hours} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

  measure: median_nrt_business_hours {
    label: "Median NRT Business Hours"
    group_label: "SLAs - NRT"
    group_item_label: "Median Business Hours"
    type: median
    sql: ${total_nrt_business_hours} ;;
    value_format_name: decimal_1
    drill_fields: [slas*]
  }

measure: median_tpt_business_hours {
  label: "Median TPT Business Hours"
  group_label: "SLAs - TPT"
  group_item_label: "Median Business Hours"
  type: median
  sql: ${tpt_business_hours} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

measure: median_time_to_close_business_hours {
  label: "Median Time to Close Business Hours"
  group_label: "SLAs - TTC"
  group_item_label: "Median Business Hours"
  type: median
  sql: ${time_to_close_business_hours} ;;
  value_format_name: decimal_1
  drill_fields: [slas*]
}

######################################################
#  Business Hours - Percentiles
######################################################

  measure: frt_business_hours_percentile {
    label: "{% if percentile_picker._parameter_value == '0.99' %}p99{%
    elsif percentile_picker._parameter_value == '0.95' %}p95{%
    elsif percentile_picker._parameter_value == '0.90' %}p90{%
    elsif percentile_picker._parameter_value == '0.85' %}p85{%
    elsif percentile_picker._parameter_value == '0.80' %}p80{%
    elsif percentile_picker._parameter_value == '0.75' %}p75 (Q3){%
    elsif percentile_picker._parameter_value == '0.70' %}p70{%
    elsif percentile_picker._parameter_value == '0.65' %}p65{%
    elsif percentile_picker._parameter_value == '0.60' %}p60{%
    elsif percentile_picker._parameter_value == '0.55' %}p55{%
    elsif percentile_picker._parameter_value == '0.5' %}p50 (Median){%
    elsif percentile_picker._parameter_value == '0.45' %}p45{%
    elsif percentile_picker._parameter_value == '0.40' %}p40{%
    elsif percentile_picker._parameter_value == '0.35' %}p35{%
    elsif percentile_picker._parameter_value == '0.30' %}p30{%
    elsif percentile_picker._parameter_value == '0.25' %}p25 (Q1){%
    elsif percentile_picker._parameter_value == '0.20' %}p20{%
    elsif percentile_picker._parameter_value == '0.15' %}p15{%
    elsif percentile_picker._parameter_value == '0.10' %}p10{%
    elsif percentile_picker._parameter_value == '0.05' %}p5{%
    else %}⚠️ Select Percentile with Picker! ⚠️{% endif %} for FRT Business Hours"
    group_label: "SLAs - FRT"
    group_item_label: "Percentiles Business Hours (Use with Percentile Picker Filter)"
    type: number
    sql: approx_percentile(${frt_business_hours}, {% parameter percentile_picker %}) ;;
    value_format_name: decimal_2
    drill_fields: [slas*]
    description: "Calculates the percentile of FRT Business Hours based on the 'Percentile Picker' parameter. Use the parameter to select which percentile to display (e.g., p50, p75, p95)."
  }

  measure: nrt_business_hours_percentile {
    label: "{% if percentile_picker._parameter_value == '0.99' %}p99{%
    elsif percentile_picker._parameter_value == '0.95' %}p95{%
    elsif percentile_picker._parameter_value == '0.90' %}p90{%
    elsif percentile_picker._parameter_value == '0.85' %}p85{%
    elsif percentile_picker._parameter_value == '0.80' %}p80{%
    elsif percentile_picker._parameter_value == '0.75' %}p75 (Q3){%
    elsif percentile_picker._parameter_value == '0.70' %}p70{%
    elsif percentile_picker._parameter_value == '0.65' %}p65{%
    elsif percentile_picker._parameter_value == '0.60' %}p60{%
    elsif percentile_picker._parameter_value == '0.55' %}p55{%
    elsif percentile_picker._parameter_value == '0.5' %}p50 (Median){%
    elsif percentile_picker._parameter_value == '0.45' %}p45{%
    elsif percentile_picker._parameter_value == '0.40' %}p40{%
    elsif percentile_picker._parameter_value == '0.35' %}p35{%
    elsif percentile_picker._parameter_value == '0.30' %}p30{%
    elsif percentile_picker._parameter_value == '0.25' %}p25 (Q1){%
    elsif percentile_picker._parameter_value == '0.20' %}p20{%
    elsif percentile_picker._parameter_value == '0.15' %}p15{%
    elsif percentile_picker._parameter_value == '0.10' %}p10{%
    elsif percentile_picker._parameter_value == '0.05' %}p5{%
    else %}⚠️ Select Percentile with Picker! ⚠️{% endif %} for NRT Business Hours"
    group_label: "SLAs - NRT"
    group_item_label: "Percentiles Business Hours (Use with Percentile Picker Filter)"
    type: number
    sql: approx_percentile(${total_nrt_business_hours}, {% parameter percentile_picker %}) ;;
    value_format_name: decimal_2
    drill_fields: [slas*]
    description: "Calculates the percentile of NRT Business Hours based on the 'Percentile Picker' parameter. Use the parameter to select which percentile to display (e.g., p50, p75, p95)."
  }

  measure: tpt_business_hours_percentile {
    label: "{% if percentile_picker._parameter_value == '0.99' %}p99{%
    elsif percentile_picker._parameter_value == '0.95' %}p95{%
    elsif percentile_picker._parameter_value == '0.90' %}p90{%
    elsif percentile_picker._parameter_value == '0.85' %}p85{%
    elsif percentile_picker._parameter_value == '0.80' %}p80{%
    elsif percentile_picker._parameter_value == '0.75' %}p75 (Q3){%
    elsif percentile_picker._parameter_value == '0.70' %}p70{%
    elsif percentile_picker._parameter_value == '0.65' %}p65{%
    elsif percentile_picker._parameter_value == '0.60' %}p60{%
    elsif percentile_picker._parameter_value == '0.55' %}p55{%
    elsif percentile_picker._parameter_value == '0.5' %}p50 (Median){%
    elsif percentile_picker._parameter_value == '0.45' %}p45{%
    elsif percentile_picker._parameter_value == '0.40' %}p40{%
    elsif percentile_picker._parameter_value == '0.35' %}p35{%
    elsif percentile_picker._parameter_value == '0.30' %}p30{%
    elsif percentile_picker._parameter_value == '0.25' %}p25 (Q1){%
    elsif percentile_picker._parameter_value == '0.20' %}p20{%
    elsif percentile_picker._parameter_value == '0.15' %}p15{%
    elsif percentile_picker._parameter_value == '0.10' %}p10{%
    elsif percentile_picker._parameter_value == '0.05' %}p5{%
    else %}⚠️ Select Percentile with Picker! ⚠️{% endif %} for TPT Business Hours"
    group_label: "SLAs - TPT"
    group_item_label: "Percentiles Business Hours (Use with Percentile Picker Filter)"
    type: number
    sql: approx_percentile(${tpt_business_hours}, {% parameter percentile_picker %}) ;;
    value_format_name: decimal_2
    drill_fields: [slas*]
    description: "Calculates the percentile of TPT Business Hours based on the 'Percentile Picker' parameter. Use the parameter to select which percentile to display (e.g., p50, p75, p95)."
  }

  measure: time_to_close_business_hours_percentile {
    label: "{% if percentile_picker._parameter_value == '0.99' %}p99{%
    elsif percentile_picker._parameter_value == '0.95' %}p95{%
    elsif percentile_picker._parameter_value == '0.90' %}p90{%
    elsif percentile_picker._parameter_value == '0.85' %}p85{%
    elsif percentile_picker._parameter_value == '0.80' %}p80{%
    elsif percentile_picker._parameter_value == '0.75' %}p75 (Q3){%
    elsif percentile_picker._parameter_value == '0.70' %}p70{%
    elsif percentile_picker._parameter_value == '0.65' %}p65{%
    elsif percentile_picker._parameter_value == '0.60' %}p60{%
    elsif percentile_picker._parameter_value == '0.55' %}p55{%
    elsif percentile_picker._parameter_value == '0.5' %}p50 (Median){%
    elsif percentile_picker._parameter_value == '0.45' %}p45{%
    elsif percentile_picker._parameter_value == '0.40' %}p40{%
    elsif percentile_picker._parameter_value == '0.35' %}p35{%
    elsif percentile_picker._parameter_value == '0.30' %}p30{%
    elsif percentile_picker._parameter_value == '0.25' %}p25 (Q1){%
    elsif percentile_picker._parameter_value == '0.20' %}p20{%
    elsif percentile_picker._parameter_value == '0.15' %}p15{%
    elsif percentile_picker._parameter_value == '0.10' %}p10{%
    elsif percentile_picker._parameter_value == '0.05' %}p5{%
    else %}⚠️ Select Percentile with Picker! ⚠️{% endif %} for Time to Close Business Hours"
    group_label: "SLAs - TTC"
    group_item_label: "Percentiles Business Hours (Use with Percentile Picker Filter)"
    type: number
    sql: approx_percentile(${time_to_close_business_hours}, {% parameter percentile_picker %}) ;;
    value_format_name: decimal_2
    drill_fields: [slas*]
    description: "Calculates the percentile of Time to Close Business Hours based on the 'Percentile Picker' parameter. Use the parameter to select which percentile to display (e.g., p50, p75, p95)."
  }




######################################################
#  Calendar Minutes - P95
######################################################

measure: p95_frt_calendar_minutes {
  label: "FRT p95 Calendar Minutes"
  group_label: "SLAs - FRT"
  group_item_label: "P95 Calendar Minutes"
  type: percentile
  percentile: 95
  sql: ${frt_calendar_minutes} ;;
  value_format_name: decimal_2
  drill_fields: [slas*]
  description: "95th percentile of FRT Calendar Minutes"
}

  measure: p95_nrt_calendar_minutes {
    label: "NRT p95 Calendar Minutes"
    group_label: "SLAs - NRT"
    group_item_label: "P95 Calendar Minutes"
    type: percentile
    percentile: 95
    sql: ${nrt_calendar_minutes} ;;
    value_format_name: decimal_2
    drill_fields: [slas*]
    description: "95th percentile of NRT Calendar Minutes"
  }

measure: p95_tpt_calendar_minutes {
  label: "TPT p95 Calendar Minutes"
  group_label: "SLAs - TPT"
  group_item_label: "P95 Calendar Minutes"
  type: percentile
  percentile: 95
  sql: ${tpt_calendar_minutes} ;;
  #filters: [is_solved: "Yes"]
  value_format_name: decimal_2
  drill_fields: [slas*]
  description: "95th percentile of TPT Calendar Minutes (solved tickets)"
}

measure: p95_time_to_close_calendar_minutes {
  label: "Time to Close p95 Calendar Minutes"
  group_label: "SLAs - TTC"
  group_item_label: "P95 Calendar Minutes"
  type: percentile
  percentile: 95
  sql: ${time_to_close_calendar_minutes} ;;
  #filters: [is_solved: "Yes"]
  value_format_name: decimal_2
  drill_fields: [slas*]
  description: "95th percentile of Time to Close Calendar Minutes (solved tickets)"
}

  measure: p95_agent_time_to_close_calendar_minutes {
    label: "Agent Time to Close p95 Calendar Minutes"
    group_label: "SLAs - TTC"
    group_item_label: "P95 Agent Calendar Minutes"
    type: percentile
    percentile: 95
    sql: ${agent_time_to_close_calendar_minutes} ;;
    #filters: [is_solved: "Yes"]
    value_format_name: decimal_2
    drill_fields: [slas*]
    description: "95th percentile of Agent Time to Close Calendar Minutes (solved tickets)"
  }

######################################################
#  Business Minutes - P95
######################################################

measure: p95_frt_business_minutes {
  label: "FRT p95 Business Minutes"
  group_label: "SLAs - FRT"
  group_item_label: "P95 Business Minutes"
  type: percentile
  percentile: 95
  sql: ${frt_business_minutes} ;;
  value_format_name: decimal_2
  drill_fields: [slas*]
  description: "95th percentile of FRT Business Minutes"
}

  measure: p95_nrt_business_minutes {
    label: "NRT p95 Business Minutes"
    group_label: "SLAs - NRT"
    group_item_label: "P95 Business Minutes"
    type: percentile
    percentile: 95
    sql: ${nrt_business_minutes} ;;
    value_format_name: decimal_2
    drill_fields: [slas*]
    description: "95th percentile of NRT Business Minutes"
  }

measure: p95_tpt_business_minutes {
  label: "TPT p95 Business Minutes"
  group_label: "SLAs - TPT"
  group_item_label: "P95 Business Minutes"
  type: percentile
  percentile: 95
  sql: ${tpt_business_minutes} ;;
  #filters: [is_solved: "Yes"]
  value_format_name: decimal_2
  drill_fields: [slas*]
  description: "95th percentile of TPT Business Minutes (solved tickets)"
}

measure: p95_time_to_close_business_minutes {
  label: "Time to Close p95 Business Minutes"
  group_label: "SLAs - TTC"
  group_item_label: "P95 Business Minutes"
  type: percentile
  percentile: 95
  sql: ${time_to_close_business_minutes} ;;
  #filters: [is_solved: "Yes"]
  value_format_name: decimal_2
  drill_fields: [slas*]
  description: "95th percentile of Time to Close Business Minutes (solved tickets)"
}

  measure: p95_agent_time_to_close_business_minutes {
    label: "Agent Time to Close p95 Business Minutes"
    group_label: "SLAs - TTC"
    group_item_label: "P95 Agent Business Minutes"
    type: percentile
    percentile: 95
    sql: ${agent_time_to_close_business_minutes} ;;
    #filters: [is_solved: "Yes"]
    value_format_name: decimal_2
    drill_fields: [slas*]
    description: "95th percentile of Agent Time to Close Business Minutes (solved tickets)"
  }

######################################################
#  Calendar Hours - P95
######################################################

measure: p95_frt_calendar_hours {
  label: "FRT p95 Calendar Hours"
  group_label: "SLAs - FRT"
  group_item_label: "P95 Calendar Hours"
  type: percentile
  percentile: 95
  sql: ${frt_calendar_minutes}/60 ;;
  value_format_name: decimal_2
  drill_fields: [slas*]
  description: "95th percentile of FRT Calendar Hours (calculated from minutes)"
}

  measure: p95_nrt_calendar_hours {
    label: "NRT p95 Calendar Hours"
    group_label: "SLAs - FRT"
    group_item_label: "P95 Calendar Hours"
    type: percentile
    percentile: 95
    sql: ${nrt_calendar_minutes}/60 ;;
    value_format_name: decimal_2
    drill_fields: [slas*]
    description: "95th percentile of NRT Calendar Hours (calculated from minutes)"
  }

measure: p95_tpt_calendar_hours {
  label: "TPT p95 Calendar Hours"
  group_label: "SLAs - TPT"
  group_item_label: "P95 Calendar Hours"
  type: percentile
  percentile: 95
  sql: ${tpt_calendar_minutes}/60 ;;
  #filters: [is_solved: "Yes"]
  value_format_name: decimal_2
  drill_fields: [slas*]
  description: "95th percentile of TPT Calendar Hours (solved tickets, calculated from minutes)"
}

measure: p95_time_to_close_calendar_hours {
  label: "Time to Close p95 Calendar Hours"
  group_label: "SLAs - TTC"
  group_item_label: "P95 Calendar Hours"
  type: percentile
  percentile: 95
  sql: ${time_to_close_calendar_minutes}/60 ;;
  #filters: [is_solved: "Yes"]
  value_format_name: decimal_2
  drill_fields: [slas*]
  description: "95th percentile of Time to Close Calendar Hours (solved tickets, calculated from minutes)"
}

  measure: p95_agent_time_to_close_calendar_hours {
    label: "Agent Time to Close p95 Calendar Hours"
    group_label: "SLAs - TTC"
    group_item_label: "P95 Agent Calendar Hours"
    type: percentile
    percentile: 95
    sql: ${agent_time_to_close_calendar_minutes}/60 ;;
    #filters: [is_solved: "Yes"]
    value_format_name: decimal_2
    drill_fields: [slas*]
    description: "95th percentile of Agent Time to Close Calendar Hours (solved tickets, calculated from minutes)"
  }

######################################################
#  Business Hours - P95
######################################################

measure: p95_frt_business_hours {
  label: "FRT p95 Business Hours"
  group_label: "SLAs - FRT"
  group_item_label: "P95 Business Hours"
  type: percentile
  percentile: 95
  sql: ${frt_business_minutes}/60 ;;
  value_format_name: decimal_2
  drill_fields: [slas*]
  description: "95th percentile of FRT Business Hours (calculated from minutes)"
}

  measure: p95_nrt_business_hours {
    label: "NRT p95 Business Hours"
    group_label: "SLAs - NRT"
    group_item_label: "P95 Business Hours"
    type: percentile
    percentile: 95
    sql: ${nrt_business_minutes}/60 ;;
    value_format_name: decimal_2
    drill_fields: [slas*]
    description: "95th percentile of NRT Business Hours (calculated from minutes)"
  }

measure: p95_tpt_business_hours {
  label: "TPT p95 Business Hours"
  group_label: "SLAs - TPT"
  group_item_label: "P95 Business Hours"
  type: percentile
  percentile: 95
  sql: ${tpt_business_minutes}/60 ;;
  #filters: [is_solved: "Yes"]
  value_format_name: decimal_2
  drill_fields: [slas*]
  description: "95th percentile of TPT Business Hours (solved tickets, calculated from minutes)"
}

measure: p95_time_to_close_business_hours {
  label: "Time to Close p95 Business Hours"
  group_label: "SLAs - TTC"
  group_item_label: "P95 Business Hours"
  type: percentile
  percentile: 95
  sql: ${time_to_close_business_minutes}/60 ;;
  #filters: [is_solved: "Yes"]
  value_format_name: decimal_2
  drill_fields: [slas*]
  description: "95th percentile of Time to Close Business Hours (solved tickets, calculated from minutes)"
}

  measure: p95_agent_time_to_close_business_hours {
    label: "Agent Time to Close p95 Business Hours"
    group_label: "SLAs - TTC"
    group_item_label: "P95 Agent Business Hours"
    type: percentile
    percentile: 95
    sql: ${agent_time_to_close_business_minutes}/60 ;;
    #filters: [is_solved: "Yes"]
    value_format_name: decimal_2
    drill_fields: [slas*]
    description: "95th percentile of Agent Time to Close Business Hours (solved tickets, calculated from minutes)"
  }

######################################################
#  Calendar Hours - Within 24hs
######################################################


  dimension: ttc_below_24h {
    hidden: yes
    type: yesno
    sql: ${time_to_close_calendar_seconds}/60 < 1440 ;;
    description: "True if Time to Close is less than 24 hours."
  }

  measure: count_ttc_below_24h {
    label: "# < 24h"
    group_label: "SLAs - TTC"
    type: count_distinct
    sql: ${support_case_id} ;;
    filters: [ttc_below_24h: "yes"]
    drill_fields: [deel_ai_conversation_id, root_ticket_id, time_to_close_calendar_hours]
    description: "Count of tickets where Time to Close is less than 24 hours."
  }

  measure: count_ttc_above_or_equal_24h {
    label: "# ≥ 24h"
    group_label: "SLAs - TTC"
    type: count_distinct
    sql: ${support_case_id} ;;
    filters: [ttc_below_24h: "no"]
    drill_fields: [deel_ai_conversation_id, root_ticket_id, time_to_close_calendar_hours]
    description: "Count of tickets where Time to Close is 24 hours or more."
  }

measure: pct_ttc_below_24h {
  label: "% < 24h"
  group_label: "SLAs - TTC"
  type: number
  sql: ${count_ttc_below_24h} / NULLIF(${count_support_cases}, 0) ;;
  value_format_name: percent_2
  drill_fields: [deel_ai_conversation_id, root_ticket_id, time_to_close_calendar_minutes]
  description: "Percentage of tickets with Time to Close under 24 hours."
}


######################################################
  measure: pct_negative_csats {
    hidden: yes
    label: "% Negative CSATs"
    group_label: "CSAT"
    type: number
    sql: ${count_negative_csats_submitted}/nullif(${count_csats_submitted}, 0) ;;
    value_format_name: percent_2
  }

  measure: pct_negative_zd_csats {
    label: "% ZD Negative CSATs"
    group_label: "CSAT"
    type: number
    sql: ${count_negative_zd_csats_submitted}/nullif(${count_zd_csats_submitted}, 0) ;;
    value_format_name: percent_2
    drill_fields: [csats*]
  }

  measure: pct_negative_deel_ai_csats {
    hidden: yes
    label: "% Deel AI Negative CSATs"
    group_label: "CSAT"
    type: number
    sql: ${count_negative_deel_ai_csats_submitted}/nullif(${count_deel_ai_csats_submitted}, 0) ;;
    value_format_name: percent_2
  }


######################################################
# FCR Rates (First Contact Resolution) SMA Measures
######################################################
  measure: sma7_first_contact_resolution_rate {
    label: "SMA7 FCR %"
    group_label: "FCR"
    group_item_label: "SMA7"
    type: number
    sql: (
          SUM(${count_solved_by_first_contact}) OVER (
            ORDER BY ${created_at_date}
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
          )
          /
          NULLIF(
            SUM(${count_closed_cases}) OVER (
              ORDER BY ${created_at_date}
              ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
            ), 0
          )
        ) ;;
    value_format_name: percent_2
  }

  measure: sma28_first_contact_resolution_rate {
    label: "SMA28 FCR %"
    group_label: "FCR"
    group_item_label: "SMA28"
    type: number
    sql: (
          SUM(${count_solved_by_first_contact}) OVER (
            ORDER BY ${created_at_date}
            ROWS BETWEEN 27 PRECEDING AND CURRENT ROW
          )
          /
          NULLIF(
            SUM(${count_closed_cases}) OVER (
              ORDER BY ${created_at_date}
              ROWS BETWEEN 27 PRECEDING AND CURRENT ROW
            ), 0
          )
        ) ;;
    value_format_name: percent_2
  }

######################################################
# Escalations SMA Measures
######################################################
# Total Escalation Rate SMA (recalculating the rate from sums)
  measure: sma7_total_escalation_rate {
    label: "SMA7 Escalation %"
    group_label: "Escalations (AI + Agent)"
    group_item_label: "SMA7"
    type: number
    sql: (
          SUM(${count_support_cases_with_zd_escalation} + ${count_support_cases_with_ai_escalation})
          OVER (
            ORDER BY ${created_at_date}
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
          )
          /
          NULLIF(
            SUM(${count_support_cases_handled_by_agent} + ${count_support_cases_from_ai})
            OVER (
              ORDER BY ${created_at_date}
              ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
            ), 0
          )
        ) ;;
    value_format_name: percent_2
  }

  measure: sma28_total_escalation_rate {
    label: "SMA28 Escalation %"
    group_label: "Escalations (AI + Agent)"
    group_item_label: "SMA28"
    type: number
    sql: (
          SUM(${count_support_cases_with_zd_escalation} + ${count_support_cases_with_ai_escalation})
          OVER (
            ORDER BY ${created_at_date}
            ROWS BETWEEN 27 PRECEDING AND CURRENT ROW
          )
          /
          NULLIF(
            SUM(${count_support_cases_handled_by_agent} + ${count_support_cases_from_ai})
            OVER (
              ORDER BY ${created_at_date}
              ROWS BETWEEN 27 PRECEDING AND CURRENT ROW
            ), 0
          )
        ) ;;
    value_format_name: percent_2
  }

# Escalations Net Number SMA (averaging counts is acceptable)
  measure: sma7_escalation_net_number {
    label: "SMA7 Escalations Net Number"
    group_label: "Escalations (AI + Agent)"
    group_item_label: "SMA7"
    type: number
    sql: AVG(${count_support_cases_with_zd_escalation} + ${count_support_cases_with_ai_escalation})
       OVER (
         ORDER BY ${created_at_date}
         ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
       ) ;;
  }

  measure: sma28_escalation_net_number {
    label: "SMA28 Escalations Net Number"
    group_label: "Escalations (AI + Agent)"
    group_item_label: "SMA28"
    type: number
    sql: AVG(${count_support_cases_with_zd_escalation} + ${count_support_cases_with_ai_escalation})
       OVER (
         ORDER BY ${created_at_date}
         ROWS BETWEEN 27 PRECEDING AND CURRENT ROW
       ) ;;
  }

######################################################
# Time to Close Time Metrics SMA Measures
######################################################
# TTC Calendar Minutes
  measure: sma7_ttc_calendar_minutes {
    label: "SMA7 TTC Calendar Minutes"
    group_label: "SLAs - TTC"
    group_item_label: "SMA7 Calendar Minutes"
    type: number
    sql: AVG(${time_to_close_calendar_minutes}) OVER (
         ORDER BY ${created_at_date}
         ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
       ) ;;
    value_format_name: decimal_1
  }

  measure: sma28_ttc_calendar_minutes {
    label: "SMA28 TTC Calendar Minutes"
    group_label: "SLAs - TTC"
    group_item_label: "SMA28 Calendar Minutes"
    type: number
    sql: AVG(${time_to_close_calendar_minutes}) OVER (
         ORDER BY ${created_at_date}
         ROWS BETWEEN 27 PRECEDING AND CURRENT ROW
       ) ;;
    value_format_name: decimal_1
  }

# TTC Business Minutes
  measure: sma7_ttc_business_minutes {
    label: "SMA7 TTC Business Minutes"
    group_label: "SLAs - TTC"
    group_item_label: "SMA7 Business Minutes"
    type: number
    sql: AVG(${time_to_close_business_minutes}) OVER (
         ORDER BY ${created_at_date}
         ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
       ) ;;
    value_format_name: decimal_1
  }

  measure: sma28_ttc_business_minutes {
    label: "SMA28 TTC Business Minutes"
    group_label: "SLAs - TTC"
    group_item_label: "SMA28 Business Minutes"
    type: number
    sql: AVG(${time_to_close_business_minutes}) OVER (
         ORDER BY ${created_at_date}
         ROWS BETWEEN 27 PRECEDING AND CURRENT ROW
       ) ;;
    value_format_name: decimal_1
  }

# TTC Calendar Hours (converting minutes to hours)
  measure: sma7_ttc_calendar_hours {
    label: "SMA7 TTC Calendar Hours"
    group_label: "SLAs - TTC"
    group_item_label: "SMA7 Calendar Hours"
    type: number
    sql: AVG(${time_to_close_calendar_minutes}/60) OVER (
         ORDER BY ${created_at_date}
         ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
       ) ;;
    value_format_name: decimal_1
  }

  measure: sma28_ttc_calendar_hours {
    label: "SMA28 TTC Calendar Hours"
    group_label: "SLAs - TTC"
    group_item_label: "SMA28 Calendar Hours"
    type: number
    sql: AVG(${time_to_close_calendar_minutes}/60) OVER (
         ORDER BY ${created_at_date}
         ROWS BETWEEN 27 PRECEDING AND CURRENT ROW
       ) ;;
    value_format_name: decimal_1
  }

# TTC Business Hours (converting minutes to hours)
  measure: sma7_ttc_business_hours {
    label: "SMA7 TTC Business Hours"
    group_label: "SLAs - TTC"
    group_item_label: "SMA7 Business Hours"
    type: number
    sql: AVG(${time_to_close_business_minutes}/60) OVER (
         ORDER BY ${created_at_date}
         ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
       ) ;;
    value_format_name: decimal_1
  }

  measure: sma28_ttc_business_hours {
    label: "SMA28 TTC Business Hours"
    group_label: "SLAs - TTC"
    group_item_label: "SMA28 Business Hours"
    type: number
    sql: AVG(${time_to_close_business_minutes}/60) OVER (
         ORDER BY ${created_at_date}
         ROWS BETWEEN 27 PRECEDING AND CURRENT ROW
       ) ;;
    value_format_name: decimal_1
  }

######################################################
# TPT Time Metrics SMA Measures
######################################################
# TPT Calendar Minutes
  measure: sma7_tpt_calendar_minutes {
    label: "SMA7 TPT Calendar Minutes"
    group_label: "SLAs - TPT"
    group_item_label: "SMA7 Calendar Minutes"
    type: number
    sql: AVG(${tpt_calendar_minutes}) OVER (
         ORDER BY ${created_at_date}
         ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
       ) ;;
    value_format_name: decimal_1
  }

  measure: sma28_tpt_calendar_minutes {
    label: "SMA28 TPT Calendar Minutes"
    group_label: "SLAs - TPT"
    group_item_label: "SMA28 Calendar Minutes"
    type: number
    sql: AVG(${tpt_calendar_minutes}) OVER (
         ORDER BY ${created_at_date}
         ROWS BETWEEN 27 PRECEDING AND CURRENT ROW
       ) ;;
    value_format_name: decimal_1
  }

# TPT Business Minutes
  measure: sma7_tpt_business_minutes {
    label: "SMA7 TPT Business Minutes"
    group_label: "SLAs - TPT"
    group_item_label: "SMA7 Business Minutes"
    type: number
    sql: AVG(${tpt_business_minutes}) OVER (
         ORDER BY ${created_at_date}
         ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
       ) ;;
    value_format_name: decimal_1
  }

  measure: sma28_tpt_business_minutes {
    label: "SMA28 TPT Business Minutes"
    group_label: "SLAs - TPT"
    group_item_label: "SMA28 Business Minutes"
    type: number
    sql: AVG(${tpt_business_minutes}) OVER (
         ORDER BY ${created_at_date}
         ROWS BETWEEN 27 PRECEDING AND CURRENT ROW
       ) ;;
    value_format_name: decimal_1
  }

# TPT Calendar Hours (converting minutes to hours)
  measure: sma7_tpt_calendar_hours {
    label: "SMA7 TPT Calendar Hours"
    group_label: "SLAs - TPT"
    group_item_label: "SMA7 Calendar Hours"
    type: number
    sql: AVG(${tpt_calendar_minutes}/60) OVER (
         ORDER BY ${created_at_date}
         ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
       ) ;;
    value_format_name: decimal_1
  }

  measure: sma28_tpt_calendar_hours {
    label: "SMA28 TPT Calendar Hours"
    group_label: "SLAs - TPT"
    group_item_label: "SMA28 Calendar Hours"
    type: number
    sql: AVG(${tpt_calendar_minutes}/60) OVER (
         ORDER BY ${created_at_date}
         ROWS BETWEEN 27 PRECEDING AND CURRENT ROW
       ) ;;
    value_format_name: decimal_1
  }

# TPT Business Hours (converting minutes to hours)
  measure: sma7_tpt_business_hours {
    label: "SMA7 TPT Business Hours"
    group_label: "SLAs - TPT"
    group_item_label: "SMA7 Business Hours"
    type: number
    sql: AVG(${tpt_business_minutes}/60) OVER (
         ORDER BY ${created_at_date}
         ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
       ) ;;
    value_format_name: decimal_1
  }

  measure: sma28_tpt_business_hours {
    label: "SMA28 TPT Business Hours"
    group_label: "SLAs - TPT"
    group_item_label: "SMA28 Business Hours"
    type: number
    sql: AVG(${tpt_business_minutes}/60) OVER (
         ORDER BY ${created_at_date}
         ROWS BETWEEN 27 PRECEDING AND CURRENT ROW
       ) ;;
    value_format_name: decimal_1
  }

######################################################
# FRT Time Metrics SMA Measures
######################################################
# FRT Calendar Minutes
  measure: sma7_frt_calendar_minutes {
    label: "SMA7 FRT Calendar Minutes"
    group_label: "SLAs - FRT"
    group_item_label: "SMA7 Calendar Minutes"
    type: number
    sql: AVG(${frt_calendar_minutes}) OVER (
         ORDER BY ${created_at_date}
         ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
       ) ;;
    value_format_name: decimal_1
  }

  measure: sma28_frt_calendar_minutes {
    label: "SMA28 FRT Calendar Minutes"
    group_label: "SLAs - FRT"
    group_item_label: "SMA28 Calendar Minutes"
    type: number
    sql: AVG(${frt_calendar_minutes}) OVER (
         ORDER BY ${created_at_date}
         ROWS BETWEEN 27 PRECEDING AND CURRENT ROW
       ) ;;
    value_format_name: decimal_1
  }

# FRT Business Minutes
  measure: sma7_frt_business_minutes {
    label: "SMA7 FRT Business Minutes"
    group_label: "SLAs - FRT"
    group_item_label: "SMA7 Business Minutes"
    type: number
    sql: AVG(${frt_business_minutes}) OVER (
         ORDER BY ${created_at_date}
         ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
       ) ;;
    value_format_name: decimal_1
  }

  measure: sma28_frt_business_minutes {
    label: "SMA28 FRT Business Minutes"
    group_label: "SLAs - FRT"
    group_item_label: "SMA28 Business Minutes"
    type: number
    sql: AVG(${frt_business_minutes}) OVER (
         ORDER BY ${created_at_date}
         ROWS BETWEEN 27 PRECEDING AND CURRENT ROW
       ) ;;
    value_format_name: decimal_1
  }

# FRT Calendar Hours (converting minutes to hours)
  measure: sma7_frt_calendar_hours {
    label: "SMA7 FRT Calendar Hours"
    group_label: "SLAs - FRT"
    group_item_label: "SMA7 Calendar Hours"
    type: number
    sql: AVG(${frt_calendar_minutes}/60) OVER (
         ORDER BY ${created_at_date}
         ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
       ) ;;
    value_format_name: decimal_1
  }

  measure: sma28_frt_calendar_hours {
    label: "SMA28 FRT Calendar Hours"
    group_label: "SLAs - FRT"
    group_item_label: "SMA28 Calendar Hours"
    type: number
    sql: AVG(${frt_calendar_minutes}/60) OVER (
         ORDER BY ${created_at_date}
         ROWS BETWEEN 27 PRECEDING AND CURRENT ROW
       ) ;;
    value_format_name: decimal_1
  }

# FRT Business Hours (converting minutes to hours)
  measure: sma7_frt_business_hours {
    label: "SMA7 FRT Business Hours"
    group_label: "SLAs - FRT"
    group_item_label: "SMA7 Business Hours"
    type: number
    sql: AVG(${frt_business_minutes}/60) OVER (
         ORDER BY ${created_at_date}
         ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
       ) ;;
    value_format_name: decimal_1
  }

  measure: sma28_frt_business_hours {
    label: "SMA28 FRT Business Hours"
    group_label: "SLAs - FRT"
    group_item_label: "SMA28 Business Hours"
    type: number
    sql: AVG(${frt_business_minutes}/60) OVER (
         ORDER BY ${created_at_date}
         ROWS BETWEEN 27 PRECEDING AND CURRENT ROW
       ) ;;
    value_format_name: decimal_1
  }

  ######################################################
# Time Open
######################################################


  dimension: time_open {
    label: "Hs Open"
    group_label: "Time Open"
    type: number
    value_format: "[hh]:mm:ss"
    sql: datediff(second, ${created_at_raw}, coalesce(${closed_at_raw}, current_timestamp()))/86400.0  ;;
    description: "Calculates the total time a cases remained opened. If the issue is still open, the duration is calculated from `created_at` to the current timestamp if case is still open; otherwise, it is calculated from `created_at` to `closed_at`."

  }

  dimension: days_open_formatted {
    label: "Days Open"
    group_label: "Time Open"
    type: number
    value_format: "[>=1]d\"days\" h\"h\" m\"m\" s\"s\";h\"h\" m\"m\" s\"s\"; 0s"
    sql: datediff(second, ${created_at_raw}, coalesce(${closed_at_raw}, current_timestamp()))/86400.0  ;;
    description: "Calculates the total days a cases remained opened. If the issue is still open, the duration is calculated from `created_at` to the current timestamp if case is still open; otherwise, it is calculated from `created_at` to `closed_at`."
  }

  measure: avg_total_time_open {
    label: "Hs Open Avg"
    group_label: "Time Open"
    type: average
    value_format: "[hh]:mm:ss"
    sql: ${time_open} ;;
    description: "Calculates the total time a case remained open. If the case is still open, it calculates from `created_at` to the current timestamp; otherwise, from `created_at` to `closed_at`."
  }

  measure: avg_total_days_open_formatted {
    label: "Days Open Avg"
    group_label: "Time Open"
    type: average
    value_format: "[>=1]d\"days\" h\"h\" m\"m\" s\"s\";h\"h\" m\"m\" s\"s\"; 0s"
    sql: ${days_open_formatted} ;;
    description: "Displays the total days a case remained open with a formatted output. If the case is still open, the duration is calculated from `created_at` to the current timestamp; otherwise, from `created_at` to `closed_at`."
  }

  measure: median_total_time_open {
    label: "Hs Open Median"
    group_label: "Time Open"
    type: median
    value_format: "[hh]:mm:ss"
    sql: ${time_open} ;;
    description: "Calculates the median total time a case remained open. If the case is still open, it calculates from `created_at` to the current timestamp; otherwise, from `created_at` to `closed_at`."
  }

  measure: median_total_days_open_formatted {
    label: "Days Open Median"
    group_label: "Time Open"
    type: median
    value_format: "[>=1]d\"days\" h\"h\" m\"m\" s\"s\";h\"h\" m\"m\" s\"s\"; 0s"
    sql: ${days_open_formatted} ;;
    description: "Displays the median total days a case remained open with a formatted output. If the case is still open, the duration is calculated from `created_at` to the current timestamp; otherwise, from `created_at` to `closed_at`."
  }

  measure: p95_total_time_open {
    label: "Hs Open p95"
    group_label: "Time Open"
    type: percentile
    percentile: 95
    value_format: "[hh]:mm:ss"
    sql: ${time_open} ;;
    description: "Calculates the p95 total time a case remained open. If the case is still open, it calculates from `created_at` to the current timestamp; otherwise, from `created_at` to `closed_at`."
  }

  measure: p95_total_days_open_formatted {
    label: "Days Open p95"
    group_label: "Time Open"
    type: percentile
    percentile: 95
    value_format: "[>=1]d\"days\" h\"h\" m\"m\" s\"s\";h\"h\" m\"m\" s\"s\"; 0s"
    sql: ${days_open_formatted} ;;
    description: "Displays the p95 of total days a case remained open with a formatted output. If the case is still open, the duration is calculated from `created_at` to the current timestamp; otherwise, from `created_at` to `closed_at`."
  }


  ##### Rolling Window ########

  parameter: rolling_timeframe_window_days {
    label: "Rolling Timeframe Window (Days)"
    group_label: "Rolling Window"
    type: unquoted
    default_value: "30"
    allowed_value: {
      label: "30 Days"
      value: "30"
    }
    allowed_value: {
      label: "60 Days"
      value: "60"
    }
    allowed_value: {
      label: "90 Days"
      value: "90"
    }
    allowed_value: {
      label: "120 Days"
      value: "120"
    }
  }

  dimension: is_within_dynamic_rolling_window {
    hidden: yes
    type: yesno
    label: "Within Rolling Window"
    group_label: "Rolling Window"
    sql:
    CASE
      WHEN ${closed_at_date} IS NOT NULL THEN
        DATEDIFF(day, ${created_at_date}, ${closed_at_date}) <= {% parameter rolling_timeframe_window_days %}
      ELSE
        DATEDIFF(day, ${created_at_date}, CURRENT_DATE) <= {% parameter rolling_timeframe_window_days %}
    END ;;
    description: "Returns 'Yes' if the ticket was closed or is still open within the selected rolling timeframe window from its creation date."
  }

  measure: count_closed_within_24h_rolling {
    label: "# < 24h (Rolling Window)"
    group_label: "SLAs - TTC"
    type: count
    filters: [
      ttc_below_24h: "yes",
      is_within_dynamic_rolling_window: "yes"
    ]
    description: "Number of tickets closed within 24h of creation, filtered by selected rolling window days."

  }

  measure: count_not_closed_within_24h_rolling {
    label: "# ≥ 24h (Rolling Window)"
    group_label: "SLAs - TTC"
    type: count
    filters: [
      ttc_below_24h: "no",
      is_within_dynamic_rolling_window: "yes"
    ]
    description: "Number of tickets closed in 24h or more, filtered by selected rolling window days."
  }

  measure: total_cases_rolling {
    label: "# Cases (Rolling Window)"
    group_label: "Count Support Cases"
    type: count
    filters: [is_within_dynamic_rolling_window: "yes"]
    description: "Total tickets created within the selected rolling window days."
    }

  measure: percent_closed_within_24h_rolling {
    label: "% < 24h (Rolling Window)"
    group_label: "SLAs - TTC"
    type: number
    sql: CASE
         WHEN ${total_cases_rolling} = 0 THEN NULL
         ELSE 1.0 * ${count_closed_within_24h_rolling} / ${total_cases_rolling}
       END ;;
    value_format_name: percent_2
    description: "Percentage of tickets closed within 24h, filtered by the selected rolling window days)."

    }

######################################################
#  Comments - Averages
######################################################


  measure: avg_zd_number_of_public_comments {
    group_label: "Messages"
    label: "Avg ZD Public Comments"
    type: average
    sql: ${zd_number_of_public_comments} ;;
    description: "Average of all public comments across all zendesk tickets linked to the root ticket."
    value_format: "0.##"
  }

  measure: avg_zd_number_of_agent_public_comments {
    group_label: "Messages"
    label: "Avg ZD Agent Public Comments"
    type: average
    sql: ${zd_number_of_agent_public_comments} ;;
    description: "Average of all public agent comments across all zendesk tickets linked to the root ticket."
    value_format: "0.##"
  }

  measure: avg_zd_number_of_requester_public_comments {
    group_label: "Messages"
    label: "Avg ZD Requester Public Comments"
    type: average
    sql: ${zd_number_of_requester_public_comments} ;;
    description: "Average of all customer public comments across all zendesk tickets linked to the root ticket."
    value_format: "0.##"
  }

  measure: avg_zd_number_of_internal_comments {
    group_label: "Messages"
    label: "Avg ZD Internal Comments"
    type: average
    sql: ${zd_number_of_internal_comments} ;;
    description: "Average of all internal comments across all zendesk tickets linked to the root ticket."
    value_format: "0.##"
  }

  measure: avg_zd_number_of_agent_internal_comments {
    group_label: "Messages"
    label: "Avg ZD Agent Internal Comments"
    type: average
    sql: ${zd_number_of_agent_internal_comments} ;;
    description: "Average of all internal agent comments across all zendesk tickets linked to the root ticket."
    value_format: "0.##"
  }

  measure: avg_zd_number_of_requester_internal_comments {
    group_label: "Messages"
    label: "Avg ZD Requester Internal Comments"
    type: average
    sql: ${zd_number_of_requester_internal_comments} ;;
    description: "Average of all internal customer comments across all zendesk tickets linked to the root ticket. These are typically not actual customer comments, but rather comments generated on customer behalf, such as AI ticket summary."
    value_format: "0.##"
  }

  measure: avg_jira_number_of_agent_internal_comments {
    group_label: "Messages"
    label: "Avg Jira Agent Internal Comments"
    type: average
    sql: ${jira_number_of_agent_internal_comments} ;;
    description: "Average of all comments across all jira tickets linked to the root ticket."
    value_format: "0.##"
  }

  measure: avg_ai_number_of_requester_public_comments {
    group_label: "Messages"
    label: "Avg AI Requester Public Comments"
    type: average
    sql: ${ai_number_of_requester_public_comments} ;;
    description: "Average of all messages from the AI conversation linked to the root ticket. This can be used to count both either customer messages with AI or AI messages sent to the customer, as relationship between those is always 1 to 1."
    value_format: "0.##"
  }

  measure: avg_number_of_agent_internal_comments {
    group_label: "Messages"
    label: "Avg Agent Internal Comments"
    type: average
    sql: ${number_of_agent_internal_comments} ;;
    description: "Average of all internal agent messages from both Zendesk and Jira, linked to the root ticket."
    value_format: "0.##"
  }

  measure: avg_number_of_agent_comments {
    group_label: "Messages"
    label: "Avg Agent Comments"
    type: average
    sql: ${number_of_agent_comments} ;;
    description: "Average of all internal and external agent messages from both Zendesk and Jira, linked to the root ticket."
    value_format: "0.##"
  }

  measure: avg_number_of_requester_public_comments {
    group_label: "Messages"
    label: "Avg Requester Public Comments"
    type: average
    sql: ${number_of_requester_public_comments} ;;
    description: "Average of all requester public comments across all zendesk and AI tickets linked to the root ticket."
    value_format: "0.##"
  }

######################################################
#  Comments - P95
######################################################


  measure: p95_zd_number_of_public_comments {
    group_label: "Messages"
    label: "P95 ZD Public Comments"
    type: percentile
    percentile: 95
    sql: ${zd_number_of_public_comments} ;;
    description: "95th Percentile of all public comments across all zendesk tickets linked to the root ticket."
    value_format: "0.##"
  }

  measure: p95_zd_number_of_agent_public_comments {
    group_label: "Messages"
    label: "P95 ZD Agent Public Comments"
    type: percentile
    percentile: 95
    sql: ${zd_number_of_agent_public_comments} ;;
    description: "95th Percentile of all public agent comments across all zendesk tickets linked to the root ticket."
    value_format: "0.##"
  }

  measure: p95_zd_number_of_requester_public_comments {
    group_label: "Messages"
    label: "P95  ZD Requester Public Comments"
    type: percentile
    percentile: 95
    sql: ${zd_number_of_requester_public_comments} ;;
    description: "95th Percentile of all customer public comments across all zendesk tickets linked to the root ticket."
    value_format: "0.##"
  }

  measure: p95_zd_number_of_internal_comments {
    group_label: "Messages"
    label: "P95  ZD Internal Comments"
    type: percentile
    percentile: 95
    sql: ${zd_number_of_internal_comments} ;;
    description: "95th Percentile of all internal comments across all zendesk tickets linked to the root ticket."
    value_format: "0.##"
  }

  measure: p95_zd_number_of_agent_internal_comments {
    group_label: "Messages"
    label: "P95 ZD Agent Internal Comments"
    type: percentile
    percentile: 95
    sql: ${zd_number_of_agent_internal_comments} ;;
    description: "95th Percentile of all internal agent comments across all zendesk tickets linked to the root ticket."
    value_format: "0.##"
  }

  measure: p95_zd_number_of_requester_internal_comments {
    group_label: "Messages"
    label: "P95 ZD Requester Internal Comments"
    type: percentile
    percentile: 95
    sql: ${zd_number_of_requester_internal_comments} ;;
    description: "95th Percentile of all internal customer comments across all zendesk tickets linked to the root ticket. These are typically not actual customer comments, but rather comments generated on customer behalf, such as AI ticket summary."
    value_format: "0.##"
  }

  measure: p95_jira_number_of_agent_internal_comments {
    group_label: "Messages"
    label: "P95 Jira Agent Internal Comments"
    type: percentile
    percentile: 95
    sql: ${jira_number_of_agent_internal_comments} ;;
    description: "95th Percentile of all comments across all jira tickets linked to the root ticket."
    value_format: "0.##"
  }

  measure: p95_ai_number_of_requester_public_comments {
    group_label: "Messages"
    label: "P95 AI Requester Public Comments"
    type: percentile
    percentile: 95
    sql: ${ai_number_of_requester_public_comments} ;;
    description: "95th Percentile of all messages from the AI conversation linked to the root ticket. This can be used to count both either number of customer messages with AI or AI messages sent to the customer, as relationship between those is always 1 to 1."
    value_format: "0.##"
  }

  measure: p95_number_of_agent_internal_comments {
    group_label: "Messages"
    label: "P95 Agent Internal Comments"
    type: percentile
    percentile: 95
    sql: ${number_of_agent_internal_comments} ;;
    description: "P95 of all internal agent messages from both Zendesk and Jira, linked to the root ticket."
    value_format: "0.##"
  }

  measure: p95_number_of_agent_comments {
    group_label: "Messages"
    label: "P95 Agent Comments"
    type: percentile
    percentile: 95
    sql: ${number_of_agent_comments} ;;
    description: "P95 of all internal and external agent messages from both Zendesk and Jira, linked to the root ticket."
    value_format: "0.##"
  }

  measure: p95_number_of_requester_public_comments {
    group_label: "Messages"
    label: "P95 Requester Public Comments"
    type: percentile
    percentile: 95
    sql: ${number_of_requester_public_comments} ;;
    description: "95th Percentile of all requester public comments across all zendesk and AI tickets linked to the root ticket."
    value_format: "0.##"
  }


######################################################
#  Comments - Medians
######################################################


  measure: Median_zd_number_of_public_comments {
    group_label: "Messages"
    label: "Median ZD Public Comments"
    type: median
    sql: ${zd_number_of_public_comments} ;;
    description: "Median of all public comments across all zendesk tickets linked to the root ticket."
    value_format: "0.##"
  }

  measure: Median_zd_number_of_agent_public_comments {
    group_label: "Messages"
    label: "Median ZD Agent Public Comments"
    type: median
    sql: ${zd_number_of_agent_public_comments} ;;
    description: "Median of all public agent comments across all zendesk tickets linked to the root ticket."
    value_format: "0.##"
  }

  measure: Median_zd_number_of_requester_public_comments {
    group_label: "Messages"
    label: "Median  ZD Requester Public Comments"
    type: median
    sql: ${zd_number_of_requester_public_comments} ;;
    description: "Median of all customer public comments across all zendesk tickets linked to the root ticket."
    value_format: "0.##"
  }

  measure: Median_zd_number_of_internal_comments {
    group_label: "Messages"
    label: "Median  ZD Internal Comments"
    type: median
    sql: ${zd_number_of_internal_comments} ;;
    description: "Median of all internal comments across all zendesk tickets linked to the root ticket."
    value_format: "0.##"
  }

  measure: Median_zd_number_of_agent_internal_comments {
    group_label: "Messages"
    label: "Median ZD Agent Internal Comments"
    type: median
    sql: ${zd_number_of_agent_internal_comments} ;;
    description: "Median of all internal agent comments across all zendesk tickets linked to the root ticket."
    value_format: "0.##"
  }

  measure: Median_zd_number_of_requester_internal_comments {
    group_label: "Messages"
    label: "Median ZD Requester Internal Comments"
    type: median
    sql: ${zd_number_of_requester_internal_comments} ;;
    description: "Median of all internal customer comments across all zendesk tickets linked to the root ticket. These are typically not actual customer comments, but rather comments generated on customer behalf, such as AI ticket summary."
    value_format: "0.##"
  }

  measure: Median_jira_number_of_agent_internal_comments {
    group_label: "Messages"
    label: "Median Jira Agent Internal Comments"
    type: median
    sql: ${jira_number_of_agent_internal_comments} ;;
    description: "Median of all comments across all jira tickets linked to the root ticket."
    value_format: "0.##"
  }

  measure: Median_ai_number_of_requester_public_comments {
    group_label: "Messages"
    label: "Median AI Requester Public Comments"
    type: median
    sql: ${ai_number_of_requester_public_comments} ;;
    description: "Median of all messages from the AI conversation linked to the root ticket. This can be used to count both either number of customer messages with AI or AI messages sent to the customer, as relationship between those is always 1 to 1."
    value_format: "0.##"
  }

  measure: Median_number_of_agent_internal_comments {
    group_label: "Messages"
    label: "Median Agent Internal Comments"
    type: median
    sql: ${number_of_agent_internal_comments} ;;
    description: "Median of all internal agent messages from both Zendesk and Jira, linked to the root ticket."
    value_format: "0.##"
  }

  measure: Median_number_of_agent_comments {
    group_label: "Messages"
    label: "Median Agent Comments"
    type: median
    sql: ${number_of_agent_comments} ;;
    description: "Median of all internal and external agent messages from both Zendesk and Jira, linked to the root ticket."
    value_format: "0.##"
  }

  measure: Median_number_of_requester_public_comments {
    group_label: "Messages"
    label: "Median Requester Public Comments"
    type: median
    sql: ${number_of_requester_public_comments} ;;
    description: "Median of all requester public comments across all zendesk and AI tickets linked to the root ticket."
    value_format: "0.##"
  }

  ######################################################
  #  Length of requester first comment
  ######################################################

  measure: avg_length_first_requester_public_comment {
    group_label: "Length of first requester comment"
    label: "Average Length of First Requester Public Comment"
    type: average
    sql: ${length_first_requester_public_comment} ;;
    description: "Average length in characters of the first public comment made by the requester."
    value_format_name: decimal_0
  }

  measure: median_length_first_requester_public_comment {
    group_label: "Length of first requester comment"
    label: "Median Length of First Requester Public Comment"
    type: median
    sql: ${length_first_requester_public_comment} ;;
    description: "Median length in characters of the first public comment made by the requester."
    value_format_name: decimal_0
  }

  measure: min_length_first_requester_public_comment {
    group_label: "Length of first requester comment"
    label: "Min Length of First Requester Public Comment"
    type: min
    sql: ${length_first_requester_public_comment} ;;
    description: "Minimum length in characters of the first public comment made by the requester."
    value_format_name: decimal_0
  }

  measure: p25_length_first_requester_public_comment {
    group_label: "Length of first requester comment"
    label: "25th Percentile Length of First Requester Public Comment"
    type: percentile
    sql: ${length_first_requester_public_comment} ;;
    description: "25th percentile length in characters of the first public comment made by the requester."
    value_format_name: decimal_0
    percentile: 25
  }

  measure: p75_length_first_requester_public_comment {
    group_label: "Length of first requester comment"
    label: "75th Percentile Length of First Requester Public Comment"
    type: percentile
    sql: ${length_first_requester_public_comment} ;;
    description: "75th percentile length in characters of the first public comment made by the requester."
    value_format_name: decimal_0
    percentile: 75
  }

  measure: max_length_first_requester_public_comment {
    group_label: "Length of first requester comment"
    label: "Max Length of First Requester Public Comment"
    type: max
    sql: ${length_first_requester_public_comment} ;;
    description: "Maximum length in characters of the first public comment made by the requester."
    value_format_name: decimal_0
  }
#}

}
