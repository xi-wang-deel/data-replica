view: dim_jira_status_duration {
  sql_table_name: "DBT_JIRA"."DIM_JIRA_STATUS_DURATION"
    ;;

  dimension: issue_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."ISSUE_ID" ;;
  }

  dimension: total_hours_as_awaiting_feedback {
    type: number
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_AWAITING_FEEDBACK",0) ;;
  }

  dimension: total_hours_as_backlog {
    type: number
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_BACKLOG",0) ;;
  }

  dimension: total_hours_as_in_progress {
    type: number
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_IN_PROGRESS",0) ;;
  }

  dimension: total_hours_as_onhold {
    type: number
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_ONHOLD",0) ;;
  }

  dimension: total_hours_as_open {
    type: number
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_OPEN",0) ;;
  }

  dimension: total_hours_as_pending_external {
    type: number
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_PENDING_EXTERNAL",0) ;;
  }

  dimension: total_hours_as_pending_internal {
    type: number
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_PENDING_INTERNAL",0) ;;
  }

  dimension: total_hours_as_reopened {
    type: number
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_REOPENED",0) ;;
  }

  dimension: total_hours_until_solved {
    label: "Total hs since created until solved (Excludes the time spent in inbetween Solved) "
    type: number
    sql: coalesce(${TABLE}."TOTAL_HOURS_UNTIL_FINAL_SOLVED_WITHOUT_INBETWEEN_TEMPORARY_SOLVED",0) ;;
  }

  dimension: total_hours_as_priority_triage {
    type: number
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_PRIORITY_TRIAGE",0) ;;
  }

  dimension: total_hours_as_selected_for_dev {
    type: number
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_SELECTED_FOR_DEV",0) ;;
  }

  dimension: total_hours_as_ready_for_dev {
    type: number
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_READY_FOR_DEV",0) ;;
  }

  dimension: total_hours_as_pending {
    type: number
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_PENDING",0) ;;
  }

  dimension: total_hours_as_pending_call {
    type: number
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_PENDING_CALL",0) ;;
  }

  dimension: total_hours_as_pending_requestor {
    type: number
    sql: coalesce(${TABLE}."TOTAL_HOURS_AS_PENDING_REQUESTOR",0) ;;
  }

