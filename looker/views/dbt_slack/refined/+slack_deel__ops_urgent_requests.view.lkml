include: "/looker/views/dbt_slack/base/slack_deel__ops_urgent_requests.view.lkml"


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
    fields: [ urgent_request_slack_link, urgent_request_created_at_time, urgent_request_first_reply_at_time, urgent_request_resolved_at_time,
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
    group_label: "Processing Times"
    type: number
    value_format: "[hh]:mm:ss"
    sql: TIMESTAMPDIFF(seconds, ${urgent_request_created_at_raw}, ${urgent_request_first_reply_at_raw})/ 86400.0;;
    description: "Time between the urgent request was created and the agent acknownledge the request"
  }

  dimension: hours_minutes_seconds_between_created_and_resolved {
    label: "TRT ( Total Resolution Time)"
    group_label: "Processing Times"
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
    label: "FRT Avg Minutes"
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
    label: "TRT Avg Minutes"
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

  measure: median_minutes_seconds_to_first_response {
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

#}

}
