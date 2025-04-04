include: "../base/dim_jira_status_duration.view.lkml"
view: +dim_jira_status_duration {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:11/30/23;;
## Updated date:11/30/23;;

#}


#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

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
    sql: datediff('minute', ${fact_jira_issues.created_at_time}, ${fact_jira_issues.resolved_at_raw}) / 60;;
    description: "Dimension created for EX purposes (EX Performance dashboard). Hours to resolve excluding Reopened status."
  }

  dimension: hours_to_resolve_from_new_excl_onhold {
    type: number
    label: "Hours to resolve excluding onhold"
    value_format_name: duration_hours
    sql: datediff('minute', ${fact_jira_issues.created_at_time}, ${fact_jira_issues.resolved_at_raw}) / 60 - ${total_hours_as_onhold} ;;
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
    label: "TPT - hours to resolution minus pending customer"
    type: number
    sql: coalesce(${fact_jira_issues.hours_to_resolution}, 0) - coalesce(${total_hours_as_pending_customer}, 0);;
    description: "Indicates the number of hours from ticket creation to resolution minus time spent on pending customer status"
  }

  dimension: hs_to_resolution_minus_pending_customer_requestor_hrx_to_execute {
    label: "TPT - hours to resolution minus pending customer/pending requestor/hrx to execute"
    type: number
    sql: coalesce(${fact_jira_issues.hours_to_resolution}, 0) - coalesce(${total_hours_as_pending_customer}, 0)- coalesce(${total_hours_as_pending_requestor}, 0)- coalesce(${total_hours_as_hrx_to_execute}, 0);;
    description: "Indicates the number of hours from ticket creation to resolution minus time spent on the following statuses: pending customer, pending requestor & HRX to execute "
  }

  dimension: hs_to_resolution_mobility_team {
    label: "Hours to resolution for the Mobility Team"
    type: number
    sql: coalesce(${total_hours_as_new_in_sprint}, 0) + coalesce(${total_hours_as_backlog_in_sprint}, 0) + coalesce(${total_hours_as_blocked_in_sprint}, 0) + coalesce(${total_hours_as_in_progress_in_sprint}, 0);;
    description: "Indicates the number of hours from ticket creation until the ticket is on resolved on branch or further status, this is how mobility team tracks completion"
  }

  dimension: total_hours_as_pending_rohd {
    type: number
    sql: coalesce(${total_hours_as_any_pending_status},0) + coalesce(${total_hours_as_upload_in_progress},0) + coalesce(${total_hours_as_legal_review},0) ;;
    group_label: "ROHD"
    value_format_name: duration_hours
    description: "Hours a ticket was in a 'pending' status on ROHD board. This currently includes any tickets with 'pending' in the name, 'Upload - in progress' and 'Legal Review'"
  }

  dimension: total_hours_processing_rohd {
    label: "TPT - hours to resolution minus ROHD pending hours"
    group_label: "ROHD"
    type: number
    sql: ${fact_jira_issues.minutes_time_from_opened_to_resolved}/60 - ${total_hours_as_pending_rohd};;
    description: "Hours spent processing the ticket. Total resolution hours - pending hours."
    value_format_name: duration_hours
  }

