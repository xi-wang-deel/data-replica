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

  dimension: total_hours_processing_by_ex {
    type: number
    sql:  ${total_hours_as_backlog} + ${total_hours_as_in_progress} + ${total_hours_as_open} + ${total_hours_as_reopened} ;;
  }

  dimension: total_hours_processing_by_non_ex {
    type: number
    sql: ${total_hours_as_awaiting_feedback} + ${total_hours_as_onhold} + ${total_hours_as_pending_external} + ${total_hours_as_pending_internal} ;;
  }

  dimension: hours_to_resolve_from_new {
    type: number
    label: "Hours to resolve"
    value_format: "0.0"
    sql: datediff('minute', ${fact_jira_issues.sla_start_timer_raw}, ${fact_jira_issues.resolution_day_raw}) / 60;;
    drill_fields: [details*]
  }

  dimension: hours_to_resolve_from_new_excl_onhold {
    type: number
    label: "Hours to resolve excluding onhold"
    value_format: "0.0"
    sql: datediff('minute', ${fact_jira_issues.sla_start_timer_raw}, ${fact_jira_issues.resolution_day_raw}) / 60 - ${total_hours_as_onhold} ;;
    drill_fields: [details*]
  }

  #####################################
  #             MEASURES              #
  #####################################


  measure: avg_total_hours_as_awaiting_feedback {
    type: average
    sql: ${total_hours_as_awaiting_feedback} ;;
    description: "Total time in hours on status awaiting feedback"
    drill_fields: [details*]
  }
  measure: avg_total_hours_as_backlog {
    type: average
    sql: ${total_hours_as_backlog} ;;
    description: "Total time in hours on status backlog"
    drill_fields: [details*]
  }
  measure: avg_total_hours_as_in_progress {
    type: average
    sql: ${total_hours_as_in_progress} ;;
    description: "Total time in hours on status in progress"
    drill_fields: [details*]
  }
  measure: avg_total_hours_as_onhold {
    type: average
    sql: ${total_hours_as_onhold} ;;
    description: "Total time in hours on status onhold"
    drill_fields: [details*]
  }
  measure: avg_total_hours_as_open {
    type: average
    sql: ${total_hours_as_open} ;;
    description: "Total time in hours on status open"
    drill_fields: [details*]
  }
  measure: avg_total_hours_as_pending_external {
    type: average
    sql: ${total_hours_as_pending_external} ;;
    description: "Total time in hours on status pending external"
    drill_fields: [details*]
  }
  measure: avg_total_hours_as_pending_internal {
    type: average
    sql: ${total_hours_as_pending_internal} ;;
    description: "Total time in hours on status pending internal"
    drill_fields: [details*]
  }
  measure: avg_total_hours_as_reopened {
    type: average
    sql: ${total_hours_as_reopened} ;;
    description: "Total time in hours on status reopened"
    drill_fields: [details*]
  }
  measure: avg_total_hours_processing_by_ex {
    type: average
    sql: ${total_hours_processing_by_ex} ;;
    description: "Total AVG time in hours on statuses being actionable by EX"
    drill_fields: [details*]
  }
  measure: median_total_hours_processing_by_ex {
    type: number
    sql: median(${total_hours_processing_by_ex}) ;;
    description: "Total median time in hours on statuses being actionable by EX"
    drill_fields: [details*]
  }
  measure: avg_total_hours_processing_by_non_ex {
    type: average
    sql: ${total_hours_processing_by_non_ex} ;;
    description: "Total time in hours on statuses being not actionable by EX"
    drill_fields: [details*]
  }
  measure: avg_hours_to_resolve_from_new_excl_onhold {
    type: average
    label: "Avg hours to resolve - onhold status excluded"
    value_format: "0.0"
    sql: ${hours_to_resolve_from_new_excl_onhold};;
    drill_fields: [details*]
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
