view: fact_payroll_calendar_change_differences {
  label: "fact_payroll_calendar_change_differences"
  sql_table_name:
    -- if dev -- dev_analytics.payroll.fact_payroll_calendar_change_differences
    -- if prod -- analytics.payroll.fact_payroll_calendar_change_differences
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Isabel Rojas ;;
## Created date: 2025-06-31;;
## Updated date: 2025-06-31;;
## Description: This table contains one row per field (date) change in a request submitted;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    hidden: yes
    primary_key: yes
    sql: ${TABLE}.unique_key;;
    description: "PK of the table, composed by payroll_calendar_change_id and the date changed (changed_field)"
  }
  dimension: payroll_calendar_change_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_calendar_change_id;;
    description: "ID of the change"
  }
  dimension: payroll_calendar_change_request_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_calendar_change_request_id ;;
    description: "ID of the request"
  }
  dimension: payroll_calendar_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_calendar_id ;;
    description: "ID of the payroll calendar"
  }
  dimension: reviewed_by_user_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.reviewed_by_user_id ;;
    description: "ID of the user that reviewed the change in the request"
  }
  dimension: change_status {
    type: string
    group_label: "Change Requested Related Fields"
    sql: ${TABLE}.change_status ;;
    description: "Status of the change or changes requested. Could be NOT_STARTED, APPROVED, REJECTED, AUTO_APPROVED or CANCELED"
  }
  dimension: changed_field {
    type: string
    group_label: "Change Requested Related Fields"
    sql: ${TABLE}.changed_field ;;
    description: "Date requested to change. E.g.: Pay date, submission date"
  }
  dimension: version {
    type: number
    group_label: "Change Requested Related Fields"
    sql: ${TABLE}.version ;;
    description: "Version of the change. If a client wants to make changes before a PRM has the chance to review it, the version will be version+1"
  }
  dimension_group: new_value {
    type: time
    group_label: "Change Requested Related Fields"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}.new_value AS TIMESTAMP_NTZ);;
    description: "New date requested"
  }
  dimension_group: old_value {
    type: time
    group_label: "Change Requested Related Fields"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}.old_value AS TIMESTAMP_NTZ);;
    description: "Old date, the one that eas requested for change"
}
  dimension_group: reviewed_at {
    type: time
    group_label: "Timestamps"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}.reviewed_at AS TIMESTAMP_NTZ);;
    description: "Timestamp when the change was reviewed"
}
  dimension_group: created_at {
    type: time
    group_label: "Timestamps"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}.created_at AS TIMESTAMP_NTZ);;
    description: "Timestamp of creation"
}
  dimension_group: updated_at {
    type: time
    group_label: "Timestamps"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}.updated_at AS TIMESTAMP_NTZ);;
    description: "Timestamp when the record was updated"
}

  dimension: reason {
    type: string
    group_label: "Change Requested Related Fields"
    sql: ${TABLE}.reason ;;
    description: "Free text for the PRM to fill with the reason for rejection or approval of the request"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_total_changes_requested {
    label: "Count Total Changes Requested"
    description: "Number of total changes requested from the requests submitted"
    type: count_distinct
    sql: ${payroll_calendar_change_id} ;;
  }

  measure: avg_seconds_to_review {
    label: "AVG Seconds to Review"
    description: "AVG Minutes from Change Requested to Reviewed"
    type: average
    sql: DATEDIFF('second', CAST(${TABLE}.created_at AS TIMESTAMP_NTZ), CAST(${TABLE}.reviewed_at AS TIMESTAMP_NTZ)) ;;
  }

  measure: avg_minutes_to_review {
    label: "AVG Minutes to Review"
    description: "AVG Minutes from Change Requested to Reviewed"
    type: average
    sql: avg_seconds_to_review / 60 ;;
  }

  measure: count_total_changes_approved {
    label: "Count Total Changes Approved"
    description: "Number of total changes requested that were approved"
    type: count_distinct
    sql: ${payroll_calendar_change_id} ;;
    filters: [change_status: "APPROVED, AUTO_APPROVED"]
  }

  measure: count_total_changes_auto_approved {
    label: "Count Total Changes Auto-Approved"
    description: "Number of total changes requested that were auto-approved"
    type: count_distinct
    sql: ${payroll_calendar_change_id} ;;
    filters: [change_status: "AUTO_APPROVED"]
  }

  measure: count_total_changes_rejected {
    label: "Count Total Changes Rejected"
    description: "Number of total changes requested that were rejected"
    type: count_distinct
    sql: ${payroll_calendar_change_id} ;;
    filters: [change_status: "REJECTED"]
  }

#}

}