#}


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


  ########   ######## AVERAGE HS ########   ########

  measure: avg_total_hours_as_awaiting_feedback {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_as_awaiting_feedback} ;;
    description: "Average hours on status Awaiting Feedback"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_backlog {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_as_backlog} ;;
    description: "Average hours on status Backlog"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_new {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_as_new} ;;
    description: "Average hours on status New"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_in_progress {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_as_in_progress} ;;
    description: "Average hours on status In Progress"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_onhold {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_as_onhold} ;;
    description: "Average hours on status Onhold"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_open {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_as_open} ;;
    description: "Average hours on status Open"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_pending_external {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_as_pending_external} ;;
    description: "Average hours on status Pending External"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_pending_external_party {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_as_pending_external_party} ;;
    description: "Average hours on status Pending External Party"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_pending_entity_setup {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_as_pending_entity_setup} ;;
    description: "Average hours on status Pending Entity Setup"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_pending_internal {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_as_pending_internal} ;;
    description: "Average hours on status Pending Internal"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_pending_another_team {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_as_pending_another_team} ;;
    description: "Average hours on status Pending Another Team"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_legal_review {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_as_legal_review} ;;
    description: "Average hours on status Legal Review"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_pending_future_pricing_update {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_business_hours_as_pending_future_pricing_update} ;;
    description: "Average hours on status Pending Future Pricing Update"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_reopened {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_as_reopened} ;;
    description: "Average hours on status Reopened"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_legal_review {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_as_legal_review} ;;
    description: "Average hours on status Legal Review"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_upload_in_progress {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_as_upload_in_progress} ;;
    description: "Average hours on status Upload in Progress"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_blocked {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_as_blocked} ;;
    description: "Average hours on status Blocked"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_priority_triage {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_as_priority_triage} ;;
    description: "Average hours on status Priority Triage"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_until_solved {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_until_final_solved_without_inbetween_temporary_solved} ;;
    description: "Average hours on statuses that are actionable(not Solved)"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_selected_for_development {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_as_selected_for_development} ;;
    description: "Average hours on status Selected for Development"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_ready_for_development {
    group_label: "Avg Hs on a Status"
    type: average
    sql: ${total_hours_as_ready_for_development} ;;
    description: "Average hours on status Ready for Development"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_pending {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_as_pending} ;;
    description: "Average hours on status Pending"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_pending_call {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_as_pending_call} ;;
    description: "Average hours on status Pending Call"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_pending_requestor {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_as_pending_requestor} ;;
    description: "Average hours on status Pending Requestor"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_pending_customer {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_as_pending_customer} ;;
    description: "Average hours on status Pending Customer"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_clarification_needed {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_as_clarification_needed} ;;
    description: "Average hours on status Clarification Needed"
    drill_fields: [gsc_details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_doc_check_in_progress {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_as_doc_check_in_progress} ;;
    description: "Average hours on status Doc Check in Progress"
    drill_fields: [gsc_details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_sent_to_vensure {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_as_sent_to_vensure} ;;
    description: "Average hours on status Sent to Vensure"
    drill_fields: [gsc_details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_rebranding_in_progress {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_as_rebranding_in_progress} ;;
    description: "Average hours on status Rebranding in Progress"
    drill_fields: [gsc_details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_getting_more_info_from_reporter {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_as_getting_more_info_from_reporter} ;;
    description: "Average hours on status Getting More Info from Reporter"
    drill_fields: [gsc_details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_parked {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_as_parked} ;;
    description: "Average hours on status Parked"
    drill_fields: [gsc_details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_processing_by_ex {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_processing_by_ex} ;;
    description: "Average hours on statuses that are actionable by EX"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_resolved_on_branch {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_as_resolved_on_branch} ;;
    description: "Average hours on status Resolved on Branch"
    drill_fields: [gsc_details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_pending_merge {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_as_pending_merge} ;;
    description: "Average hours on status Pending Merge"
    drill_fields: [gsc_details*]
    value_format_name: duration_hours
  }

  measure: avg_total_business_hours_processing_by_ex {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_business_hours_processing_by_ex} ;;
    description: "Average business hours on statuses that are actionable by EX"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_processing_by_non_ex {
    group_label: "Hs on a Status - Avg"
    type: average
    sql: ${total_hours_processing_by_non_ex} ;;
    description: "Average hours on statuses that are not actionable by EX"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_hours_to_resolve_from_new_excl_onhold {
    group_label: "Hs on a Status - Avg"
    label: "Avg hours to resolve - onhold status excluded"
    type: average
    sql: ${hours_to_resolve_from_new_excl_onhold};;
    description: "Average hours to solve the ticket excluding time spent in On Hold Status"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_hs_to_resolution_minus_pending_customer {
    group_label: "Hs on a Status - Avg"
    label: "TPT - Avg hours to resolution minus pending customer"
    type: average
    precision: 2
    value_format: "0.00"
    sql: ${hs_to_resolution_minus_pending_customer} ;;
    description: "Average hours to Resolution do not counting the time the ticket spent in Pending Customer status"
    drill_fields: [details*]
  }

  measure: avg_hs_to_resolution_minus_pending_customer_requestor_hrx_to_execute {
    group_label: "Hs on a Status - Avg"
    label: "TPT - Avg hours to resolution minus pending customer/pending requestor/hrx to execute"
    type: average
    precision: 2
    value_format: "0.00"
    sql: ${hs_to_resolution_minus_pending_customer_requestor_hrx_to_execute} ;;
    description: "Average hours to Resolution do not counting the time the ticket spent in the following status: Pending Customer, Pending Requestor & HRX to Execute"
    drill_fields: [details*]
  }

  measure: average_hs_to_resolution_mobility_team {
    group_label: "Hs on a Status - Avg"
    label: "Average hours to resolution Mobility Team"
    type: number
    value_format: "0.00"
    sql: avg(${hs_to_resolution_mobility_team}) ;;
    description: "Avg number of hours from ticket creation until the ticket is on resolved on branch or further status, this is how mobility team tracks completion"
    drill_fields: [details*]
  }

  measure: avg_total_processing_hours_rohd {
    type: average
    group_label: "Hs on a Status - Avg"
    label: "Average Processing Hours - ROHD"
    value_format_name: duration_hours
    sql: ${total_hours_processing_rohd} ;;
    description: "Average hours spent processing. Resolution hours minus hours in pending status for ROHD board."
    drill_fields: [details*]
  }

  measure: total_hs_to_resolution_mobility_team {
    group_label: "Hs on a Status - Avg"
    label: "Average hours to resolution Mobility Team"
    type: number
    value_format: "0.00"
    sql: sum(${hs_to_resolution_mobility_team}) ;;
    description: "total number of hours from ticket creation until the ticket is on resolved on branch or further status, this is how mobility team tracks completion"
    drill_fields: [details*]
  }


  ########  ########  MEDIANS  HS ########   ########

  measure: median_total_hours_processing_by_ex {
    group_label: "HRX measures"
    type: number
    sql: median(${total_hours_processing_by_ex}) ;;
    description: "Median hours on statuses that are actionable by EX"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: median_total_business_hours_processing_by_ex {
    group_label: "HRX measures"
    type: number
    sql: median(${total_business_hours_processing_by_ex}) ;;
    description: "Median business hours on statuses that are actionable by EX"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: median_total_hours_until_solved {
    group_label: "Hs on a Status - Median"
    type: number
    sql: median(${total_hours_until_final_solved_without_inbetween_temporary_solved}) ;;
    description: "Median hours on statuses that are actionable(not Solved)"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: median_total_hours_as_priority_triage {
    group_label: "Hs on a Status - Median"
    type: number
    sql: median(${total_hours_as_priority_triage}) ;;
    description: "Median hours on status Priority Triage (first touch CXSD)"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: median_total_hours_to_resolve_from_new {
    group_label: "Hs on a Status - Median"
    type: number
    sql: median(${hours_to_resolve_from_new}) ;;
    description: "Median hours to solve the ticket"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: median_total_hours_as_new {
    group_label: "Hs on a Status - Median"
    type: number
    sql: median(${total_hours_as_new}) ;;
    description: "Median hours on status New"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: median_total_hours_as_open {
    group_label: "Hs on a Status - Median"
    type: number
    sql: median(${total_hours_as_open}) ;;
    description: "Median hours on status Open"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: median_total_hours_as_reopened {
    group_label: "Hs on a Status - Median"
    type: number
    sql: median(${total_hours_as_reopened}) ;;
    description: "Median hours on status Reopened"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: median_total_hours_as_in_progress {
    group_label: "Hs on a Status - Median"
    type: number
    sql: median(${total_hours_as_in_progress}) ;;
    description: "Median hours on status In Progress"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: median_total_hours_as_blocked {
    group_label: "Hs on a Status - Median"
    type: number
    sql: median(${total_hours_as_blocked}) ;;
    description: "Median hours on status Blocked"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: median_total_hours_as_pending_requestor {
    group_label: "Hs on a Status - Median"
    type: number
    sql: median(${total_hours_as_pending_requestor}) ;;
    description: "Median hours on status Pending Requestor"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: median_total_hours_as_pending_customer {
    group_label: "Hs on a Status - Median"
    type: number
    sql: median(${total_hours_as_pending_customer}) ;;
    description: "Median hours on status Pending Customer"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: median_total_hours_as_pending_another_team {
    group_label: "Hs on a Status - Median"
    type: number
    sql: median(${total_hours_as_pending_another_team}) ;;
    description: "Median hours on status Pending Another Team"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: median_total_hours_as_legal_review {
    group_label: "Hs on a Status - Median"
    type: number
    sql: median(${total_hours_as_legal_review}) ;;
    description: "Median hours on status Legal Review"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: median_total_hours_as_pending_entity_setup {
    group_label: "Hs on a Status - Median"
    type: number
    sql: median(${total_hours_as_pending_entity_setup}) ;;
    description: "Median hours on status Pending Entity Setup"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: median_total_hours_as_pending_future_pricing_update {
    group_label: "Hs on a Status - Median"
    type: number
    sql: median(${total_hours_as_pending_future_pricing_update}) ;;
    description: "Median hours on status Pending Future Pricing Update"
    drill_fields: [details*]
    value_format_name: duration_hours
  }


  measure: median_total_hours_as_clarification_needed {
    group_label: "Hs on a Status - Median"
    type: number
    sql: median(${total_hours_as_clarification_needed}) ;;
    description: "Median hours on status Clarification Needed"
    drill_fields: [gsc_details*]
    value_format_name: duration_hours
  }

  measure: median_total_hours_as_doc_check_in_progress {
    group_label: "Hs on a Status - Median"
    type: number
    sql: median(${total_hours_as_doc_check_in_progress}) ;;
    description: "Median hours on status Doc Check in Progress"
    drill_fields: [gsc_details*]
    value_format_name: duration_hours
  }

  measure: median_total_hours_as_sent_to_vensure {
    group_label: "Hs on a Status - Median"
    type: number
    sql: median(${total_hours_as_sent_to_vensure}) ;;
    description: "Median hours on status Sent to Vensure"
    drill_fields: [gsc_details*]
    value_format_name: duration_hours
  }

  measure: median_total_hours_as_rebranding_in_progress {
    group_label: "Hs on a Status - Median"
    type: number
    sql: median(${total_hours_as_rebranding_in_progress}) ;;
    description: "Median hours on status Rebranding in Progress"
    drill_fields: [gsc_details*]
    value_format_name: duration_hours
  }

  measure: median_total_hours_as_getting_more_info_from_reporter {
    group_label: "Hs on a Status - Median"
    type: number
    sql: median(${total_hours_as_getting_more_info_from_reporter}) ;;
    description: "Median hours on status Getting more Info from Reporter"
    drill_fields: [gsc_details*]
    value_format_name: duration_hours
  }

  measure: median_total_hours_as_parked {
    group_label: "Hs on a Status - Median"
    type: number
    sql: median(${total_hours_as_parked}) ;;
    description: "Median hours on status Parked"
    drill_fields: [gsc_details*]
    value_format_name: duration_hours
  }

  measure: median_total_hours_as_resolved_on_branch {
    group_label: "Hs on a Status - Median"
    type: number
    sql: median(${total_hours_as_resolved_on_branch}) ;;
    description: "Median hours on status Resolved on Branch"
    drill_fields: [gsc_details*]
    value_format_name: duration_hours
  }

  measure: median_total_hours_as_pending_merge {
    group_label: "Hs on a Status - Median"
    type: number
    sql: median(${total_hours_as_pending_merge}) ;;
    description: "Median hours on status Pending Merge"
    drill_fields: [gsc_details*]
    value_format_name: duration_hours
  }

  measure: median_hs_to_resolution_minus_pending_customer {
    group_label: "Hs on a Status - Median"
    label: "TPT - median hours to resolution minus pending customer"
    type: number
    value_format: "0.00"
    sql: median(${hs_to_resolution_minus_pending_customer}) ;;
    description: "Median hours to Resolution do not counting the time the ticket spent in Pending Customer status"
    drill_fields: [details*]
  }

  measure: median_hs_to_resolution_minus_pending_customer_requestor_hrx_to_execute {
    group_label: "Hs on a Status - Median"
    label: "TPT - Median hours to resolution minus pending customer/pending requestor/hrx to execute"
    type: number
    value_format: "0.00"
    sql: median(${hs_to_resolution_minus_pending_customer_requestor_hrx_to_execute}) ;;
    description: "Median hours to Resolution do not counting the time the ticket spent in the following status: Pending Customer, Pending Requestor & HRX to Execute"
    drill_fields: [details*]
  }


  ### GSC Minutes #######

  measure: avg_total_time_as_pending_requestor {
    group_label: "Time on a Status - GSC"
    type: average
    sql: ${total_hours_as_pending_requestor}/86400.0 ;;
    value_format: "[hh]:mm:ss"
    description: "Average Hs, Minutes, Seconds on status Pending Requestor"
    drill_fields: [details*]
  }


  measure: avg_total_time_as_legal_review {
    group_label: "Time on a Status - GSC"
    type: average
    sql: ${total_hours_as_legal_review}/86400.0 ;;
    value_format: "[hh]:mm:ss"
    description: "Average Hs, Minutes, Seconds on status Legal Review"
    drill_fields: [details*]
  }

  measure: avg_total_time_as_pending_customer {
    group_label: "Time on a Status - GSC"
    type: average
    sql: ${total_hours_as_pending_customer} /86400.0 ;;
    value_format: "[hh]:mm:ss"
    description: "Average Hs, Minutes, Seconds on status Pending Customer"
    drill_fields: [details*]
  }

  measure: avg_total_time_as_pending_another_team {
    group_label: "Time on a Status - GSC"
    type: average
    sql: ${total_hours_as_pending_another_team}/86400.0 ;;
    value_format: "[hh]:mm:ss"
    description: "Average Hs, Minutes, Seconds on status Pending Another Team"
    drill_fields: [details*]
  }

  measure: avg_total_time_as_pending_future_pricing_update {
    group_label: "Time on a Status - GSC"
    type: average
    sql: ${total_business_hours_as_pending_future_pricing_update}/86400.0 ;;
    value_format: "[hh]:mm:ss"
    description: "Average Hs, Minutes, Seconds on status Pending Future Pricing Update"
    drill_fields: [details*]
  }

  measure: avg_total_time_as_pending_entity_setup {
    group_label: "Time on a Status - GSC"
    type: average
    sql: ${total_hours_as_pending_entity_setup}/86400.0 ;;
    value_format: "[hh]:mm:ss"
    description: "Average Hs, Minutes, Seconds on status Pending Entity Setup"
    drill_fields: [details*]
  }

  parameter: percentile_picker {
    label: "Percentile Aggregation"
    type: number
    allowed_value: { value: "0.50" }
    allowed_value: { value: "0.75" }
    allowed_value: { value: "0.80" }
    allowed_value: { value: "0.85" }
    allowed_value: { value: "0.90" }
    allowed_value: { value: "0.95" }
    allowed_value: { value: "0.99" }
    default_value: "0.50"
  }


  measure: percentile_pending_requestor {
    group_label: "Time on a Status - GSC"
    label: "Percentiles for Pending Requestor"
    type: number
    value_format: "[hh]:mm:ss"
    sql: approx_percentile(${total_seconds_as_pending_requestor}/86400.0, {% parameter percentile_picker %}) ;;
    description: "Percentile time spent in status"
    drill_fields: [details*]
  }

  measure: percentile_pending_customer {
    group_label: "Time on a Status - GSC"
    label: "Percentiles for Pending Customer"
    type: number
    value_format: "[hh]:mm:ss"
    sql: approx_percentile(${total_seconds_as_pending_customer}/86400.0, {% parameter percentile_picker %}) ;;
    description: "Percentile time spent in status"
    drill_fields: [details*]
  }

  measure: percentile_pending_another_team {
    group_label: "Time on a Status - GSC"
    label: "Percentiles for Pending Another Team"
    type: number
    value_format: "[hh]:mm:ss"
    sql: approx_percentile(${total_seconds_as_pending_another_team}/86400.0, {% parameter percentile_picker %}) ;;
    description: "Percentile time spent in status"
    drill_fields: [details*]
  }

  measure: percentile_pending_entity_setup {
    group_label: "Time on a Status - GSC"
    label: "Percentiles for Pending Entity Setup"
    type: number
    value_format: "[hh]:mm:ss"
    sql: approx_percentile(${total_seconds_as_pending_entity_setup}/86400.0, {% parameter percentile_picker %}) ;;
    description: "Percentile time spent in status"
    drill_fields: [details*]
  }

  measure: percentile_pending_future_pricing_update {
    group_label: "Time on a Status - GSC"
    label: "Percentiles for Pending Future Pricing Update"
    type: number
    value_format: "[hh]:mm:ss"
    sql: approx_percentile(${total_seconds_as_pending_future_pricing_update}/86400.0, {% parameter percentile_picker %}) ;;
    description: "Percentile time spent in status"
    drill_fields: [details*]
  }

  measure: percentile_legal_review {
    group_label: "Time on a Status - GSC"
    label: "Percentiles for Legal Review"
    type: number
    value_format: "[hh]:mm:ss"
    sql: approx_percentile(${total_seconds_as_legal_review}/86400.0, {% parameter percentile_picker %}) ;;
    description: "Percentile time spent in status"
    drill_fields: [details*]
  }

  ########  ########  TIMES on Statuses ########   ########

  measure: avg_total_times_as_new {
    group_label: "Total Times on a Status"
    label: "Avg total times as New"
    type: average
    value_format: "0.00"
    sql: ${total_times_as_new} ;;
    description: "Total times on average the issues are on status New"
    drill_fields: [gsc_details*]
  }

  measure: avg_total_times_as_in_progress {
    group_label: "Total Times on a Status"
    label: "Avg total times as In Progress"
    type: average
    value_format: "0.00"
    sql: ${total_times_as_in_progress} ;;
    description: "Total times on average the issues are on status In Progress"
    drill_fields: [gsc_details*]
  }

  measure: avg_total_times_as_open {
    group_label: "Total Times on a Status"
    label: "Avg total times as Open"
    type: average
    value_format: "0.00"
    sql: ${total_times_as_open} ;;
    description: "Total times on average the issues are on status Open"
    drill_fields: [gsc_details*]
  }

  measure: avg_times_as_reopened {
    group_label: "Total Times on a Status"
    label: "Avg total times as Reopened"
    type: average
    value_format: "0.00"
    sql: ${total_times_as_reopened} ;;
    description: "Total times on average the issues are on status Reopened"
    drill_fields: [gsc_details*]
  }

  measure: avg_times_as_clarification_needed {
    group_label: "Total Times on a Status"
    label: "Avg total times as Clarification Needed"
    type: average
    value_format: "0.00"
    sql: ${total_times_as_clarification_needed} ;;
    description: "Total times on average the issues are on status Clarification Needed"
    drill_fields: [gsc_details*]
  }

  measure: avg_times_as_doc_check_in_progress {
    group_label: "Total Times on a Status"
    label: "Avg total times as Doc Check in Progress"
    type: average
    value_format: "0.00"
    sql: ${total_times_as_doc_check_in_progress} ;;
    description: "Total times on average the issues are on status Doc Check in Progresss"
    drill_fields: [gsc_details*]
  }

  measure: avg_times_as_sent_to_vensure {
    group_label: "Total Times on a Status"
    label: "Avg total times as Sent to Vensure"
    type: average
    value_format: "0.00"
    sql: ${total_times_as_sent_to_vensure} ;;
    description: "Total times on average the issues are on status Sent to Vensure"
    drill_fields: [gsc_details*]
  }

  measure: avg_times_as_rebranding_in_progress {
    group_label: "Total Times on a Status"
    label: "Avg total times as Rebranding in Progress"
    type: average
    value_format: "0.00"
    sql: ${total_times_as_rebranding_in_progress} ;;
    description: "Total times on average the issues are on status Rebranding in Progress"
    drill_fields: [gsc_details*]
  }

  measure: avg_times_as_cancel {
    group_label: "Total Times on a Status"
    label: "Avg total times as Cancel"
    type: average
    value_format: "0.00"
    sql: ${total_times_as_cancel} ;;
    description: "Total times on average the issues are on status Cancel"
    drill_fields: [gsc_details*]
  }


#############################
#     CUSTOM GSC Dimensions #
#############################

    dimension: fcr_case_boolean_dimension {
    group_label: "GSC"
    label: "First Contact Resolution?"
    type: yesno
    sql:
    CASE
      WHEN ${total_hours_as_any_pending_status} > 0 THEN false
      ELSE true
    END ;;
    description: "FCR Case Boolean Dimension: Indicates whether there are pending statuses (NO if there are, YES if none). Owner: marta.zyla@deel.com"
    drill_fields: [gsc_details*]
  }

  measure: gsc_avg_hours_as_pending {
    label: "Avg Total Hs in any Pending Statutes"
    type: average
    value_format: "0.00"
    sql:(${total_hours_as_any_pending_status}) ;;
    description: "GSC: Total hours on average the issues are in pending statuses"
    drill_fields: [gsc_details*]
  }

  measure: gsc_fcr_count_yes {
    group_label: "GSC"
    label: "FCR True #"
    type: count_distinct
    sql:
    CASE
      WHEN ${fcr_case_boolean_dimension} = TRUE THEN 1
      ELSE NULL
    END ;;
    description: "Count of First Contact Resolution cases where the status is 'YES' (no pending statuses). Owner: marta.zyla@deel.com"
    drill_fields: [gsc_details*]
  }

  measure: gsc_fcr_count_no {
    group_label: "GSC"
    label: "FCR False #"
    type: count_distinct
    sql:
    CASE
      WHEN ${fcr_case_boolean_dimension} = false THEN 1
      ELSE NULL
    END ;;
    description: "Count of First Contact Resolution cases where the status is 'No' (was in pending statuses). Owner: marta.zyla@deel.com"
    drill_fields: [gsc_details*]
  }


##########################################################
#     DUMMY MEASURES - FOR DIFFERENT DRILL DOWN SETS     #
##########################################################

#{
  measure: HRX_daily_tasks {
    drill_fields: [hrx_daily_tasks_details*]
    hidden:yes
    sql: 1=1 ;;
  }


#}

  #####################################
  #             SETS                  #
  #####################################

#{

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

  set: gsc_details {
    fields: [issue_id,
      fact_jira_issues.issue_key,
      fact_jira_issues.jira_issue_link,
      fact_jira_issues.sla_start_timer_raw,
      fact_jira_issues.resolution_day_raw,
      fact_jira_issues.sla_start_timer_raw,
      total_hours_as_open,
      total_hours_as_reopened,
      total_hours_as_backlog,
      total_hours_as_blocked,
      total_hours_as_in_progress,
      total_hours_as_clarification_needed,
      total_hours_as_doc_check_in_progress,
      total_hours_as_sent_to_vensure,
      total_hours_as_rebranding_in_progress]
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

#}

}
