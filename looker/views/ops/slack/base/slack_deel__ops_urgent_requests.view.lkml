view: slack_deel__ops_urgent_requests {
  sql_table_name:
   -- if dev -- @{dev_DATABASE}.@{slack_SCHEMA}.slack_deel__ops_urgent_requests
   -- if prod -- @{prod_DATABASE}.@{slack_SCHEMA}.slack_deel__ops_urgent_requests
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:09/16/24;;
## Updated date:09/16/24;;
## Description:' Owner: javier.gamboa@deel.com
#      Business Owner: Mohamed Tantawy (mohamed.tantawy@deel.com)
#      This model is for storing data for gsheet tracking slack channel ID C07A87X3867 urgent requests workflow.
 #     Gsheet documentation link: https://docs.google.com/spreadsheets/d/1hZfcxvEdtlXD8Ma-r9d9swNhPFitMT_iu5NsIQ9IND8/edit?gid=1451775280#gid=1451775280';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: urgent_request_id {
    hidden:  yes
    primary_key: yes
    type: number
    sql: ${TABLE}.urgent_request_id ;;
    description: "google sheet row number"
  }

  dimension: urgent_request_escalation_reason {
    label: "Escalation Reason"
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.urgent_request_escalation_reason ;;
    description: "The reason for escalating the issue into the urgent request workflow. It helps categorize and track the escalation rationale."
  }

  dimension: urgent_request_root_cause {
    label: "Root Cause"
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.urgent_request_root_cause ;;
    description: "The primary cause or reason identified for the urgent request. This field helps in understanding the underlying issue that led to the urgent request, providing insights into recurring problems or critical areas needing attention."
  }

  dimension: urgent_request_team {
    label: "Team"
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.urgent_request_team ;;
    description: "Identifies the team handling the urgent request. It ensures proper accountability and tracking for resolution."
  }

  dimension: urgent_request_slack_link {
    label: "Request Link"
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.urgent_request_slack_link ;;
    html: <a href="{{ value }}" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16> {{ value }}</a> ;;
    description: "The link to the Slack thread where the request is being handled. It facilitates displaying the thread in Looker."
  }

  dimension: urgent_request_priority {
    label: "Priority"
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.urgent_request_priority ;;
    description: "The priority level assigned to the urgent request, helping categorize urgency and prioritize resolution efforts."
  }

  dimension: urgent_request_submitted_by {
    label: "Submitted By"
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.urgent_request_submitted_by ;;
    description: "The email of the person who submitted the urgent request, providing accountability and contact information for follow-up."
  }

  dimension: urgent_request_country {
    label: "Country"
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.urgent_request_country ;;
    description: "The country where the urgent request originated from. Null for many records, as not all teams are required to use it and it was released on Sep-25."
  }

  dimension: urgent_request_reassignment_count {
    label: "Reassignment Count"
    group_label: "1 - Requests Details"
    type: number
    sql: ${TABLE}.urgent_request_reassignment_count ;;
    description: "The number of times this urgent request was reassigned between team members or departments. This helps track complex cases that require multiple handoffs and can indicate workflow inefficiencies or complexity."
  }

  dimension: urgent_request_is_non_urgent {
    label: "Is Non-Urgent"
    group_label: "1 - Requests Details"
    type: yesno
    sql: ${TABLE}.urgent_request_is_non_urgent ;;
    description: "Boolean flag indicating whether this request was incorrectly categorized as urgent. This helps identify false positives in the urgent request workflow and can be used to improve triage processes."
  }

  dimension: has_jira_zendesk_ticket {
    label: "Has Jira/Zendesk Ticket"
    group_label: "1 - Requests Details"
    type: yesno
    sql: ${TABLE}.has_jira_zendesk_ticket ;;
    description: "Boolean flag indicating whether a Jira or Zendesk ticket has been created for this urgent request. This helps track which requests have formal tickets for resolution tracking and escalation purposes."
  }

  dimension_group: urgent_request_created_at {
    label: "Created"
    group_label: "2 - Created At Timeframes"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.urgent_request_created_at ;;
    description: "Timestamp indicating when the urgent request was created in the slack channel."
  }

  dimension_group: urgent_request_first_reply_at {
    label: "First Reply"
    group_label: "2 - First Reply At Timeframes"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.urgent_request_first_reply_at ;;
    description: "Timestamp for the first response to the urgent request. This tracks the First Response Time (FRT), which is the first button the team presses or first message left in the thread depending on the workflow setup."
  }

  dimension_group: urgent_request_resolved_at {
    label: "Resolved"
    group_label: "2 - Resolved At Timeframes"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.urgent_request_resolved_at ;;
    description: "Timestamp for the resolution to the urgent request. This tracks the Total Resolution Time (FRT), which is the second or last button the team presses depending on the workflow setup."
  }

  dimension: hrx_manager_slack_user_id {
    hidden: yes
    label: "HRX Manager Slack User ID"
    group_label: "3 - HRX Requests Resolutions"
    type: string
    sql: ${TABLE}.hrx_manager_slack_user_id ;;
    description: "Unique ID of the slack user"
  }

  dimension: hrx_ops_manager_on_call {
    label: "Manager On Call"
    group_label: "3 - HRX Requests Resolutions"
    type: string
    sql: ${TABLE}.hrx_ops_manager_on_call ;;
    description: "The slack profile display name of the HRX operations manager on call handling the urgent request"
  }

  dimension: hrx_reject_reason {
    label: "Reject Reason"
    group_label: "3 - HRX Requests Resolutions"
    type: string
    sql: ${TABLE}.hrx_reject_reason ;;
    description: "The reason provided when an urgent assist request is rejected"
  }

  dimension: hrx_urgent_topic {
    label: "Urgent Topic"
    group_label: "3 - HRX Requests Resolutions"
    type: string
    sql: ${TABLE}.hrx_urgent_topic ;;
    description: "The topic or category of the urgent request (e.g., Onboarding, Offboarding, Not HRX Scope)"
  }

  dimension: hrx_manager_first_name {
    label: "Manager First Name"
    group_label: "3 - HRX Requests Resolutions"
    type: string
    sql: ${TABLE}.hrx_manager_first_name ;;
    description: "First name of slack user"
  }

  dimension: hrx_manager_last_name {
    label: "Manager Last Name"
    group_label: "3 - HRX Requests Resolutions"
    type: string
    sql: ${TABLE}.hrx_manager_last_name ;;
    description: "Last name of slack user"
  }

  dimension: hrx_manager_full_name {
    label: "Manager Full Name"
    group_label: "3 - HRX Requests Resolutions"
    type: string
    sql: ${TABLE}.hrx_manager_full_name ;;
    description: "Full name of the HRX operations manager (concatenation of first and last name from Slack user profile)"
  }

  dimension: hrx_manager_email {
    label: "Manager Email"
    group_label: "3 - HRX Requests Resolutions"
    type: string
    sql: ${TABLE}.hrx_manager_email ;;
    html: <a href="mailto:{{ value }}" target="_blank">{{ value }}</a> ;;
    description: "Deel email address of the slack user"
  }

  dimension: hrx_is_closed {
    label: "Is Closed"
    group_label: "3 - HRX Requests Resolutions"
    type: yesno
    sql: ${TABLE}.hrx_is_closed ;;
    description: "Boolean flag indicating whether the HRX urgent request has been closed (has a close timestamp). Used to filter for completed requests only."
  }

  dimension_group: hrx_closed_at {
    label: "HRX Closed"
    group_label: "3 - HRX Requests Resolutions"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.hrx_closed_at ;;
    description: "The parsed timestamp when the HRX urgent request was closed, standardized from various date formats found in the raw data"
  }

#}

}
