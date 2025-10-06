view: dim_jira_status_duration {
  sql_table_name:
    -- if dev -- dev_analytics.jira.dim_jira_status_duration
    -- if prod -- analytics.jira.dim_jira_status_duration
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:11/30/23;;
## Updated date:11/30/23;;
## Description:' The "Dim Jira Status Duration " table calculates the hours & number of times a ticket spent in each status. Its primary function is to facilitate the easy display of durations for a JIRA issue in a specific status. This includes providing insights into the average or median time an issue remained in a particular status.';;

#}



##################
#---DIMENSIONS---#
##################

#{

  dimension: issue_id {
    type: number
    primary_key: yes
    hidden: yes
    sql: ${TABLE}.issue_id ;;
    description: "Is the Database Unique Identifier for each JIRA Issue."
  }

  dimension: total_hours_as_new {
    type: number
    sql: ${TABLE}.total_hours_as_new ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in New Status"
  }

  dimension: total_hours_as_backlog {
    type: number
    sql: ${TABLE}.total_hours_as_backlog ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Backlog Status"
  }

  dimension: total_hours_as_blocked {
    type: number
    sql: ${TABLE}.total_hours_as_blocked ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Blocked Status"
  }

  dimension: total_hours_as_in_progress {
    type: number
    sql: ${TABLE}.total_hours_as_in_progress ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in In Progress Status"
  }

  dimension: total_hours_as_pending_external {
    type: number
    sql: ${TABLE}.total_hours_as_pending_external ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Pending External Status"
  }

  dimension: total_hours_as_awaiting_feedback {
    type: number
    sql: ${TABLE}.total_hours_as_awaiting_feedback ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Awaiting Feedback Status"
  }

  dimension: total_hours_as_pending_internal {
    type: number
    sql: ${TABLE}.total_hours_as_pending_internal ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Pending Internal Status"
  }

  dimension: total_hours_as_onhold {
    type: number
    sql: ${TABLE}.total_hours_as_onhold ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in On Hold Status"
  }

  dimension: total_hours_as_open {
    type: number
    sql: ${TABLE}.total_hours_as_open ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Open Status"
  }

  dimension: total_hours_as_reopened {
    type: number
    sql: ${TABLE}.total_hours_as_reopened ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Reopened Status"
  }

  dimension: total_hours_as_priority_triage {
    type: number
    sql: ${TABLE}.total_hours_as_priority_triage ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Priority Triage Status"
  }

  dimension: total_hours_as_selected_for_development {
    type: number
    sql: ${TABLE}.total_hours_as_selected_for_development ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Selected for Dev Status"
  }

  dimension: total_hours_as_ready_for_development {
    type: number
    sql: ${TABLE}.total_hours_as_ready_for_development ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Ready for Dev Status"
  }

  dimension: total_hours_as_pending {
    type: number
    sql: ${TABLE}.total_hours_as_pending ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Pending Status"
  }

  dimension: total_hours_as_pending_call {
    type: number
    sql: ${TABLE}.total_hours_as_pending_call ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Pending Call Status "
  }

  dimension: total_hours_as_pending_requestor {
    type: number
    sql: ${TABLE}.total_hours_as_pending_requestor ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Pending Requestor Status"
  }

  dimension: total_hours_until_final_solved_without_inbetween_temporary_solved {
    label: "Total hs since created until solved (Excludes the time spent in inbetween Solved) "
    type: number
    sql: ${TABLE}.total_hours_until_final_solved_without_inbetween_temporary_solved ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Total hs since created until solved (Excludes the time spent in inbetween Solved)"
  }

  dimension: total_hours_as_in_review {
    type: number
    sql: ${TABLE}.total_hours_as_in_review ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in In Review Status"
  }

  dimension: total_hours_as_in_testing {
    type: number
    sql: ${TABLE}.total_hours_as_in_testing ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Testing  Status "
  }

  dimension: total_hours_as_pending_merge {
    type: number
    sql: ${TABLE}.total_hours_as_pending_merge ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Pending Merge Status"
  }

  dimension: total_hours_as_ready_to_deploy {
    type: number
    sql: ${TABLE}.total_hours_as_ready_to_deploy ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Ready to Deploy Status "
  }

  dimension: total_hours_as_pending_customer {
    type: number
    sql: ${TABLE}.total_hours_as_pending_customer ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Pending Customer Status"
  }

  dimension: total_hours_as_pending_external_party {
    type: number
    sql: ${TABLE}.total_hours_as_pending_external_party ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Pending External Party Status"
  }

  dimension: total_hours_as_hrx_to_execute {
    type: number
    sql: ${TABLE}.total_hours_as_hrx_to_execute ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in HRX to Execute Status"
  }

  dimension: total_hours_as_escalated {
    type: number
    sql: ${TABLE}.total_hours_as_escalated ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Escalated Status"
  }

  dimension: total_hours_as_approval_required {
    type: number
    sql: ${TABLE}.total_hours_as_approval_required ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Approval Required Status"
  }

  dimension: total_hours_as_resolved_on_branch {
    type: number
    sql: ${TABLE}.total_hours_as_resolved_on_branch ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Resolved on Branch Status"
  }

  dimension: total_hours_as_resolved {
    type: number
    sql: ${TABLE}.total_hours_as_resolved ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Resolved Status"
  }

  dimension: total_hours_as_qa_blocked {
    type: number
    sql: ${TABLE}.total_hours_as_qa_blocked ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in QA Blocked Status"
  }

  dimension: total_hours_as_not_started {
    type: number
    sql: ${TABLE}.total_hours_as_not_started ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Not Started Status"
  }

  dimension: total_hours_as_in_discovery {
    type: number
    sql: ${TABLE}.total_hours_as_in_discovery ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in In Discovery Status"
  }

  dimension: total_hours_as_in_design {
    type: number
    sql: ${TABLE}.total_hours_as_in_design ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Design Status"
  }

  dimension: total_hours_as_parked {
    type: number
    sql: ${TABLE}.total_hours_as_parked ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Parked Status"
  }

  dimension: total_hours_as_archive {
    type: number
    sql: ${TABLE}.total_hours_as_archive ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Archive Status"
  }

  dimension: total_hours_as_clarification_needed {
    type: number
    sql: ${TABLE}.total_hours_as_clarification_needed ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Clarification Needed Status"
  }

  dimension: total_hours_as_doc_check_in_progress {
    type: number
    sql: ${TABLE}.total_hours_as_doc_check_in_progress ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Doc Check In Progress Status"
  }

  dimension: total_hours_as_sent_to_vensure {
    type: number
    sql: ${TABLE}.total_hours_as_sent_to_vensure ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Sent to Vensure Status"
  }

  dimension: total_hours_as_rebranding_in_progress {
    type: number
    sql: ${TABLE}.total_hours_as_rebranding_in_progress ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Rebranding In Progress Status"
  }

  dimension: total_hours_as_getting_more_info_from_reporter {
    type: number
    sql: ${TABLE}.total_hours_as_getting_more_info_from_reporter ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Getting More info from Reporter Status"
  }

  dimension: total_hours_as_upload_in_progress {
    type: number
    sql: ${TABLE}.total_hours_as_upload_in_progress ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Upload in Progress"
  }

  dimension: total_hours_as_pending_another_team {
    type: number
    sql: ${TABLE}.total_hours_as_pending_another_team ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Pending Another Team"
  }

  dimension: total_hours_as_legal_review {
    type: number
    sql: ${TABLE}.total_hours_as_legal_review ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Legal Review"
  }

  dimension: total_hours_as_pending_entity_setup {
    type: number
    sql: ${TABLE}.total_hours_as_pending_entity_setup ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Pending Entity Setup"
  }

  dimension: total_hours_as_pending_future_pricing_update {
    type: number
    sql: ${TABLE}.total_hours_as_pending_future_pricing_update ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Pending Future Pricing Update"
  }

  dimension: total_hours_as_rfp_team_to_execute {
    type: number
    sql: ${TABLE}.total_hours_as_rfp_team_to_execute ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in RFP Team to Execute"
  }

  dimension: total_hours_as_any_pending_status {
    type: number
    sql: ${TABLE}.total_hours_as_any_pending_status ;;
    group_label: "Time on status - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in any 'Pending' status."
  }

  dimension: total_seconds_as_pending_requestor {
    hidden: yes
    type: number
    sql: ${TABLE}.total_seconds_as_pending_requestor ;;
    group_label: "Time on status - seconds"
    description: "Seconds a ticket was in 'Pending Requestor' status."
  }

  dimension: total_seconds_as_pending_customer {
    hidden: yes
    type: number
    sql: ${TABLE}.total_seconds_as_pending_customer ;;
    group_label: "Time on status - seconds"
    description: "Seconds a ticket was in 'Pending Customer' status."
  }

  dimension: total_seconds_as_pending_another_team {
    hidden: yes
    type: number
    sql: ${TABLE}.total_seconds_as_pending_another_team ;;
    group_label: "Time on status - seconds"
    description: "Seconds a ticket was in 'Pending Another Team' status."
  }

  dimension: total_seconds_as_legal_review {
    hidden: yes
    type: number
    sql: ${TABLE}.total_seconds_as_legal_review ;;
    group_label: "Time on status - seconds"
    description: "Seconds a ticket was in 'Legal Review' status."
  }

  dimension: total_seconds_as_pending_entity_setup {
    hidden: yes
    type: number
    sql: ${TABLE}.total_seconds_as_pending_entity_setup ;;
    group_label: "Time on status - seconds"
    description: "Seconds a ticket was in 'Pending Entity Setup' status."
  }

  dimension: total_seconds_as_pending_future_pricing_update {
    hidden: yes
    type: number
    sql: ${TABLE}.total_seconds_as_pending_future_pricing_update ;;
    group_label: "Time on status - seconds"
    description: "Seconds a ticket was in 'Pending Future Pricing Update' status."
  }



  ####Business Hs ######

  dimension: total_business_hours_as_new {
    type: number
    sql: ${TABLE}.total_business_hours_as_new ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in New Status"
  }

  dimension: total_business_hours_as_backlog {
    type: number
    sql: ${TABLE}.total_business_hours_as_backlog ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Backlog Status"
  }

  dimension: total_business_hours_as_blocked {
    type: number
    sql: ${TABLE}.total_business_hours_as_blocked ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Blocked Status"
  }

  dimension: total_business_hours_as_in_progress {
    type: number
    sql: ${TABLE}.total_business_hours_as_in_progress ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in In Progress Status"
  }

  dimension: total_business_hours_as_pending_external {
    type: number
    sql: ${TABLE}.total_business_hours_as_pending_external ;;
    description: "Business Hours a ticket was in Pending External Status"
  }

  dimension: total_business_hours_as_awaiting_feedback {
    type: number
    sql: ${TABLE}.total_business_hours_as_awaiting_feedback ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Awaiting Feedback Status"
  }

  dimension: total_business_hours_as_pending_internal {
    type: number
    sql: ${TABLE}.total_business_hours_as_pending_internal ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Pending Internal Status"
  }

  dimension: total_business_hours_as_onhold {
    type: number
    sql: ${TABLE}.total_business_hours_as_onhold ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in On Hold Status"
  }

  dimension: total_business_hours_as_open {
    type: number
    sql: ${TABLE}.total_business_hours_as_open ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Open Status"
  }

  dimension: total_business_hours_as_reopened {
    type: number
    sql: ${TABLE}.total_business_hours_as_reopened ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Reopened Status"
  }

  dimension: total_business_hours_as_priority_triage {
    type: number
    sql: ${TABLE}.total_business_hours_as_priority_triage ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Priority Triage Status"
  }

  dimension: total_business_hours_as_selected_for_development {
    type: number
    sql: ${TABLE}.total_business_hours_as_selected_for_development ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Selected for Dev Status"
  }

  dimension: total_business_hours_as_ready_for_development {
    type: number
    sql: ${TABLE}.total_business_hours_as_ready_for_development ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Ready for Dev Status"
  }

  dimension: total_business_hours_as_pending {
    type: number
    sql: ${TABLE}.total_business_hours_as_pending ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Pending Status"
  }

  dimension: total_business_hours_as_pending_call {
    type: number
    sql: ${TABLE}.total_business_hours_as_pending_call ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Pending Call Status"
  }

  dimension: total_business_hours_as_pending_requestor {
    type: number
    sql: ${TABLE}.total_business_hours_as_pending_requestor ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Pending Requestor Status"
  }

  dimension: total_business_hours_until_final_solved_without_inbetween_temporary_solved {
    type: number
    sql: ${TABLE}.total_business_hours_until_final_solved_without_inbetween_temporary_solved ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours until a ticket was in Final Solved Status"
  }

  dimension: total_business_hours_as_in_review {
    type: number
    sql: ${TABLE}.total_business_hours_as_in_review ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in In Review  Status"
  }

  dimension: total_business_hours_as_in_testing {
    type: number
    sql: ${TABLE}.total_business_hours_as_in_testing ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Testing Status"
  }

  dimension: total_business_hours_as_pending_merge {
    type: number
    sql: ${TABLE}.total_business_hours_as_pending_merge ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Pending Merge Status"
  }

  dimension: total_business_hours_as_ready_to_deploy {
    type: number
    sql: ${TABLE}.total_business_hours_as_ready_to_deploy ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Ready to Deploy Status"
  }

  dimension: total_business_hours_as_pending_customer {
    type: number
    sql: ${TABLE}.total_business_hours_as_pending_customer ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Pending Customer Status"
  }

  dimension: total_business_hours_as_pending_external_party {
    type: number
    sql: ${TABLE}.total_business_hours_as_pending_external_party ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Pending External Party Status"
  }

  dimension: total_business_hours_as_hrx_to_execute {
    type: number
    sql: ${TABLE}.total_business_hours_as_hrx_to_execute ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in HRX to Execute Status"
  }

  dimension: total_business_hours_as_escalated {
    type: number
    sql: ${TABLE}.total_business_hours_as_escalated ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Escalated Status"
  }

  dimension: total_business_hours_as_approval_required {
    type: number
    sql: ${TABLE}.total_business_hours_as_approval_required ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Approval Required Status"
  }

  dimension: total_business_hours_as_resolved_on_branch {
    type: number
    sql: ${TABLE}.total_business_hours_as_resolved_on_branch ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Resolved on Branch Status"
  }

  dimension: total_business_hours_as_resolved {
    type: number
    sql: ${TABLE}.total_business_hours_as_resolved ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Resolved Status"
  }

  dimension: total_business_hours_as_qa_blocked {
    type: number
    sql: ${TABLE}.total_business_hours_as_qa_blocked ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in QA Blocked Status"
  }

  dimension: total_business_hours_as_not_started {
    type: number
    sql: ${TABLE}.total_business_hours_as_not_started ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Not Started Status"
  }

  dimension: total_business_hours_as_in_discovery {
    type: number
    sql: ${TABLE}.total_business_hours_as_in_discovery ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in In Discovery Status"
  }

  dimension: total_business_hours_as_in_design {
    type: number
    sql: ${TABLE}.total_business_hours_as_in_design ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Design Status  "
  }

  dimension: total_business_hours_as_parked {
    type: number
    sql: ${TABLE}.total_business_hours_as_parked ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Parked Status"
  }

  dimension: total_business_hours_as_archive {
    type: number
    sql: ${TABLE}.total_business_hours_as_archive ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Archived Status"
  }

  dimension: total_business_hours_as_clarification_needed {
    type: number
    sql: ${TABLE}.total_business_hours_as_clarification_needed ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Clarification Needed Status"
  }

  dimension: total_business_hours_as_doc_check_in_progress {
    type: number
    sql: ${TABLE}.total_business_hours_as_doc_check_in_progress ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Doc Check In Progress Status"
  }

  dimension: total_business_hours_as_sent_to_vensure {
    type: number
    sql: ${TABLE}.total_business_hours_as_sent_to_vensure ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Sent to Vensure Status"
  }

  dimension: total_business_hours_as_rebranding_in_progress {
    type: number
    sql: ${TABLE}.total_business_hours_as_rebranding_in_progress ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Rebranding In Progress Status"
  }

  dimension: total_business_hours_as_getting_more_info_from_reporter {
    type: number
    sql: ${TABLE}.total_business_hours_as_getting_more_info_from_reporter ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Getting more Info from Reporter Status"
  }

  dimension: total_business_hours_as_upload_in_progress {
    type: number
    sql: ${TABLE}.total_business_hours_as_upload_in_progress ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Upload in Progress"
  }

  dimension: total_business_hours_as_pending_another_team {
    type: number
    sql: ${TABLE}.total_business_hours_as_pending_another_team ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Pending Another Team"
  }

  dimension: total_business_hours_as_legal_review {
    type: number
    sql: ${TABLE}.total_business_hours_as_legal_review ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Legal Review"
  }

  dimension: total_business_hours_as_pending_entity_setup {
    type: number
    sql: ${TABLE}.total_business_hours_as_pending_entity_setup ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Pending Entity Setup"
  }

  dimension: total_business_hours_as_pending_future_pricing_update {
    type: number
    sql: ${TABLE}.total_business_hours_as_pending_future_pricing_update ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in Pending Future Pricing Update"
  }

  dimension: total_business_hours_as_rfp_team_to_execute {
    type: number
    sql: ${TABLE}.total_business_hours_as_rfp_team_to_execute ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in RFP Team to Execute"
  }

  dimension: total_business_hours_as_any_pending_status {
    type: number
    sql: ${TABLE}.total_business_hours_as_any_pending_status ;;
    group_label: "Time on status - business hours"
    value_format_name: duration_hours
    description: "Business Hours a ticket was in any 'Pending' status. This is currently any status with 'pending' in the name."
  }

  dimension: total_hours_as_new_in_sprint {
    type: number
    sql: ${TABLE}.total_hours_as_new_in_sprint ;;
    group_label: "Time on status in sprint - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in New status only after the issue is added to a sprint  "
  }

  dimension: total_hours_as_backlog_in_sprint {
    type: number
    sql: ${TABLE}.total_hours_as_backlog_in_sprint ;;
    group_label: "Time on status in sprint - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Backlog status only after the issue is added to a sprint"
  }

  dimension: total_hours_as_blocked_in_sprint {
    type: number
    sql: ${TABLE}.total_hours_as_blocked_in_sprint ;;
    group_label: "Time on status in sprint - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in Blocked status only after the issue is added to a sprint"
  }

  dimension: total_hours_as_in_progress_in_sprint {
    type: number
    sql: ${TABLE}.total_hours_as_in_progress_in_sprint ;;
    group_label: "Time on status in sprint - hours"
    value_format_name: duration_hours
    description: "Hours a ticket was in In Progress status only after the issue is added to a sprint"
  }

  ################################################
  ############  COUNT DIMENSIONS   ###############
  ################################################

  dimension: total_times_as_new {
    type: number
    sql: ${TABLE}.total_times_as_new ;;
    group_label: "Total Times in a Status"
    label: "Times on 'New' Status"
    description: "Total Times a ticket was in New status"
  }

  dimension: total_times_as_in_progress {
    type: number
    sql: ${TABLE}.total_times_as_in_progress ;;
    group_label: "Total Times in a Status"
    label: "Times on 'New' Status"
    description: "Total Times a ticket was in In Progress status"
  }

  dimension: total_times_as_pending_requestor {
    type: number
    sql: ${TABLE}.total_times_as_pending_requestor ;;
    group_label: "Total Times in a Status"
    label: "Times on 'New' Status"
    description: "Total Times a ticket was in Pending Requestor status "
  }

  dimension: total_times_as_pending_customer {
    type: number
    sql: ${TABLE}.total_times_as_pending_customer ;;
    group_label: "Total Times in a Status"
    label: "Times on 'New' Status"
    description: "Total Times a ticket was in Pending Customer status"
  }

  dimension: total_times_as_open {
    type: number
    sql: ${TABLE}.total_times_as_open ;;
    group_label: "Total Times in a Status"
    label: "Times on 'Open' Status"
    description: "Times a ticket was in 'Open' status"
  }

  dimension: total_times_as_reopened {
    type: number
    sql: ${TABLE}.total_times_as_reopened ;;
    group_label: "Total Times in a Status"
    label: "Times on 'Reopened' Status"
    description: "Total Times a ticket was in 'Reopened' status "
  }

  dimension: total_times_as_cancel {
    type: number
    sql: ${TABLE}.total_times_as_cancel ;;
    group_label: "Total Times in a Status"
    label: "Times on 'Cancel' Status"
    description: "Times a ticket was in 'Cancel' status"
  }

  dimension: total_times_as_clarification_needed {
    type: number
    sql: ${TABLE}.total_times_as_clarification_needed ;;
    group_label: "Total Times in a Status"
    label: "Times on 'Clarification Needed' Status"
    description: "Times a ticket was in 'Clarification Needed' status"
  }

  dimension: total_times_as_doc_check_in_progress {
    type: number
    sql: ${TABLE}.total_times_as_doc_check_in_progress ;;
    group_label: "Total Times in a Status"
    label: "Times on 'Doc Check In Progress' Status"
    description: "Times a ticket was in 'Doc Check In Progress' status"
  }

  dimension: total_times_as_sent_to_vensure {
    type: number
    sql: ${TABLE}.total_times_as_sent_to_vensure ;;
    group_label: "Total Times in a Status"
    label: "Times on 'Sent to Vensure' Status"
    description: "Times a ticket was in 'Sent to Vensure' status"
  }

  dimension: total_times_as_rebranding_in_progress {
    type: number
    sql: ${TABLE}.total_times_as_rebranding_in_progress ;;
    group_label: "Total Times in a Status"
    label: "Times on 'Rebranding In Progress' Status"
    description: "Times a ticket was in 'Rebranding In Progress' status"
  }

#}



}