############  CUSTOM DIMENSIONS   ##################

  dimension: total_hours_processing_by_ex {
    type: number
    group_label: "EX dimensions"
    sql:  ${total_hours_as_backlog} + ${total_hours_as_in_progress} + ${total_hours_as_open} + ${total_hours_as_reopened} ;;
  }

  dimension: total_hours_processing_by_non_ex {
    type: number
    group_label: "EX dimensions"
    sql: ${total_hours_as_awaiting_feedback} + ${total_hours_as_onhold} + ${total_hours_as_pending_external} + ${total_hours_as_pending_internal} ;;
  }

  dimension: hours_to_resolve_from_new {
    type: number
    label: "Hours to resolve from reopened"
    value_format: "0.0"
    sql: datediff('minute', ${fact_jira_issues.created_day_time}, ${fact_jira_issues.resolution_day_raw}) / 60;;
    drill_fields: [details*]
  }

  dimension: hours_to_resolve_from_new_excl_onhold {
    type: number
    label: "Hours to resolve excluding onhold"
    value_format: "0.0"
    sql: datediff('minute', ${fact_jira_issues.created_day_time}, ${fact_jira_issues.resolution_day_raw}) / 60 - ${total_hours_as_onhold} ;;
    drill_fields: [details*]
  }

  dimension: is_general_duration_sla_breached {
    type: yesno
    group_label: "EX dimensions"
    label: "Is general duration SLA breached (5d)?"
    sql: case when ${hours_to_resolve_from_new} > 5 * 24 then true else false end ;;
    drill_fields: [details*]
    description: "Dimension created for EX purposes (EX Performance dashboard). Flag indicates which issues breached resolution SLA (5d)."
  }

  dimension: is_ex_duration_sla_breached {
    type: yesno
    group_label: "EX dimensions"
    label: "Is EX duration SLA breached (48h)?"
    sql: case when ${total_hours_processing_by_ex} > 48 then true else false end ;;
    drill_fields: [details*]
    description: "Dimension created for EX purposes (EX Performance dashboard). Flag indicates which issues breached EX processing time SLA (48h)."
  }


  #####################################
  #             MEASURES              #
  #####################################
  measure: count_general_duration_sla_breached {
    type: count_distinct
    group_label: "EX measures"
    label: "Count issues with general SLA breached (5d)"
    sql: case when ${is_general_duration_sla_breached} = 'Yes' then ${issue_id} end ;;
    drill_fields: [details*]
    description: "Measure created for EX purposes (EX Performance dashboard). Count issues with general SLA breached (5d)."
  }

  measure: count_ex_duration_sla_breached {
    type: count_distinct
    group_label: "EX measures"
    label: "Count issues with EX processing time SLA breached (48h)"
    sql: case when ${is_ex_duration_sla_breached} = 'Yes' then ${issue_id} end ;;
    drill_fields: [details*]
    description: "Measure created for EX purposes (EX Performance dashboard). Count issues with EX processing time SLA breached (48h)."
  }

  measure: count {
    type: count_distinct
    sql: ${issue_id} ;;
    drill_fields: [details*]
  }

  measure: pct_general_duration_sla_breached {
    type: number
    group_label: "EX measures"
    label: "% issues with general SLA breached (5d)"
    sql: ${count_general_duration_sla_breached} / ${count} ;;
    drill_fields: [details*]
    value_format: "0.0%"
    description: "Measure created for EX purposes (EX Performance dashboard). Percentage of issues with general SLA breached (5d)."
  }

  measure: pct_ex_duration_sla_breached {
    type: number
    group_label: "EX measures"
    label: "% issues with EX processing time SLA breached (48h)"
    sql: ${count_ex_duration_sla_breached} / ${count} ;;
    drill_fields: [details*]
    value_format: "0.0%"
    description: "Measure created for EX purposes (EX Performance dashboard). Percentage of issues with EX processing time SLA breached (48h)."
  }

  measure: avg_total_hours_as_awaiting_feedback {
    type: average
    sql: ${total_hours_as_awaiting_feedback} ;;
    description: "Total time in hours on status awaiting feedback"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_backlog {
    type: average
    sql: ${total_hours_as_backlog} ;;
    description: "Total time in hours on status backlog"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_in_progress {
    type: average
    sql: ${total_hours_as_in_progress} ;;
    description: "Total time in hours on status in progress"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_onhold {
    type: average
    sql: ${total_hours_as_onhold} ;;
    description: "Total time in hours on status onhold"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_open {
    type: average
    sql: ${total_hours_as_open} ;;
    description: "Total time in hours on status open"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_pending_external {
    type: average
    sql: ${total_hours_as_pending_external} ;;
    description: "Total time in hours on status pending external"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_pending_internal {
    type: average
    sql: ${total_hours_as_pending_internal} ;;
    description: "Total time in hours on status pending internal"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_reopened {
    type: average
    sql: ${total_hours_as_reopened} ;;
    description: "Total time in hours on status reopened"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_until_solved {
    type: average
    sql: ${total_hours_until_solved} ;;
    description: "Total AVG time in hours on statuses being actionable"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: median_total_hours_until_solved {
    type: number
    sql: median(${total_hours_until_solved}) ;;
    description: "Total median time in hours on statuses being actionable"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

    measure: avg_total_hours_as_priority_triage {
    type: average
    sql: ${total_hours_as_priority_triage} ;;
    description: "Total time in hours on status Priority Triage"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: median_total_hours_as_priority_triage {
    type: number
    sql: median(${total_hours_as_priority_triage}) ;;
    description: "Total median time in hours on status Priority Triage (first touch CXSD)"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_selected_for_dev {
    type: average
    sql: ${total_hours_as_selected_for_dev} ;;
    description: "Total time in hours on status Selected for Development"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_ready_for_dev {
    type: average
    sql: ${total_hours_as_ready_for_dev} ;;
    description: "Total time in hours on status Ready for Development"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_pending {
    type: average
    sql: ${total_hours_as_pending} ;;
    description: "Total time in hours on status Pending"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_pending_call {
    type: average
    sql: ${total_hours_as_pending_call} ;;
    description: "Total time in hours on status Pending Call"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_as_pending_requestor {
    type: average
    sql: ${total_hours_as_pending_requestor} ;;
    description: "Total time in hours on status Pending Requestor"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

 ########## CUSTOM MEASURES ##############

  measure: avg_total_hours_processing_by_ex {
    type: average
    sql: ${total_hours_processing_by_ex} ;;
    description: "Total AVG time in hours on statuses being actionable by EX"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: median_total_hours_processing_by_ex {
    type: number
    sql: median(${total_hours_processing_by_ex}) ;;
    description: "Total median time in hours on statuses being actionable by EX"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_total_hours_processing_by_non_ex {
    type: average
    sql: ${total_hours_processing_by_non_ex} ;;
    description: "Total time in hours on statuses being not actionable by EX"
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: avg_hours_to_resolve_from_new_excl_onhold {
    type: average
    label: "Avg hours to resolve - onhold status excluded"
    sql: ${hours_to_resolve_from_new_excl_onhold};;
    drill_fields: [details*]
    value_format_name: duration_hours
  }

  measure: median_total_hours_to_resolve_from_new {
    type: number
    sql: median(${hours_to_resolve_from_new}) ;;
    description: "Total median time in hours to solve the ticket"
    drill_fields: [details*]
    value_format_name: duration_hours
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



}
