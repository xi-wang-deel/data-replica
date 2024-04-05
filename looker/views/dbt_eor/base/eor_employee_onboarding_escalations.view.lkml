view: eor_employee_onboarding_escalations {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_eor_experience.eor_employee_onboarding_escalations
    -- if prod -- analytics.dbt_deel_eor_experience.eor_employee_onboarding_escalations
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MACIEJ_SZTURO' ;;
## Created date:11/03/23;;
## Updated date:11/03/23;;
## Description: This table contains details on all events in which an onboarding flow was escalated from GSC to HRX.;;

#}


##################
#---DIMENSIONS---#
##################

#{

  dimension: escalation_event_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.escalation_event_id ;;
    primary_key: yes
    description: "Unique id for each row. Originates from profile_note_id in profile_notes table."
  }

  dimension: onboarding_flow_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.onboarding_flow_id ;;
    description: "ID indicating the onboarding flow in which the escalation happened. Can be joined to onboarding_flows tables."
  }

  dimension: onboarding_status_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.onboarding_status_id ;;
    description: "ID indicating the exact onboarding status in which the escalation happened"
  }

  dimension: profile_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.profile_id ;;
    description: "ID for the employee profile."
  }

  dimension: escalation_reporter_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.escalation_reporter_id ;;
    description: "Person who left the escalation note - can be joined to dim_user table and is compatible with other contract types."
  }

  dimension: leading_event_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.leading_event_id ;;
    description: "ID indicating the event wherein the onboarding flow entered the onboarding_status_id.
Can be joined to fact_eor_employee_onboarding_logs.unique_key."
  }

  dimension: resolution_event_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.resolution_event_id ;;
    description: "ID indicating the event wherein the onboarding flow exited the status in which the escalation happened.
Can be joined to fact_eor_employee_onboarding_logs.unique_key."
  }

  dimension: resolution_next_status_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.resolution_next_status_id ;;
    description: "ID indicating the status that the onboarding flow entered after the escalation was resolved."
  }

  dimension: return_event_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.return_event_id ;;
    description: "ID indicating the event in which the escalation was returned from HRX to GSC. Originates from profile_note_id in profile_notes table."
  }

  dimension: return_reporter_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.return_reporter_id ;;
    description: "Person who left the de-escalation note - can be joined to dim_user table and is compatible with other contract types."
  }

  dimension: onboarding_status_name {
    type: string
    sql: ${TABLE}.onboarding_status_name ;;
    description: "Name of the onboarding status in which the escalation happened."
  }

  dimension: user_email {
    type: string
    sql: ${TABLE}.user_email ;;
    description: "Employee email address"
  }

  dimension: employment_country {
    type: string
    sql: ${TABLE}.employment_country ;;
    description: "Employment country"
  }

  dimension: escalation_status {
    type: string
    sql: ${TABLE}.escalation_status ;;
    description: "Status of the escalation.

VALUES:

- returned & resolved: De-escalated back from HRX to GSC, and the onboarding flow proceeded past the status it was escalated in.
- returned: De-escalated back from HRX to GSC. The onboarding flow never proceeded past the status it was escalated in.
- resolved: The onboarding flow never proceeded past the status it was escalated in.
- escalated: Still pending; No return nor resolution yet."
  }

  dimension: escalation_reporter_email {
    type: string
    sql: ${TABLE}.escalation_reporter_email ;;
    description: "Email address of the person who left the escalation note."
  }

  dimension: escalation_reason {
    type: string
    sql: ${TABLE}.escalation_reason ;;
    description: "Text of the note explaining the reason for escalation"
  }

  dimension: leading_event_name {
    type: string
    sql: ${TABLE}.leading_event_name ;;
    description: "Human-readable description of the event wherein the onboarding flow entered the status in which it was escalated."
  }

  dimension: resolution_event_name {
    type: string
    sql: ${TABLE}.resolution_event_name ;;
    description: "Human-readable description of the event wherein the onboarding flow exited the status in which it was escalated."
  }

  dimension: return_reporter_email {
    type: string
    sql: ${TABLE}.return_reporter_email ;;
    description: "Email address of the person who left the de-escalation note."
  }

  dimension: return_reason {
    type: string
    sql: ${TABLE}.return_reason ;;
    description: "Email address of the person who left the de-escalation note."
  }

  dimension_group: escalation {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      raw
    ]
    sql: ${TABLE}.escalation_timestamp ;;
    description: "Timestamp when the escalation was raised. Refers to creation date, not modification date."
  }

  dimension_group: leading_event {
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.leading_event_timestamp ;;
    description: "Timestamp of the event wherein the onboarding flow entered the status in which it was escalated."
  }

  dimension_group: resolution {
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.resolution_timestamp ;;
    description: "Timestamp of the event wherein the onboarding flow exited the status in which it was escalated."
  }

  dimension_group: return {
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.return_timestamp ;;
    description: "Timestamp of the event wherein the escalation was returned from HRX to GSC."
  }

#}

}
