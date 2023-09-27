view: dim_jira_status_duration {
  sql_table_name: "DBT_JIRA"."DIM_JIRA_STATUS_DURATION"
    ;;

  dimension: issue_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."ISSUE_ID" ;;
    description: "Primary Key: JIRA identifier"
  }

  dimension: total_hours_as_awaiting_feedback {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_AWAITING_FEEDBACK",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in Awaiting Feedback Status"
  }

  dimension: total_hours_as_backlog {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_BACKLOG",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in Backlog status"
  }

  dimension: total_hours_as_new {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_NEW",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in new status"
  }

  dimension: total_hours_as_in_progress {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_IN_PROGRESS",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in In Progress status"
  }

  dimension: total_hours_as_onhold {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_ONHOLD",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in On Hold status"
  }

  dimension: total_hours_as_open {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_OPEN",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in Open status"
  }

  dimension: total_hours_as_pending_external {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_PENDING_EXTERNAL",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in Pending External status"
  }

  dimension: total_hours_as_pending_internal {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_PENDING_INTERNAL",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in Pending Internal status"
  }

  dimension: total_hours_as_reopened {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_REOPENED",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in Reopened status"
  }

  dimension: total_hours_until_solved {
    label: "Total hs since created until solved (Excludes the time spent in inbetween Solved) "
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_UNTIL_FINAL_SOLVED_WITHOUT_INBETWEEN_TEMPORARY_SOLVED",0) ;;
    value_format_name: duration_hours
    description: "Total hs since created until solved (Excludes the time spent in inbetween Solved)"
  }

  dimension: total_hours_as_priority_triage {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_PRIORITY_TRIAGE",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in Priority Triage status"
  }

  dimension: total_hours_as_selected_for_dev {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_SELECTED_FOR_DEV",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in Selected for Dev status"
  }

  dimension: total_hours_as_ready_for_dev {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_READY_FOR_DEV",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in Ready for Dev status"
  }

  dimension: total_hours_as_pending {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_PENDING",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in Pending status"
  }

  dimension: total_hours_as_pending_call {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_PENDING_CALL",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in Pending Call status"
  }

  dimension: total_hours_as_pending_requestor {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_PENDING_REQUESTOR",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in Pending Requestor status"
  }

  dimension: total_hours_as_in_review {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_IN_REVIEW",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in In Review status"
  }

  dimension: total_hours_as_pending_merge {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_PENDING_MERGE",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in Pending Merge status"
  }

  dimension: total_hours_as_ready_to_deploy {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_READY_TO_DEPLOY",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in Ready to Deploy status"
  }

  dimension: total_hours_as_in_testing {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_IN_TESTING",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in in testing status"
  }

  dimension: total_hours_as_blocked {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_BLOCKED",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in blocked status"
  }

  dimension: total_hours_as_pending_customer {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_PENDING_CUSTOMER",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in Pending Customer status"
  }

  dimension: total_hours_as_pending_external_party {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_PENDING_EXTERNAL_PARTY",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in Pending External Party status"
  }

  dimension: total_hours_as_hrx_to_execute {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_HRX_TO_EXECUTE",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in HRX To Execute status"
  }

  dimension: total_hours_as_escalated {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_ESCALATED",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in Escalated status"
  }

  dimension: total_hours_as_approval_required {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_APPROVAL_REQUIRED",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in Approval Required status"
  }

  dimension: total_hours_as_resolved_on_branch {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_RESOLVED_ON_BRANCH",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in Resolved on Branch status"
  }

  dimension: total_hours_as_resolved {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_RESOLVED",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in Resolved status"
  }

  dimension: total_hours_as_qa_blocked {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_QA_BLOCKED",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in QA Blocked status"
  }

  dimension: total_hours_as_not_started {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_NOT_STARTED",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in Not Started status"
  }

  dimension: total_hours_as_in_discovery {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_IN_DISCOVERY",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in In Discovery status"
  }

  dimension: total_hours_as_in_design {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_IN_DESIGN",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in In Design status"
  }

  dimension: total_hours_as_parked {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_PARKED",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in Parked status"
  }

  dimension: total_hours_as_archive {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_ARCHIVE",0) ;;
    value_format_name: duration_hours
    description: "Hours a ticket was in Archive status"
  }


  # Business hours (weekends excluded)

  dimension: total_business_hours_as_awaiting_feedback {
    type: number
    group_label: "Time on status - business hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_AWAITING_FEEDBACK",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Awaiting Feedback status"
  }

  dimension: total_business_hours_as_backlog {
    type: number
    group_label: "Time on status - business hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_BACKLOG",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Backlog status"
  }

  dimension: total_business_hours_as_new {
    type: number
    group_label: "Time on status - business hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_NEW",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in New status"
  }

  dimension: total_business_hours_as_in_progress {
    type: number
    group_label: "Time on status - business hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_IN_PROGRESS",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in In Progress status"
  }

  dimension: total_business_hours_as_onhold {
    type: number
    group_label: "Time on status - business hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_ONHOLD",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in On Hold status"
  }

  dimension: total_business_hours_as_open {
    type: number
    group_label: "Time on status - business hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_OPEN",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Open status"
  }

  dimension: total_business_hours_as_pending_external {
    type: number
    group_label: "Time on status - business hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_PENDING_EXTERNAL",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Pending External status"
  }

  dimension: total_business_hours_as_pending_internal {
    type: number
    group_label: "Time on status - business hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_PENDING_INTERNAL",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Pending Internal status"
  }

  dimension: total_business_hours_as_reopened {
    type: number
    group_label: "Time on status - business hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_REOPENED",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Reopened status"
  }

  dimension: total_business_hours_until_solved {
    label: "Total hs since created until solved (Excludes the time spent in inbetween Solved) "
    type: number
    group_label: "Time on status - business hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_UNTIL_FINAL_SOLVED_WITHOUT_INBETWEEN_TEMPORARY_SOLVED",0) ;;
    value_format_name: duration_hours
    description: "Business Hours since created until solved (Excludes the time spent in inbetween Solved)"
  }

  dimension: total_business_hours_as_priority_triage {
    type: number
    group_label: "Time on status - business hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_PRIORITY_TRIAGE",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Priority Triage status"
  }

  dimension: total_business_hours_as_selected_for_dev {
    type: number
    group_label: "Time on status - business hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_SELECTED_FOR_DEV",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Selected for Dev status"
  }

  dimension: total_business_hours_as_ready_for_dev {
    type: number
    group_label: "Time on status - business hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_READY_FOR_DEV",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Ready for Dev status"
  }

  dimension: total_business_hours_as_pending {
    type: number
    group_label: "Time on status - business hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_PENDING",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Pending status"
  }

  dimension: total_business_hours_as_pending_call {
    type: number
    group_label: "Time on status - business hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_PENDING_CALL",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Pending Call status"
  }

  dimension: total_business_hours_as_pending_requestor {
    type: number
    group_label: "Time on status - business hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_PENDING_REQUESTOR",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Pending Requestor status"
  }

  dimension: total_business_hours_as_in_review {
    type: number
    group_label: "Time on status - business hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_IN_REVIEW",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in In Review status"
  }

  dimension: total_business_hours_as_pending_merge {
    type: number
    group_label: "Time on status - business hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_PENDING_MERGE",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Pending Merge status"
  }

  dimension: total_business_hours_as_ready_to_deploy {
    type: number
    group_label: "Time on status - business hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_READY_TO_DEPLOY",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Ready to Deploy status"
  }

  dimension: total_business_hours_as_in_testing {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_IN_TESTING",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in in testing status"
  }

  dimension: total_business_hours_as_blocked {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_BLOCKED",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in blocked status"
  }

  dimension: total_business_hours_as_pending_customer {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_PENDING_CUSTOMER",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Pending Customer status"
  }

  dimension: total_business_hours_as_pending_external_party {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_PENDING_EXTERNAL_PARTY",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Pending External Party status"
  }

  dimension: total_business_hours_as_hrx_to_execute {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_HRX_TO_EXECUTE",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in HRX To Execute status"
  }

  dimension: total_business_hours_as_escalated {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_ESCALATED",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Escalated status"
  }

  dimension: total_business_hours_as_approval_required {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_APPROVAL_REQUIRED",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Approval Required status"
  }

  dimension: total_business_hours_as_resolved_on_branch {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_RESOLVED_ON_BRANCH",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Resolved on Branch status"
  }

  dimension: total_business_hours_as_resolved {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_RESOLVED",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Resolved status"
  }

  dimension: total_business_hours_as_qa_blocked {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_QA_BLOCKED",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in QA Blocked status"
  }

  dimension: total_business_hours_as_not_started {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_NOT_STARTED",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Not Started status"
  }

  dimension: total_business_hours_as_in_discovery {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_IN_DISCOVERY",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in In Discovery status"
  }

  dimension: total_business_hours_as_in_design {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_IN_DESIGN",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in In Design status"
  }

  dimension: total_business_hours_as_parked {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_PARKED",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Parked status"
  }

  dimension: total_business_hours_as_archive {
    type: number
    group_label: "Time on status - hours"
    sql: coalesce(${TABLE}."TOTAL_BUSINESS_HOURS_AS_ARCHIVE",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Archive status"
  }

  ############Duration in hours (including weekends) only after the issue is added to a sprint

  dimension: total_hours_as_new_in_sprint {
    type: number
    group_label: "Time on status in sprint - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_NEW_IN_SPRINT",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in New only counting after the ticket was added to a sprint"
  }

  dimension: total_hours_as_backlog_in_sprint {
    type: number
    group_label: "Time on status in sprint - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_BACKLOG_IN_SPRINT",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Backlog only counting after the ticket was added to a sprint"
  }

  dimension: total_hours_as_blocked_in_sprint {
    type: number
    group_label: "Time on status in sprint - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_BLOCKED_IN_SPRINT",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Blocked only counting after the ticket was added to a sprint"
  }

  dimension: total_hours_as_in_progress_in_sprint {
    type: number
    group_label: "Time on status in sprint - hours"
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_IN_PROGRESS_IN_SPRINT",0) ;;
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Blocked only counting after the ticket was added to a sprint"
  }

  ############  Count DIMENSIONS   ##################

  dimension: total_times_as_new {
    type: number
    group_label: "Times on 'new' status"
    sql: coalesce(${TABLE}."TOTAL_TIMES_AS_NEW",0) ;;
    description: "Times a ticket was in 'New' status"
  }

  dimension: total_times_as_in_progress {
    type: number
    group_label: "Times on 'in progress' status"
    sql: coalesce(${TABLE}."TOTAL_TIMES_AS_IN_PROGRESS",0) ;;
    description: "Times a ticket was in 'in progress' status"
  }

  dimension: total_times_as_pending_requestor {
    type: number
    group_label: "Times on 'Pending Requestor' status"
    sql: coalesce(${TABLE}."TOTAL_TIMES_AS_PENDING_REQUESTOR",0) ;;
    description: "Times a ticket was in 'Pending Requestor' status"
  }

  dimension: total_times_as_pending_customer {
    type: number
    group_label: "Times on 'Pending Customer' status"
    sql: coalesce(${TABLE}."TOTAL_TIMES_AS_PENDING_CUSTOMER",0) ;;
    description: "Times a ticket was in 'Pending Customer' status"
  }

############  CUSTOM DIMENSIONS   ##################

  dimension: total_hours_processing_by_ex {
    type: number
    group_label: "HRX dimensions"
    sql:  ${total_hours_as_backlog} + ${total_hours_as_in_progress} + ${total_hours_as_open} + ${total_hours_as_reopened} ;;
    value_format_name: duration_hours
    description: "Dimension created for EX purposes (EX Performance dashboard). Hours to resolve considering only actionable EX status."
  }

  dimension: total_hours_processing_by_non_ex {
    type: number
    group_label: "HRX dimensions"
    sql: ${total_hours_as_awaiting_feedback} + ${total_hours_as_onhold} + ${total_hours_as_pending_external} + ${total_hours_as_pending_internal} ;;
    value_format_name: duration_hours
    description: "Dimension created for EX purposes (EX Performance dashboard). Hours to resolve excluding non actionable EX status."
  }

  dimension: total_business_hours_processing_by_ex {
    type: number
    group_label: "HRX dimensions"
    sql:  ${total_business_hours_as_backlog} + ${total_business_hours_as_in_progress} + ${total_business_hours_as_open} + ${total_business_hours_as_reopened} ;;
    value_format_name: duration_hours
    description: "Dimension created for EX purposes (EX Performance dashboard). Business Hours to resolve considering only actionable EX status."
  }

  dimension: total_business_hours_processing_by_non_ex {
    type: number
    group_label: "HRX dimensions"
    sql: ${total_business_hours_as_awaiting_feedback} + ${total_business_hours_as_onhold} + ${total_business_hours_as_pending_external} + ${total_business_hours_as_pending_internal} ;;
    value_format_name: duration_hours
    description: "Dimension created for EX purposes (EX Performance dashboard). Business Hours to resolve excluding non actionable EX status."
  }

  dimension: hours_to_resolve_from_new {
    type: number
    label: "Hours to resolve from reopened"
    value_format_name: duration_hours
    sql: datediff('minute', ${fact_jira_issues.created_day_time}, ${fact_jira_issues.resolution_day_raw}) / 60;;
    description: "Dimension created for EX purposes (EX Performance dashboard). Hours to resolve excluding Reopened status."
  }

  dimension: hours_to_resolve_from_new_excl_onhold {
    type: number
    label: "Hours to resolve excluding onhold"
    value_format_name: duration_hours
    sql: datediff('minute', ${fact_jira_issues.created_day_time}, ${fact_jira_issues.resolution_day_raw}) / 60 - ${total_hours_as_onhold} ;;
    description: "Dimension created for EX purposes (EX Performance dashboard). Hours to resolve excluding Onhold status."
  }

  dimension: is_general_duration_sla_breached {
    type: yesno
    group_label: "HRX dimensions"
    label: "Is general duration SLA breached (5d)?"
    sql: ${hours_to_resolve_from_new} > 5 * 24 ;;
    description: "Dimension created for EX purposes (EX Performance dashboard). Flag indicates which issues breached resolution SLA (5d)."
  }

  dimension: is_ex_duration_sla_breached {
    type: yesno
    group_label: "HRX dimensions"
    label: "Is HRX duration SLA breached (48h)?"
    sql: ${total_hours_processing_by_ex} > 48 ;;
    description: "Dimension created for EX purposes (EX Performance dashboard). Flag indicates which issues breached EX processing time SLA (48h)."
  }

  dimension: is_ex_duration_sla_breached_weekends_excluded {
    type: yesno
    group_label: "HRX dimensions"
    label: "Is HRX duration SLA breached (48h) - weekends excluded?"
    sql: ${total_business_hours_processing_by_ex} > 48 ;;
    description: "Dimension created for HRX purposes (HRX Daily Tasks). Flag indicates which issues breached HRX processing time SLA (48h) - excluding weekends."
  }

  dimension: hs_to_resolution_minus_pending_customer {
    label: "TPT - hours to resuluion minus pending customer"
    type: number
    sql: coalesce(${fact_jira_issues.hs_to_resolution}, 0) - coalesce(${total_hours_as_pending_customer}, 0);;
    description: "Indicates the number of hours from ticket creation to resolution minus time spent on pending customer status"
  }

  dimension: hs_to_resolution_mobility_team {
    label: "Hours to resolution for the Mobility Team"
    type: number
    sql: coalesce(${total_hours_as_new_in_sprint}, 0) + coalesce(${total_hours_as_backlog_in_sprint}, 0) + coalesce(${total_hours_as_blocked_in_sprint}, 0) + coalesce(${total_hours_as_in_progress_in_sprint}, 0);;
    description: "Indicates the number of hours from ticket creation until the ticket is on resolved on branch or further status, this is how mobility team tracks completion"
  }


  #####################################
  #             MEASURES              #
  #####################################
  measure: count_general_duration_sla_breached {
    type: count_distinct
    group_label: "HRX measures"
    label: "Count issues with general SLA breached (5d)"
    sql: case when ${is_general_duration_sla_breached} = 'Yes' then ${issue_id} end ;;
    drill_fields: [details*]
    description: "Measure created for EX purposes (EX Performance dashboard). Count issues with general SLA breached (5d)."
  }

  measure: count_ex_duration_sla_breached {
    type: count_distinct
    group_label: "HRX measures"
    label: "Count issues with EX processing time SLA breached (48h)"
    sql: case when ${is_ex_duration_sla_breached} = 'Yes' then ${issue_id} end ;;
    drill_fields: [details*]
    description: "Measure created for EX purposes (EX Performance dashboard). Count issues with EX processing time SLA breached (48h)."
  }

  measure: count {
    type: count_distinct
    sql: ${issue_id} ;;
    drill_fields: [details*]
    link: {label: "HRX Daily Tasks - detailed list"  url: "{{ HRX_daily_tasks._link }}&sorts=jira_status_duration.total_business_hours_processing_by_ex+desc"}
  }

  measure: pct_general_duration_sla_breached {
    type: number
    group_label: "HRX measures"
    label: "% issues with general SLA breached (5d)"
    sql: ${count_general_duration_sla_breached} / ${count} ;;
    drill_fields: [details*]
    value_format: "0.0%"
    description: "Measure created for EX purposes (EX Performance dashboard). Percentage of issues with general SLA breached (5d)."
  }

  measure: pct_ex_duration_sla_breached {
    type: number
    group_label: "HRX measures"
    label: "% issues with EX processing time SLA breached (48h)"
    sql: ${count_ex_duration_sla_breached} / ${count} ;;
    drill_fields: [details*]
    value_format: "0.0%"
    description: "Measure created for EX purposes (EX Performance dashboard). Percentage of issues with EX processing time SLA breached (48h)."
  }

  measure: avg_total_hours_as_awaiting_feedback {
    type: average
    sql: ${total_hours_as_awaiting_feedback} ;;
    description: "Average hours on status Awaiting Feedback"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_backlog {
    type: average
    sql: ${total_hours_as_backlog} ;;
    description: "Average hours on status Backlog"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_new {
    type: average
    sql: ${total_hours_as_new} ;;
    description: "Average hours on status New"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_in_progress {
    type: average
    sql: ${total_hours_as_in_progress} ;;
    description: "Average hours on status In Progress"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_onhold {
    type: average
    sql: ${total_hours_as_onhold} ;;
    description: "Average hours on status Onhold"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_open {
    type: average
    sql: ${total_hours_as_open} ;;
    description: "Average hours on status Open"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_pending_external {
    type: average
    sql: ${total_hours_as_pending_external} ;;
    description: "Average hours on status Pending External"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_pending_internal {
    type: average
    sql: ${total_hours_as_pending_internal} ;;
    description: "Average hours on status Pending Internal"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_reopened {
    type: average
    sql: ${total_hours_as_reopened} ;;
    description: "Average hours on status Reopened"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_until_solved {
    type: average
    sql: ${total_hours_until_solved} ;;
    description: "Average hours on statuses that are actionable(not Solved)"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: median_total_hours_until_solved {
    type: number
    sql: median(${total_hours_until_solved}) ;;
    description: "Median hours on statuses that are actionable(not Solved)"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_priority_triage {
    type: average
    sql: ${total_hours_as_priority_triage} ;;
    description: "Average hours on status Priority Triage"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: median_total_hours_as_priority_triage {
    type: number
    sql: median(${total_hours_as_priority_triage}) ;;
    description: "Median hours on status Priority Triage (first touch CXSD)"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_selected_for_dev {
    type: average
    sql: ${total_hours_as_selected_for_dev} ;;
    description: "Average hours on status Selected for Development"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_ready_for_dev {
    type: average
    sql: ${total_hours_as_ready_for_dev} ;;
    description: "Average hours on status Ready for Development"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_pending {
    type: average
    sql: ${total_hours_as_pending} ;;
    description: "Average hours on status Pending"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_pending_call {
    type: average
    sql: ${total_hours_as_pending_call} ;;
    description: "Average hours on status Pending Call"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_pending_requestor {
    type: average
    sql: ${total_hours_as_pending_requestor} ;;
    description: "Average hours on status Pending Requestor"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  ########## CUSTOM MEASURES ##############

  measure: avg_total_hours_processing_by_ex {
    type: average
    group_label: "HRX measures"
    sql: ${total_hours_processing_by_ex} ;;
    description: "Average hours on statuses that are actionable by EX"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: median_total_hours_processing_by_ex {
    type: number
    group_label: "HRX measures"
    sql: median(${total_hours_processing_by_ex}) ;;
    description: "Median hours on statuses that are actionable by EX"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_business_hours_processing_by_ex {
    type: average
    group_label: "HRX measures"
    sql: ${total_business_hours_processing_by_ex} ;;
    description: "Average business hours on statuses that are actionable by EX"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: median_total_business_hours_processing_by_ex {
    type: number
    group_label: "HRX measures"
    sql: median(${total_business_hours_processing_by_ex}) ;;
    description: "Median business hours on statuses that are actionable by EX"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_processing_by_non_ex {
    type: average
    sql: ${total_hours_processing_by_non_ex} ;;
    description: "Average hours on statuses that are not actionable by EX"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_hours_to_resolve_from_new_excl_onhold {
    type: average
    label: "Avg hours to resolve - onhold status excluded"
    sql: ${hours_to_resolve_from_new_excl_onhold};;
    description: "Average hours to solve the ticket excluding time spent in On Hold Status"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: median_total_hours_to_resolve_from_new {
    type: number
    sql: median(${hours_to_resolve_from_new}) ;;
    description: "Median hours to solve the ticket"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_hs_to_resolution_minus_pending_customer {
    label: "TPT - AVG hours to resuluion minus pending customer"
    type: average
    precision: 2
    value_format: "0.00"
    sql: ${hs_to_resolution_minus_pending_customer} ;;
    description: "Average hours to Resolution do not counting the time the ticket spent in Pending Customer status"
    drill_fields: [details*]
  }

  measure: median_hs_to_resolution_minus_pending_customer {
    label: "TPT - median hours to resolution minus pending customer"
    type: number
    value_format: "0.00"
    sql: median(${hs_to_resolution_minus_pending_customer}) ;;
    description: "Median hours to Resolution do not counting the time the ticket spent in Pending Customer status"
    drill_fields: [details*]
  }

  measure: average_hs_to_resolution_mobility_team {
    label: "Average hours to resolution Mobility Team"
    type: number
    value_format: "0.00"
    sql: avg(${hs_to_resolution_mobility_team}) ;;
    description: "Avg number of hours from ticket creation until the ticket is on resolved on branch or further status, this is how mobility team tracks completion"
    drill_fields: [details*]
  }

  measure: total_hs_to_resolution_mobility_team {
    label: "Average hours to resolution Mobility Team"
    type: number
    value_format: "0.00"
    sql: sum(${hs_to_resolution_mobility_team}) ;;
    description: "total number of hours from ticket creation until the ticket is on resolved on branch or further status, this is how mobility team tracks completion"
    drill_fields: [details*]
  }


##########################################################
#     DUMMY MEASURES - FOR DIFFERENT DRILL DOWN SETS     #
##########################################################


  measure: HRX_daily_tasks {
    drill_fields: [hrx_daily_tasks_details*]
    hidden:yes
    sql: 1=1 ;;
  }

  #####################################
  #             SETS                  #
  #####################################

  set: details {
    fields: [issue_id,
      fact_jira_issues.issue_key,
      fact_jira_issues.jira_issue_link,
      fact_jira_issues.sla_start_timer_raw,
      fact_jira_issues.resolution_day_raw,
      fact_jira_issues.sla_start_timer_raw,
      hours_to_resolve_from_new,
      hours_to_resolve_from_new_excl_onhold,
      total_hours_processing_by_ex,
      total_hours_as_open,
      total_hours_as_reopened,
      total_hours_as_backlog,
      total_hours_as_in_progress,
      total_hours_as_pending_external,
      total_hours_as_pending_internal,
      total_hours_as_awaiting_feedback,
      total_hours_as_onhold]
  }

  set: hrx_daily_tasks_details {
    fields: [
      fact_jira_issues.issue_key,
      fact_jira_issues.jira_issue_link,
      fact_jira_issues.assignee,
      fact_jira_issues.standardised_employment_country,
      fact_jira_issues.issue_type,
      fact_jira_issues.sla_start_timer_raw,
      fact_jira_issues.resolution_day_raw,
      fact_jira_issues.sla_start_timer_raw,
      fact_jira_issues.days_since_last_update,
      fact_jira_issues.number_of_comments,
      total_hours_processing_by_ex,
      total_business_hours_processing_by_ex
      ]
  }

}