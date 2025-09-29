view: fact_ops_support_cases {
  sql_table_name:
   -- if dev -- dev_analytics.ops.fact_ops_support_cases
   -- if prod -- analytics.ops.fact_ops_support_cases
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HANNAH_WEBB' ;;
## Created date:02/21/25;;
## Updated date:02/21/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: support_case_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.support_case_id ;;
    description: "Unique key of the model"
  }

  dimension: root_ticket_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.root_ticket_id ;;
    description: "Unique identifier of the ticket that started the movement chain"
    html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="https://d1eipm3vz40hy0.cloudfront.net/images/logos/zendesk-favicon.ico" height=16 width=16> {{ value }}</a> ;;
  }

  dimension: deel_ai_conversation_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.deel_ai_conversation_id ;;
    html: <a href="https://wiki.deel.network/a/ai-conversations/{{ value }}" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16>{{ value }}</a> ;;
    description: "This field represents the unique identifier (ID) linking to the associated conversation in Deel AI for Zendesk tickets. It is used to track and reference specific conversations that have been taken place within the support process, ensuring that any related AI-driven interactions are correctly linked to the corresponding support ticket in Zendesk."
  }

  dimension: organization_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.organization_id ;;
    html: <a href="https://admin.deel.network/organizations/{{ value }}/overview" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    description: "The id of the organization in the Deel platform"
  }

  dimension: employee_contract_id {
    hidden: yes
    group_label: "IDs"
    type: string
    sql: ${TABLE}.employee_contract_id ;;
    description: "Unique key for the Employee Contract ID affected. It is mentioned in the ticket when the tickets is created in the Payroll Communication Center or fetched from the conversation history if mentioned "
  }

  dimension: payroll_event_id {
    hidden: yes
    group_label: "IDs"
    type: string
    sql: ${TABLE}.payroll_event_id ;;
    description: "Unique key for the Payroll Event that is link to each Payroll Cycle run. The Payroll Event ID is filled in when a ticket comes from the Payroll Communication Center or it is fetched from the conversation history if mentioned"
  }

  dimension: support_case_initiated_with {
    group_label: "Case Handled By"
    type: string
    sql: ${TABLE}.support_case_initiated_with ;;
    description: "Who was the case opened with; AI or agent"
  }

  dimension: support_case_closed_by {
    group_label: "Case Handled By"
    type: string
    sql: ${TABLE}.support_case_closed_by ;;
    description: "Who closed the ticket; AI or agent"
  }

  dimension: final_linked_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.final_linked_id ;;

    html:
    {% if final_tool._value == 'jira' %}
    <a href="https://letsdeel.atlassian.net/browse/{{ rendered_value }}" target="_blank" rel="noopener noreferrer">
    <img src="https://www.google.com/s2/favicons?domain=atlassian.com" height="16" width="16" alt="Jira"> {{ rendered_value }}
    </a>
    {% elsif final_tool._value == 'zendesk' %}
    <a href="https://letsdeel.zendesk.com/agent/tickets/{{ rendered_value }}" target="_blank" rel="noopener noreferrer">
    <img src="https://d1eipm3vz40hy0.cloudfront.net/images/logos/zendesk-favicon.ico" height="16" width="16" alt="Zendesk"> {{ rendered_value }}
    </a>
    {% elsif final_tool._value == 'gainsight' %}
    <a href="https://deel.eu.gainsightcloud.com/v1/ui/cockpit#/list/cta/{{ rendered_value }}" target="_blank" rel="noopener noreferrer">
    <img src="https://www.google.com/s2/favicons?domain=gainsight.com" height="16" width="16" alt="Gainsight"> {{ rendered_value }}
    </a>
    {% elsif final_tool._value == 'workbench' %}
    <a href="https://admin.deel.network/ops-workbench/{{ rendered_value }}" target="_blank" rel="noopener noreferrer">
    <span style="display:inline-block;
    background-color:#7C3AED;
    color:white;
    font-weight:bold;
    font-size:11px;
    line-height:18px;
    text-align:center;
    width:24px;
    height:18px;
    border-radius:4px;
    margin-right:4px;">WB</span>
    {{ rendered_value }}
    </a>
    {% else %}
    {{ rendered_value }}
    {% endif %};;

    description: "Unique ID of the last ticket/issue in the chain (Zendesk ID, Jira Issue key, Gainsight Action, or Workbench Task)."
  }




  dimension: final_tool {
    group_label: "Final Movement"
    type: string
    sql: ${TABLE}.final_tool ;;
    description: "Tool that the support case ends in"
  }

  dimension: final_escalation_group {
    group_label: "Final Movement"
    type: string
    sql: ${TABLE}.final_escalation_group ;;
    description: "Last escalation on the support case"
  }

  dimension: final_group_category {
    group_label: "Final Movement"
    type: string
    sql: ${TABLE}.final_group_category ;;
    description: "Current group category on the last ticket of the support case"
  }

  dimension: initial_group_category {
    group_label: "Root Ticket fields"
    type: string
    sql: ${TABLE}.initial_group_category ;;
    description: "Current group category on the last ticket of the support case"
  }

  dimension: escalated_groups_list {
    group_label: "Movements"
    type: string
    sql: ${TABLE}.escalated_groups_list ;;
    description: "List of the groups that the support case is escalated to in chronological order"
  }

  dimension: channel {
    group_label: "Root Ticket fields"
    type: string
    sql: ${TABLE}.channel ;;
    description: "Contact entry point, how the end-user reached out to us (Internal Form, External Form, App, etc.) for the root ticket"
  }

  dimension: channel_category {
    group_label: "Root Ticket fields"
    type: string
    sql: ${TABLE}.channel_category ;;
    description: "The Category of the Channel/Tool(email, Voice, Chat, etc) the end-user used to communicate with us for the root ticket"
  }

  dimension: support_root_cause {
    group_label: "Root Ticket - Root Cause"
    type: string
    sql: ${TABLE}.support_root_cause ;;
    description: "Root cause of the root ticket"
  }

  dimension: product_team {
    group_label: "Root Ticket - Root Cause"
    type: string
    sql: ${TABLE}.product_team ;;
    description: "Product team of the root ticket of the support case"
  }

  dimension: product_vertical {
    group_label: "Root Ticket - Root Cause"
    type: string
    sql: ${TABLE}.product_vertical ;;
    description: "Product vertical of the root ticket of the support case"
  }

  dimension: domain {
    group_label: "Root Ticket - Root Cause"
    type: string
    sql: ${TABLE}.domain ;;
    description: "Domain of the root ticket of the support case"
  }

  dimension: profile_type {
    group_label: "Requester"
    type: string
    sql: ${TABLE}.profile_type ;;
    description: "Profile type of the requester on the first ticket on the support case"
  }

  dimension: worker_type {
    group_label: "Requester"
    type: string
    sql: ${TABLE}.worker_type ;;
    description: "Worker type of the requester on the first ticket on the support case"
  }

  dimension: requester_email {
    group_label: "Requester"
    type: string
    sql: ${TABLE}.requester_email ;;
    description: "Email of the requester on the first ticket on the support case"
  }

  dimension: support_case_status {
    group_label: "Status"
    type: string
    sql: ${TABLE}.support_case_status ;;
    description: "Current status of the support case."
  }

  dimension: movements {
    group_label: "Movements"
    type: number
    sql: ${TABLE}.movements ;;
    description: "Number of ticket/issue movements in the support case"
  }

  dimension: escalations {
    group_label: "Movements"
    type: number
    sql: ${TABLE}.escalations ;;
    description: "Number of escalations within the support case (can be to ZD or Jira)"
  }

  dimension: transfers {
    group_label: "Movements"
    type: number
    sql: ${TABLE}.transfers ;;
    description: "Number of transfers within the support case"
  }

  dimension: ih_requests {
    group_label: "Movements"
    label: "IH Requests"
    type: number
    sql: ${TABLE}.ih_requests ;;
    description: "Number of Internal Help requests within the support case"
  }

  dimension: follow_ups {
    group_label: "Movements"
    type: number
    sql: ${TABLE}.follow_ups ;;
    description: "Number of transfers within the support case"
  }

  dimension: follow_ups_by_end_user {
    group_label: "Reopenings"
    type: number
    sql: ${TABLE}.follow_ups_by_end_user ;;
    description: "Number of followups created by the end user on this support case"
  }

  dimension: reopenings_by_end_user {
    group_label: "Reopenings"
    type: number
    sql: ${TABLE}.reopenings_by_end_user ;;
    description: "Number of times tickets linked to this support case are reopened by the end user according to the CX volume logic"
  }

  dimension: openings_from_hold {
    group_label: "Reopenings"
    type: number
    sql: ${TABLE}.openings_from_hold ;;
    description: "Number of times tickets linked to this support case are opened from hold according to the CX volume logic"
  }

  dimension: distinct_zd_tickets {
    group_label: "Movements"
    type: number
    sql: ${TABLE}.distinct_zd_tickets ;;
    description: "Number of distinct ZD tickets linked to the support case"
  }

  dimension: distinct_jira_issues {
    group_label: "Movements"
    type: number
    sql: ${TABLE}.distinct_jira_issues ;;
    description: "Number of distinct Jira issues linked to the support case"
  }

  dimension: distinct_wb_tasks {
    group_label: "Movements"
    type: number
    sql: ${TABLE}.distinct_wb_tasks ;;
    description: "Number of distinct WB tasks linked to the support case"
  }

  dimension: zd_csats_submitted {
    label: "ZD CSATs Submitted"
    group_label: "CSAT"
    type: number
    sql: ${TABLE}.zd_csats_submitted ;;
    description: "Total number of CSATS submitted for tickets in the support case chain"
  }

  dimension: negative_zd_csats_submitted {
    label: "ZD Negative CSATs Submitted"
    group_label: "CSAT"
    type: number
    sql: ${TABLE}.negative_zd_csats_submitted ;;
    description: "Number of negative CSATs submitted for Zendesk tickets across the support case"
  }

  dimension: zd_csat_total_score {
    hidden: yes # hiding until we figure out CSAT comparison
    group_label: "CSAT"
    type: number
    sql: ${TABLE}.zd_csat_total_score ;;
    description: "Total score of all CSATS submitted for tickets in the support case chain"
  }

  dimension: agent_aisats_submitted {
    label: "Agent AISATs Submitted"
    group_label: "AISAT"
    type: number
    sql: ${TABLE}.agent_aisats_submitted ;;
    description: "Total number of AISATs submitted for tickets in the support case chain"
  }

  dimension: negative_agent_aisats_submitted {
    label: "Agent Negative AISATs Submitted"
    group_label: "AISAT"
    type: number
    sql: ${TABLE}.negative_agent_aisats_submitted ;;
    description: "Number of negative AISATs submitted for Zendesk tickets across the support case"
  }

  dimension: agent_aisat_total_score {
    label: "Agent AISAT Score"
    #hidden: yes # hiding until we figure out CSAT comparison
    group_label: "AISAT"
    type: number
    sql: ${TABLE}.agent_aisat_total_score ;;
    value_format: "0.00"
    description: "Total score of all AISATs submitted for tickets in the support case chain"
  }

  dimension: ai_aisats_submitted {
    label: "AI AISATs Submitted"
    group_label: "AISAT"
    type: number
    sql: ${TABLE}.ai_aisats_submitted ;;
    description: "Total number of AISATs submitted for AI conversations in the support case chain"
  }

  dimension: negative_ai_aisats_submitted {
    label: "AI Negative AISATs Submitted"
    group_label: "AISAT"
    type: number
    sql: ${TABLE}.negative_ai_aisats_submitted ;;
    description: "Number of negative AISATs submitted for AI conversations across the support case"
  }

  dimension: ai_aisat_total_score {
    label: "AI AISAT Score"
    #hidden: yes # hiding until we figure out CSAT comparison
    group_label: "AISAT"
    type: number
    sql: ${TABLE}.ai_aisat_total_score ;;
    value_format: "0.00"
    description: "Total score of all AISATs submitted for AI conversations in the support case chain"
  }

  dimension: deel_ai_csats_submitted {
    hidden: yes
    label: "Deel AI CSATs Submitted"
    group_label: "CSAT"
    type: number
    sql: ${TABLE}.deel_ai_csats_submitted ;;
    description: "Total number of CSATS submitted for Deel AI conversations in the support case chain"
  }

  dimension: negative_deel_ai_csats_submitted {
    hidden: yes
    label: "Deel AI Negative CSATs Submitted"
    group_label: "CSAT"
    type: number
    sql: ${TABLE}.negative_deel_ai_csats_submitted ;;
    description: "Number of negative CSATs submitted for Deel AI conversations across the support case"
  }

  dimension: deel_ai_csat_total_score {
    hidden: yes # hiding until we figure out CSAT comparison
    group_label: "CSAT"
    type: number
    sql: ${TABLE}.deel_ai_csat_total_score ;;
    description: "Total score of all Deel AI CSATS submitted for tickets in the support case chain"
  }

  dimension: tpt_business_seconds {
    hidden: yes
    label: "TPT Business Seconds"
    group_label: "SLAs - TPT"
    group_item_label: "Business Seconds"
    type: number
    sql: ${TABLE}.tpt_business_seconds ;;
    description: "Total number of seconds spent on TPT across all metrics linked to the support case, excluding weekends"
  }

  dimension: tpt_calendar_seconds {
    hidden: yes
    label: "TPT Calendar Seconds"
    group_label: "SLAs - TPT"
    group_item_label: "Calendar Seconds"
    type: number
    sql: ${TABLE}.tpt_calendar_seconds ;;
    description: "Total number of seconds spent on TPT across all metrics linked to the support case, including weekends"
  }

  dimension: frt_business_seconds {
    label: "FRT Business Seconds"
    group_label: "SLAs - FRT"
    group_item_label: "Business Seconds"
    type: number
    sql: ${TABLE}.frt_business_seconds ;;
    description: "First reply time of the support case in business seconds (excluding weekends).
    This is the embedded ZD calc of the FRT on the root ticket."
  }

  dimension: frt_calendar_seconds {
    label: "FRT Calendar Seconds"
    group_label: "SLAs - FRT"
    group_item_label: "Calendar Seconds"
    type: number
    sql: ${TABLE}.frt_calendar_seconds ;;
    description: "First reply time of the support case in seconds (including weekends).
    This is the embedded ZD calc of the FRT on the root ticket."
  }

  dimension: total_nrt_business_seconds {
    hidden: yes
    label: "Total NRT Business Seconds"
    group_label: "SLAs - NRT"
    group_item_label: "Total Business Seconds"
    type: number
    sql: ${TABLE}.total_nrt_business_seconds ;;
    description: "This is the total number of business seconds (excluding weekends) for all NRT instances across the support case. This can be used alongside 'nrt instances' to calculate the average."
  }

  dimension: total_nrt_calendar_seconds {
    hidden: yes
    label: "Total NRT Calendar Seconds"
    group_label: "SLAs - NRT"
    group_item_label: "Total Calendar Seconds"
    type: number
    sql: ${TABLE}.total_nrt_calendar_seconds ;;
    description: "This is the total number of calendar seconds (including weekends) for all NRT instances across the support case. This can be used alongside 'nrt instances' to calculate the average."
  }

  dimension: nrt_instances {
    label: " NRT Instances"
    group_label: "SLAs - NRT"
    group_item_label: "Instances"
    type: number
    sql: ${TABLE}.nrt_instances ;;
    description: "Number of times the NRT metric is applied. These are cases when the end user sends us a public messages on any ticket linked to the support case, where it is not a followup message."
  }

  dimension: distinct_agents {
    type: number
    group_label: "Case Handled By"
    label: "Distinct Agents"
    sql: ${TABLE}.distinct_agents ;;
    description: "Number of distinct agents assigned to the support case, across all tickets"
  }

  dimension: distinct_agents_root_ticket {
    type: number
    group_label: "Case Handled By"
    label: "Distinct Agents - Root Ticket"
    sql: ${TABLE}.distinct_agents ;;
    description: "Number of distinct agents assigned to the root ticket of the support case"
  }

  dimension: distinct_agents_escalated_tickets {
    type: number
    group_label: "Case Handled By"
    label: "Distinct Agents - Escalated Tickets"
    sql: ${TABLE}.distinct_agents ;;
    description: "Number of distinct agents assigned to all escalated tickets from the support case (excluding the root ticket)"
  }

  dimension: time_to_close_calendar_seconds {
    group_label: "SLAs - TTC"
    type: number
    sql: ${TABLE}.time_to_close_calendar_seconds ;;
    description: "Seconds between created at and solved at, excluding weekends"
  }

  dimension: time_to_close_business_seconds {
    group_label: "SLAs - TTC"
    type: number
    sql: ${TABLE}.time_to_close_business_seconds ;;
    description: "Seconds between created at and solved at, including weekends"
  }

  dimension: agent_time_to_close_calendar_seconds {
    group_label: "SLAs - TTC"
    type: number
    sql: ${TABLE}.agent_time_to_close_calendar_seconds ;;
    description: "Seconds between agent support started at and agent support closed at, excluding weekends"
  }

  dimension: agent_time_to_close_business_seconds {
    group_label: "SLAs - TTC"
    type: number
    sql: ${TABLE}.agent_time_to_close_business_seconds ;;
    description: "Seconds between agent support started at and agent support closed at, including weekends"
  }

  dimension: ai_time_to_close_calendar_seconds {
    group_label: "SLAs - TTC"
    type: number
    sql: ${TABLE}.ai_time_to_close_calendar_seconds ;;
    description: "Seconds between AI support started at and AI support closed at, excluding weekends"
  }

  dimension: ai_time_to_close_business_seconds {
    group_label: "SLAs - TTC"
    type: number
    sql: ${TABLE}.ai_time_to_close_business_seconds ;;
    description: "Seconds between AI support started at and AI support closed at, including weekends"
  }

  dimension: pending_calendar_seconds {
    hidden: yes
    group_label: "SLAs - TTC"
    type: number
    sql: ${TABLE}.pending_calendar_seconds ;;
    description: "Seconds that tickets linked to the support case spent in pending"
  }

  dimension: pending_business_seconds {
    hidden: yes
    group_label: "SLAs - TTC"
    type: number
    sql: ${TABLE}.pending_business_seconds ;;
    description: "Business seconds that tickets linked to the support case spent in pending"
  }

  dimension: is_outbound {
    group_label: "Root Ticket fields"
    type: yesno
    sql: ${TABLE}.is_outbound ;;
    description: "Boolean to indicate if the support case was outbound"
  }

  dimension_group: created_at {
    label: "Created"
    group_label: "Created At Timeframes"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter
    ]
    sql: ${TABLE}.created_at ;;
    description: "Timestamp when the support case was created (Deel AI chat created or first ticket)"
  }

  dimension_group: closed_at {
    label: "Closed"
    group_label: "Closed At Timeframes"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter
    ]
    sql: ${TABLE}.closed_at ;;
    description: "Timestamp when the support case was solved.
    Solved timestamp of the last ticket movement on the support case"
  }

  dimension_group: escalated_to_agent_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.escalated_to_agent_at ;;
    description: "For cases that started in AI, this is the timestamp when the support case was escalated to an agent."
  }

  dimension_group: agent_support_started_at {
    label: "Agent Support Timeframes"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.agent_support_started_at ;;
    description: "For cases that started in AI, this is the timestamp when the support case was escalated to an agent, for those that started with an agent, this is the created time."
  }

  dimension_group: agent_support_closed_at {
    label: "Agent Support Timeframes"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.agent_support_closed_at ;;
    description: "This is the time that agent support stopped. This is the time that the last linked movement that is not a Product Feedback issue was closed."
  }

  dimension_group: ai_support_started_at {
    label: "AI Support Timeframes"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.ai_support_started_at ;;
    description: "For cases that started in AI, this is the timestamp when the support case started."
  }

  dimension_group: ai_support_closed_at {
    label: "AI Support Timeframes"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.ai_support_closed_at ;;
    description: "This is the time that AI support stopped. This is either the time that it was escalated to an agent, or when the chat was closed."
  }

  dimension: ticket_ids {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.ticket_ids::string ;;
    description: "Lists the IDs of Zendesk tickets associated with the conversation."
  }

  dimension: issue_keys {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.issue_keys ;;
    description: "Array of the issue keys that the support case passes through"
  }

  dimension: ai_ticket_issue_summary {
    group_label: "Root Ticket - Root Cause AI"
    type: string
    sql: ${TABLE}.ai_ticket_issue_summary ;;
    description: "A summary of the issues discussed in the root ticket. For AI handled tickets, the source is deel_ai_conversation_summary. For agent handled tickets, the source is zendesk_ticket_summary. Where a ticket has been handled by both AI and Agent, we include only the summary from the agent conversation. This is because is some instances AI conversations are merely customers asking to speak to an agent, therefore they are not as descriptive."
  }

  dimension: ai_ticket_issue_itemised {
    group_label: "Root Ticket - Root Cause AI"
    type: string
    sql: ${TABLE}.ai_ticket_issue_itemised ;;
    description: "A detailed breakdown of the issues discussed in the root ticket. For AI handled tickets, the source is deel_ai_conversation_summary. For agent handled tickets, the source is zendesk_ticket_summary. Where a ticket has been handled by both AI and Agent, we include only the summary from the agent conversation. This is because is some instances AI conversations are merely customers asking to speak to an agent, therefore they are not as descriptive."
  }

  dimension: ai_root_cause_category {
    group_label: "Root Ticket - Root Cause AI"
    type: string
    sql: ${TABLE}.ai_root_cause_category ;;
    description: "AI Generated contextual root cause category of the root ticket. For this the Data Science team have a base list of categories which we try to match too, but the model also tries to come up with new ones where it deems appropriate."
  }

  dimension: ai_root_cause_subcategory {
    group_label: "Root Ticket - Root Cause AI"
    type: string
    sql: ${TABLE}.ai_root_cause_subcategory ;;
    description: "AI Generated contextual root cause subcategory of the root ticket. For this the Data Science team have a base list of sub-categories which we try to match too, but the model also tries to come up with new ones where it deems appropriate."
  }

  dimension: zd_number_of_public_comments {
    group_label: "Messages"
    type: number
    hidden: yes
    sql: ${TABLE}.zd_number_of_public_comments ;;
    description: "Total of all public comments across all zendesk tickets linked to the root ticket."
  }

  dimension: zd_number_of_agent_public_comments {
    group_label: "Messages"
    type: number
    hidden: yes
    sql: ${TABLE}.zd_number_of_agent_public_comments ;;
    description: "Total of all public agent comments across all zendesk tickets linked to the root ticket."
  }

  dimension: zd_number_of_requester_public_comments {
    group_label: "Messages"
    type: number
    hidden: yes
    sql: ${TABLE}.zd_number_of_requester_public_comments ;;
    description: "Total of all customer public comments across all zendesk tickets linked to the root ticket."
  }

  dimension: zd_number_of_internal_comments {
    group_label: "Messages"
    type: number
    hidden: yes
    sql: ${TABLE}.zd_number_of_internal_comments ;;
    description: "Total of all internal comments across all zendesk tickets linked to the root ticket."
  }

  dimension: zd_number_of_agent_internal_comments {
    group_label: "Messages"
    type: number
    hidden: yes
    sql: ${TABLE}.zd_number_of_agent_internal_comments ;;
    description: "Total of all internal agent comments across all zendesk tickets linked to the root ticket."
  }

  dimension: zd_number_of_requester_internal_comments {
    group_label: "Messages"
    type: number
    hidden: yes
    sql: ${TABLE}.zd_number_of_requester_internal_comments ;;
    description: "Total of all internal customer comments across all zendesk tickets linked to the root ticket. These are typically not actual customer comments, but rather comments generated on customer behalf, such as AI ticket summary."
  }

  dimension: jira_number_of_agent_internal_comments {
    group_label: "Messages"
    type: number
    hidden: yes
    sql: ${TABLE}.jira_number_of_agent_internal_comments ;;
    description: "Total of all comments across all jira tickets linked to the root ticket."
  }

  dimension: ai_number_of_requester_public_comments {
    group_label: "Messages"
    type: number
    hidden: yes
    sql: ${TABLE}.ai_number_of_requestor_public_comments ;;
    description: "Total of all messages from the AI conversation linked to the root ticket. This can be used to count both either number of customer messages with AI or AI messages sent to the customer, as relationship between those is always 1 to 1."
  }

  dimension: first_requester_public_comment {
    group_label: "Messages"
    type: string
    sql: ${TABLE}.first_requester_public_comment ;;
    description: "Content of the first public comment made by the requester."
  }

  dimension: length_first_requester_public_comment {
    group_label: "Messages"
    type: number
    sql: ${TABLE}.length_first_requester_public_comment ;;
    description: "Length in characters of the first public comment made by the requester."
  }

  dimension: requester_contact_number_rolling_30d {
    group_label: "Requester"
    hidden: yes
    type: number
    sql: ${TABLE}.requester_contact_number_rolling_30d ;;
    description: "Rolling 30-day count of unique contact numbers associated with the requester."
  }

  dimension: is_linked_in_deel_inbox {
    group_label: "Case Handled By"
    type: yesno
    sql: ${TABLE}.is_linked_in_deel_inbox ;;
    description: "Boolean to indicate if this support case has a corresponding Deel Inbox conversation, linked by the Deel AI Conversation ID"
  }

  dimension: is_likely_duplicate_case_from_requester {
    group_label: "Requester"
    type: yesno
    sql: ${TABLE}.is_likely_duplicate_case_from_requester ;;
    description: "Boolean to indicate if the requester on this support case has submitted another support case less than a minute ago. This aims to flag duplicates to indicate bugs in the product."
  }

  dimension_group: requester_previous_support_case_created_at {
    group_label: "Requester"
    type: time
    timeframes: [
      raw,
      time,
    ]
    sql: ${TABLE}.requester_previous_support_case_created_at ;;
    description: "Timestamp when the requester on this support case last created a ticket. This can be used to flag issues in the product."
  }

  dimension_group: requester_profile_type_source {
    group_label: "Requester"
    type: string
    sql: ${TABLE}.requester_profile_type_source ;;
    description: "Either deel_inbox or zendesk. This indicates where the logic for the requester profile type came from"
  }

  dimension_group: requester_profile_type_count {
    group_label: "Requester"
    type: number
    sql: ${TABLE}.requester_profile_type_count ;;
    description: "Number of profile types the requester has on Deel."
  }

#}

}
