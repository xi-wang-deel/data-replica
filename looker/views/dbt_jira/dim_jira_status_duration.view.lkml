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
    sql: ${TABLE}."TOTAL_HOURS_AS_AWAITING_FEEDBACK" ;;
  }

  dimension: total_hours_as_backlog {
    type: number
    sql: ${TABLE}."TOTAL_HOURS_AS_BACKLOG" ;;
  }

  dimension: total_hours_as_in_progress {
    type: number
    sql: ${TABLE}."TOTAL_HOURS_AS_IN_PROGRESS" ;;
  }

  dimension: total_hours_as_onhold {
    type: number
    sql: ${TABLE}."TOTAL_HOURS_AS_ONHOLD" ;;
  }

  dimension: total_hours_as_open {
    type: number
    sql: ${TABLE}."TOTAL_HOURS_AS_OPEN" ;;
  }

  dimension: total_hours_as_pending_external {
    type: number
    sql: ${TABLE}."TOTAL_HOURS_AS_PENDING_EXTERNAL" ;;
  }

  dimension: total_hours_as_pending_internal {
    type: number
    sql: ${TABLE}."TOTAL_HOURS_AS_PENDING_INTERNAL" ;;
  }

  dimension: total_hours_as_reopened {
    type: number
    sql: ${TABLE}."TOTAL_HOURS_AS_REOPENED" ;;
  }

  dimension: total_hours_processing_by_ex {
    type: number
    sql:  ${TABLE}."TOTAL_HOURS_AS_BACKLOG" + ${TABLE}."TOTAL_HOURS_AS_IN_PROGRESS" + ${TABLE}."TOTAL_HOURS_AS_OPEN" + ${TABLE}."TOTAL_HOURS_AS_REOPENED";;
  }

  dimension: total_hours_processing_by_non_ex {
    type: number
    sql: ${TABLE}."TOTAL_HOURS_AS_AWAITING_FEEDBACK" + ${TABLE}."TOTAL_HOURS_AS_ONHOLD" + ${TABLE}."TOTAL_HOURS_AS_PENDING_EXTERNAL" + ${TABLE}."TOTAL_HOURS_AS_PENDING_INTERNAL" ;;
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
    description: "Total time in hours on statuses being actionable by EX"
    drill_fields: [details*]
  }
  measure: avg_total_hours_processing_by_non_ex {
    type: average
    sql: ${total_hours_processing_by_non_ex} ;;
    description: "Total time in hours on statuses being not actionable by EX"
    drill_fields: [details*]
  }

  #####################################
  #             SETS                  #
  #####################################

  set: details {
    fields: [issue_id,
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
