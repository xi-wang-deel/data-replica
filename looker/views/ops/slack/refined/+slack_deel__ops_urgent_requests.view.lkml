include: "../base/slack_deel__ops_urgent_requests.view.lkml"


view: +slack_deel__ops_urgent_requests {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:09/16/24;;
## Updated date:09/16/24;;
## Description:'Extends Base View'


##################
#------SETS------#
##################

#{

  set: detail {
    fields: [ urgent_request_slack_link, urgent_request_created_at_time, urgent_request_first_reply_at_time, hours_minutes_seconds_between_created_and_first_response,
      urgent_request_resolved_at_time, hours_minutes_seconds_between_created_and_resolved, urgent_request_reassignment_count,
      urgent_request_escalation_reason, urgent_request_root_cause, urgent_request_team
    ]
  }

#}

##################
#---PARAMETERS---#
##################

#{

  parameter: response_time_threshold_in_minutes {
    type: number
    group_label: "Response Time Thresholds"
    label: "1 - Response Time Threshold (Minutes)"
    description: "Enter the threshold for time in minutes. Please input an integer value."
  }

  parameter: response_time_threshold_in_hours {
    type: number
    group_label: "Response Time Thresholds"
    label: "2 - Response Time Threshold (Hours)"
    description: "Enter the threshold for time in hours. Please input an integer value."
  }

  parameter: response_time_threshold_in_days {
    type: number
    group_label: "Response Time Thresholds"
    label: "3 - Response Time Threshold (Days)"
    description: "Enter the threshold for time in days. Please input an integer value."
  }

  parameter: resolution_time_threshold_in_minutes {
    type: number
    group_label: "Resolution Time Thresholds"
    label: "1 - Resolution Time Threshold (Minutes)"
    description: "Enter the threshold for time in minutes. Please input an integer value."
  }

  parameter: resolution_time_threshold_in_hours {
    type: number
    group_label: "Resolution Time Thresholds"
    label: "2 - Resolution Time Threshold (Hours)"
    description: "Enter the threshold for time in hours. Please input an integer value."
  }

  parameter: resolution_time_threshold_in_days {
    type: number
    group_label: "Resolution Time Thresholds"
    label: "3 - Resolution Time Threshold (Days)"
    description: "Enter the threshold for time in days. Please input an integer value."
  }

  parameter: timeframe_picker {
    label: "Timeframe Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
    description: "Filter to define the Dynamic Timeframe aggregation desired. To be Only used with fields indicated as Dynamic Timeframe"
  }

  dimension: dynamic_timeframe_created {
    label: "Created Dynamic Timeframe"
    group_label: "2 - Created At Timeframes"
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${urgent_request_created_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${urgent_request_created_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${urgent_request_created_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${urgent_request_created_at_quarter})
    END ;;
    description: "Dynamic field that allows diverse timeframes agregation for the field Created_At. Insert the Timeframe Aggregation Filter to make it work"
  }

  dimension: dynamic_timeframe_resolved {
    label: "Resolved Dynamic Timeframe"
    group_label: "2 - Resolved At Timeframes"
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${urgent_request_resolved_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${urgent_request_resolved_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${urgent_request_resolved_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${urgent_request_resolved_at_quarter})
    END ;;
    description: "Dynamic field that allows diverse timeframes agregation for the field Resolved_At. Insert the Timeframe Aggregation Filter to make it work"
  }

#}

###########################
#----CUSTOM DIMENSIONS----#
###########################

#{

  dimension: is_unreplied_request{
    label: "Is Request Unreplied?"
    hidden: yes
    type: yesno
    sql: ${urgent_request_first_reply_at_raw} is null  ;;
    description: "True if a request hasn't been replied to"
  }

  dimension: is_unresolved_request{
    label: "Is Request Unresolved?"
    hidden: yes
    type: yesno
    sql: ${urgent_request_resolved_at_raw} is null  ;;
    description: "True if a request hasn't been resolved"
  }

  dimension: hours_minutes_seconds_between_created_and_first_response {
    label: "FRT ( First Response Time)"
    group_label: "3 - Processing Times"
    type: number
    value_format: "[hh]:mm:ss"
    sql: TIMESTAMPDIFF(seconds, ${urgent_request_created_at_raw}, ${urgent_request_first_reply_at_raw})/ 86400.0;;
    description: "Time between the urgent request was created and the agent acknownledge or first replied to the request"
  }

  dimension: hours_minutes_seconds_between_created_and_resolved {
    label: "TRT ( Total Resolution Time)"
    group_label: "3 - Processing Times"
    type: number
    value_format: "[hh]:mm:ss"
    sql: TIMESTAMPDIFF(seconds, ${urgent_request_created_at_raw}, ${urgent_request_resolved_at_raw})/ 86400.0;;
    description: "Time between the urgent request was created and the agent resolved the request"
  }


  dimension: is_frt_higher_than_threshold {
    hidden: yes
    type: yesno
    sql:(${hours_minutes_seconds_between_created_and_first_response} > coalesce({% parameter response_time_threshold_in_minutes %} * 60/ 86400, {% parameter response_time_threshold_in_hours %}*3600/ 86400, {% parameter response_time_threshold_in_days %}*86400/ 86400)) ;;
    description: "True if time for Interaction is higher than threshold Parameter"
  }

  dimension: is_trt_higher_than_threshold {
    hidden: yes
    type: yesno
    sql: (${hours_minutes_seconds_between_created_and_resolved} > coalesce({% parameter resolution_time_threshold_in_minutes %}* 60/ 86400, {% parameter resolution_time_threshold_in_hours %}*3600/ 86400, {% parameter resolution_time_threshold_in_days %}*86400/ 86400)) ;;
    description: "True if  time for Interaction is higher than threshold Parameter"
  }

  dimension: is_high_reassignment {
    label: "High Reassignment Case"
    group_label: "4 - Request Classification"
    type: yesno
    sql: ${urgent_request_reassignment_count} >= 2 ;;
    description: "True if the request was reassigned 2 or more times, indicating complexity"
  }

  dimension: was_reassigned {
    label: "Was Reassigned?"
    group_label: "4 - Request Classification"
    type: yesno
    sql: ${urgent_request_reassignment_count} IS NOT NULL AND ${urgent_request_reassignment_count} > 0 ;;
    description: "True if the request was reassigned at least once (reassignment count > 0)"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }


  ##############FRT##############

  measure: avg_minutes_to_first_response {
    label: "FRT Avg Minutes [hh]:mm:ss"
    group_label: "Processing Times"
    type: average
    sql: ${hours_minutes_seconds_between_created_and_first_response} ;;
    value_format: "[hh]:mm:ss"
    filters: {
      field: is_unreplied_request
      value: "No"
    }
    drill_fields: [detail*]
    description: "Average minutes from Created to First Response or acknowledgment"
  }

  measure: median_minutes_seconds_to_first_response {
    label: "FRT p50 (median) [hh]:mm:ss"
    group_label: "Processing Times"
    type: median
    sql: ${hours_minutes_seconds_between_created_and_first_response} ;;
    value_format: "[hh]:mm:ss"
    filters: {
      field: is_unreplied_request
      value: "No"
    }
    drill_fields: [detail*]
    description: "Median time from Created to First Response"
  }

  measure: count_requests_breach_frt_threshold {
    type: count_distinct
    label: "FRT Breach Count"
    group_label: "SLAs - Manual"
    filters:  [is_frt_higher_than_threshold: "Yes"]
    sql: ${urgent_request_id} ;;
    drill_fields: [detail*]
    description: "Count tickets where response time for Interaction is higher than threshold Parameter"
  }

  measure: pct_requests_breach_frt_threshold {
    type: number
    label: "FRT Breach %"
    group_label: "SLAs - Manual"
    value_format_name: percent_2
    sql: ${count_requests_breach_frt_threshold}/nullif(${count},0);;
    drill_fields: [detail*]
    description: "Percentage of tickets where response time for Interaction is higher than threshold Parameter"
  }

  measure: pct_requests_sla_frt_adherence {
    label: "FRT Adherence %"
    group_label: "SLAs - Manual"
    value_format: "0.00\%"
    type: number
    sql: 100 - 1.00 * ${count_requests_breach_frt_threshold}/nullif(${count},0) * 100 ;;
    drill_fields: [detail*]
    description: "Percentage of Requests where FRT SLA was not breached"
  }


  ##############TRT##############

  measure: avg_minutes_to_resolution {
    label: "TRT Avg Minutes [hh]:mm:ss"
    group_label: "Processing Times"
    type: average
    sql: ${hours_minutes_seconds_between_created_and_resolved} ;;
    value_format: "[hh]:mm:ss"
    filters: {
      field: is_unresolved_request
      value: "No"
    }
    drill_fields: [detail*]
    description: "Average minutes from Created to Resolved"
  }

  measure: median_minutes_seconds_to_resolution {
    label: "TRT p50 (median) [hh]:mm:ss"
    group_label: "Processing Times"
    type: median
    sql: ${hours_minutes_seconds_between_created_and_resolved} ;;
    value_format: "[hh]:mm:ss"
    filters: {
      field: is_unresolved_request
      value: "No"
    }
    drill_fields: [detail*]
    description: "Median time from Created to Resolved"
  }

  measure: p95_minutes_seconds_to_resolution {
    label: "TRT p95 [hh]:mm:ss"
    group_label: "Processing Times"
    type: percentile
    percentile: 95
    sql: ${hours_minutes_seconds_between_created_and_resolved} ;;
    value_format: "[hh]:mm:ss"
    filters: {
      field: is_unresolved_request
      value: "No"
    }
    drill_fields: [detail*]
    description: "percentile 95 for time from Created to Resolved"
  }

  measure: count_requests_breach_trt_threshold {
    type: count_distinct
    label: "TRT Breach Count"
    group_label: "SLAs - Manual"
    filters:  [is_trt_higher_than_threshold: "Yes"]
    sql: ${urgent_request_id} ;;
    drill_fields: [detail*]
    description: "Count tickets where Resolution Time is higher than threshold Parameter"
  }

  measure: pct_requests_breach_trt_threshold {
    type: number
    label: "TRT Breach %"
    group_label: "SLAs - Manual"
    value_format_name: percent_2
    sql: ${count_requests_breach_trt_threshold}/nullif(${count},0);;
    drill_fields: [detail*]
    description: "Percentage of tickets where Resolution Time is higher than threshold Parameter"
  }

  measure: pct_requests_sla_trt_adherence {
    label: "TRT Adherence %"
    group_label: "SLAs - Manual"
    value_format: "0.00\%"
    type: number
    sql: 100 - 1.00 * ${count_requests_breach_trt_threshold}/nullif(${count},0) * 100 ;;
    drill_fields: [detail*]
    description: "Percentage of Requests where Resolution Time SLA was not breached"
  }

  measure: total_reassignments {
    label: "Total Reassignments"
    group_label: "Workflow Efficiency"
    type: sum
    sql: ${urgent_request_reassignment_count} ;;
    filters: {
      field: was_reassigned
      value: "Yes"
    }
    drill_fields: [detail*]
    description: "Total count of all reassignments across requests (only includes requests that were actually reassigned)"
  }

  measure: avg_reassignments_per_request {
    label: "Avg Reassignments per Request"
    group_label: "Workflow Efficiency"
    type: average
    sql: ${urgent_request_reassignment_count} ;;
    filters: {
      field: was_reassigned
      value: "Yes"
    }
    value_format_name: decimal_2
    drill_fields: [detail*]
    description: "Average number of reassignments per request (only includes requests that were actually reassigned)"
  }

  measure: count_false_positives {
    label: "False Positive Count"
    group_label: "Workflow Quality"
    type: count_distinct
    sql: ${urgent_request_id} ;;
    filters: [urgent_request_is_non_urgent: "Yes"]
    drill_fields: [detail*]
    description: "Count of requests incorrectly categorized as urgent"
  }

  measure: false_positive_rate {
    label: "False Positive Rate %"
    group_label: "Workflow Quality"
    type: number
    value_format_name: percent_2
    sql: ${count_false_positives}/nullif(${count},0) ;;
    drill_fields: [detail*]
    description: "Percentage of requests incorrectly categorized as urgent"
  }

#}

}
