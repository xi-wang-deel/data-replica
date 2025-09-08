view: fact_approval_requests {
  sql_table_name:
   -- if dev -- dev_analytics.deel_hr.fact_approval_requests
   -- if prod -- analytics.deel_hr.fact_approval_requests
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:07/09/24;;
## Updated date:07/09/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [approval_request_id,
        approval_policy_id,
        domain,
        request_status,
        request_requested_at_date,
        request_updated_at_date,
        resolution_event_last_sent_at_date,
        minutes_to_resolve_request,
        organization_id]
  }

#}


##################
#---DIMENSIONS---#
##################

#{

  dimension: approval_request_id {
    type: number
    sql: ${TABLE}.approval_request_id ;;
    primary_key: yes
    description: "The primary key of the approval request. This is a unique identifier for each approval request"
  }

  dimension: approval_policy_id {
    type: number
    sql: ${TABLE}.approval_policy_id ;;
    description: "The primary key of the approval policy"
  }


  dimension: requester_hris_profile_id {
    type: number
    sql: ${TABLE}.requester_hris_profile_id ;;
    description: "The HRIS profile ID of the requester"
  }

  dimension: requester_profile_id {
    type: number
    sql: ${TABLE}.requester_profile_id ;;
    description: "The profile ID of the requester"
  }

  dimension: subject_hris_profile_id {
    type: number
    sql: ${TABLE}.subject_hris_profile_id ;;
    description: "The HRIS profile ID of the subject"
  }

  dimension: subject_profile_id {
    type: number
    sql: ${TABLE}.subject_profile_id ;;
    description: "The profile ID of the subject"
  }

  dimension: domain {
    type: string
    sql: ${TABLE}.domain ;;
    description: "The domain of the request, defined as a user-defined type"
  }

  dimension: request_status {
    type: string
    sql: ${TABLE}.request_status ;;
    description: "The status of the request, defined as a user-defined type"
  }

  dimension: requester_message {
    type: string
    sql: ${TABLE}.requester_message ;;
    description: "An additional message that the requester can add to the request"
  }

  dimension: should_skip_events {
    type: yesno
    sql: ${TABLE}.should_skip_events ;;
    description: "Indicates whether the events should be skipped for this request, overriding the approval policy setting"
  }

  dimension: should_skip_notifications {
    type: yesno
    sql: ${TABLE}.should_skip_notifications ;;
    description: "Indicates whether the notification should be skipped for this request, overriding the approval policy setting"
  }

  dimension: is_resolution_event_acked {
    type: yesno
    sql: ${TABLE}.is_resolution_event_acked ;;
    description: "Indicates whether the resolution event has been acknowledged"
  }

  dimension_group: request_requested_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.request_requested_at ;;
    description: ""
  }

  dimension_group: request_updated_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.request_updated_at ;;
    description: ""
  }

  dimension_group: resolution_event_last_sent_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.resolution_event_last_sent_at ;;
    description: "The date and time when the resolution event was last sent, in timestamp with time zone format"
  }

  dimension: does_request_have_reason {
    type: yesno
    sql: ${TABLE}.does_request_have_reason ;;
    description: ""
  }

  dimension: does_policy_have_engagement {
    type: yesno
    sql: ${TABLE}.does_policy_have_engagement ;;
    description: ""
  }

  dimension: minutes_to_resolve_request {
    type: number
    sql: ${TABLE}.minutes_to_resolve_request ;;
    description: ""
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The ID of the organization to which the approval policy belongs"
  }

  dimension: approval_policy_description {
    type: string
    sql: ${TABLE}.approval_policy_description ;;
    description: "A description of the approval policy"
  }

  dimension: approval_policy_domain {
    type: string
    sql: ${TABLE}.approval_policy_domain ;;
    description: "The domain of the approval policy, defined as a user-defined type"
  }

  dimension: approval_policy_name {
    type: string
    sql: ${TABLE}.approval_policy_name ;;
    description: "The name of the approval policy"
  }

  dimension: policy_reminder {
    type: number
    sql: ${TABLE}.policy_reminder ;;
    description: ""
  }

  dimension: policy_created_by {
    type: number
    sql: ${TABLE}.policy_created_by ;;
    description: ""
  }

  dimension: policy_modified_by {
    type: number
    sql: ${TABLE}.policy_modified_by ;;
    description: ""
  }

  dimension: is_policy_deletable {
    type: yesno
    sql: ${TABLE}.is_policy_deletable ;;
    description: ""
  }

  dimension: is_policy_editable {
    type: yesno
    sql: ${TABLE}.is_policy_editable ;;
    description: ""
  }

  dimension: policy_has_reminder {
    type: yesno
    sql: ${TABLE}.policy_has_reminder ;;
    description: ""
  }

  dimension: policy_has_notification {
    type: yesno
    sql: ${TABLE}.policy_has_notification ;;
    description: ""
  }

  dimension_group: policy_created_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.policy_created_at ;;
    description: ""
  }

  dimension_group: policy_modified_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.policy_modified_at ;;
    description: ""
  }

  dimension: notification_types {
    type: string
    sql: ${TABLE}.notification_types ;;
    description: "The types of notifications associated with the approval policy"
  }

  dimension: is_approval_policy_modified {
    type: yesno
    sql: ${TABLE}.is_approval_policy_modified ;;
    description: "Indicates if the approval policy has been modified"
  }

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

  measure: count_approval_requests{
    type: count_distinct
    sql: ${approval_request_id} ;;
  }

  measure: count_approval_policies{
    type: count_distinct
    sql: ${approval_policy_id} ;;
  }

  measure: count_approval_hris_requesters{
    type: count_distinct
    sql: ${requester_hris_profile_id} ;;
  }

  measure: count_approval_requesters{
    type: count_distinct
    sql: ${requester_profile_id} ;;
  }


#}

}
