view: voice_calls_metrics {
  view_label: "Voice Calls"
  sql_table_name:
    -- if dev -- dev_analytics.dbt_zendesk_support.zendesk_support_deel__calls_metrics
    -- if prod -- analytics.dbt_zendesk_support.zendesk_support_deel__calls_metrics
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/23;;
## Updated date:12/14/24;;
## Description:' 'Voice Call Metrics Base Model;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: call_metric_id {
    group_label: "Call Details"
    primary_key: yes
    type: number
    sql: ${TABLE}.call_metric_id ;;
    description: "Call ID. Automatically assigned upon creation"
  }

  dimension: ticket_id {
    type: number
    hidden: yes
    sql: ${TABLE}.ticket_id ;;
    description: "Ticket ID linked to the call"
  }

  dimension: agent_id {
    group_label: "Agent"
    type: number
    hidden: yes
    sql: ${TABLE}.agent_id ;;
    description: "Agent assigned to the call"
  }

  dimension_group: created {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year,
      hour_of_day,
      day_of_week,
      day_of_month
    ]
    sql: ${TABLE}.created_at ;;
    description: "The time the call was created"
  }

  dimension_group: updated {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year,
      hour_of_day,
      day_of_week,
      day_of_month
    ]
    sql: ${TABLE}.updated_at ;;
    description: "The time the call was updated"
  }

  dimension: direction {
    group_label: "Call Details"
    type: string
    sql: ${TABLE}.direction ;;
    description: "Inbound or outbound. The agent or customer who initialized the call"
  }

  dimension: completion_status {
    group_label: "Call Details"
    type: string
    sql: ${TABLE}.completion_status ;;
    description: "Status of the call. Allowed values are completed, abandoned_in_queue, abandoned_in_ivr, abandoned_in_voicemail, abandoned_on_hold, pending_voicemail, or failed"
  }

  dimension: call_recording_consent {
    group_label: "Call Details"
    type: string
    sql: ${TABLE}.call_recording_consent ;;
    description: "Call recording consent value configured for the phone number. Allowed values are always, opt_in, opt_out or never"
  }

  dimension: phone_number {
    group_label: "Call Details"
    type: number
    sql: ${TABLE}.phone_number ;;
    description: "Talk phone associated with the call. If this a digital line, the digital line nickname."
  }

  dimension: call_category_type {
    group_label: "Call Details"
    type: string
    sql: ${TABLE}.call_category_type ;;
    description: "Internal Custom Category to classify calls in New, No-Answer Follow-up, Update Follow-up or Undefined."
  }

  dimension: agent_name {
    group_label: "Agent"
    type: string
    sql: ${TABLE}.agent_name ;;
    description: "Agent assigned to the call"
  }

  dimension: agent_support_team_lead {
    group_label: "Agent"
    type: string
    sql: ${TABLE}.agent_support_team_lead ;;
    description: "Agents' team lead"
  }

  dimension: agent_pod_affiliation {
    group_label: "Agent"
    type: string
    sql: ${TABLE}.agent_pod_affiliation ;;
    description: "Agents' POD affiliation"
  }

  dimension: agent_age {
    group_label: "Agent"
    type: number
    sql: ${TABLE}.agent_age ;;
    description: "Agents' Age"
  }

  dimension: duration {
    group_label: "Call Metrics"
    type: number
    value_format: "[hh]:mm:ss"
    sql: ifnull(${TABLE}.duration/ 86400, 0);;
    description: "Call duration in minutes"
  }

  dimension: wait_time {
    group_label: "Call Metrics"
    type: number
    value_format: "[hh]:mm:ss"
    sql: ifnull(${TABLE}.wait_time/86400, 0);;
    description: "How long in minutes the customer was in the call before an agent answered"
  }

  dimension: hold_time {
    group_label: "Call Metrics"
    type: number
    value_format: "[hh]:mm:ss"
    sql: ifnull(${TABLE}.hold_time/86400, 0);;
    description: "Sum of how long in minutes the customer was placed on hold by an agent(s)"
  }

  dimension: talk_time {
    group_label: "Call Metrics"
    type: number
    value_format: "[hh]:mm:ss"
    sql: ifnull(${TABLE}.talk_time/86400, 0);;
    description: "Sum of how long in minutes the customer was in conference with an agent(s). If a call is not accepted by an agent this will be 0"
  }

  dimension: time_to_answer {
    group_label: "Call Metrics"
    type: number
    value_format: "[hh]:mm:ss"
    sql: ifnull(${TABLE}.time_to_answer/86400, 0);;
    description: "How long in minutes the customer waited for an agent to answer after hearing the Available agents greeting"
  }

  dimension: wrap_up_time {
    group_label: "Call Metrics"
    type: number
    value_format: "[hh]:mm:ss"
    sql: ifnull(${TABLE}.wrap_up_time/86400, 0);;
    description: "Sum of how long in minutes the agent(s) spent in wrap up"
  }

  dimension: consultation_time {
    group_label: "Call Metrics"
    type: number
    value_format: "[hh]:mm:ss"
    sql: ifnull(${TABLE}.consultation_time/86400, 0);;
    description: "Sum of how long in minutes agents consulted with each other while the customer was on hold"
  }

#}


}
