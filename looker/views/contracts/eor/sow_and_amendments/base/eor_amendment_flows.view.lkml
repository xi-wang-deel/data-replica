view: eor_amendment_flows {
  sql_table_name:
    -- if dev -- dev_analytics.eor.eor_amendment_flows
    -- if prod -- analytics.eor.eor_amendment_flows
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MACIEJ_SZTURO' ;;
## Created date:12/21/23;;
## Updated date:12/21/23;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: amendment_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.amendment_id ;;
    description: "Primary key Id of the amendment"
  }

  dimension: contract_change_request_id  {
    type: string
    sql: ${TABLE}.contract_change_request_id ;;
    description: "Id of the contract change request - one contract change request can have multiple amendment_id depending on the type of the amendment"
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}.eor_contract_id ;;
    description: "Reference to the EOR Contract Id"
  }

  dimension: eor_sow_id {
    type: number
    sql: ${TABLE}.eor_sow_id ;;
    description: "Reference to EOR SOW ID. The EOR SOW model is still the source of truth for active amendments (up to date contract data)"
  }

  dimension: seniority_id {
    type: number
    sql: ${TABLE}.seniority_id ;;
    description: "Reference to Seniority ID - employee job seniority"
  }

  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}.payroll_event_id ;;
    description: "Payroll event ID referencing employment payroll events where this amendment was picked up by payroll generator"
  }

  dimension: requested_by_client_id {
    type: number
    sql: ${TABLE}.requested_by_client_id ;;
    description: ""
  }

  dimension: active_eor_sow_id {
    type: number
    sql: ${TABLE}.active_eor_sow_id ;;
    description: "Key to EOR SOW model - row which was active at the moment when amendment is created"
  }

  dimension: x_state_template_id {
    type: string
    sql: ${TABLE}.x_state_template_id ;;
    description: "Reference to the template used for creating the machine instance"
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}.job_title ;;
    description: "Job title"
  }

  dimension: scope {
    type: string
    sql: ${TABLE}.scope ;;
    description: "Job scope"
  }

  dimension: employee_nationality {
    type: string
    sql: ${TABLE}.employee_nationality ;;
    description: "Employee nationality"
  }

  dimension: time_off_type {
    type: string
    sql: ${TABLE}.time_off_type ;;
    description: "Type of time off allowed"
  }

  dimension: probation_period_type_for_definite {
    type: string
    sql: ${TABLE}.probation_period_type_for_definite ;;
    description: "Type of probation period for definite contracts"
  }

  dimension: employment_type {
    type: string
    sql: ${TABLE}.employment_type ;;
    description: "Employment type (part vs full time)"
  }

  dimension: amendment_type {
    type: string
    sql: ${TABLE}.amendment_type ;;
    description: "Amendment type.

Values:
-LEGAL - Default
-OPS - Amendments that need to be manually prepared but do not need legal input
-INSTANT - Amendments that can be processed without employee signature
-CUSTOM - Amendments with custom document changes
-DISABLED - Amendments that are forbidden by amendment settings"
  }

  dimension: document_type {
    type: string
    sql: ${TABLE}.document_type ;;
    description: "Type of document"
  }

  dimension: void_deadline_type {
    type: string
    sql: ${TABLE}.void_deadline_type ;;
    description: "Depending on when the amendment will become void - for frontend messaging purposes"
  }

  dimension: holidays {
    type: number
    sql: ${TABLE}.holidays ;;
    description: "Number of holidays that employee can use"
  }

  dimension: probation_period {
    type: number
    sql: ${TABLE}.probation_period ;;
    description: "Number of probation period days - null means that probation period disabled"
  }

  dimension: salary {
    type: number
    sql: ${TABLE}.salary ;;
    description: "Employee salary"
  }

  dimension: work_hours_per_week {
    type: number
    sql: ${TABLE}.work_hours_per_week ;;
    description: "Amount of weekly work hours"
  }

  dimension: sick_leave_days {
    type: number
    sql: ${TABLE}.sick_leave_days ;;
    description: "Amount of sick leaves allowed"
  }

  dimension: is_hrx_action_needed {
    type: yesno
    sql: ${TABLE}.is_hrx_action_needed ;;
    description: "Declares if ticket went through the legal flow and HRX action is needed for it to proceed"
  }

  dimension: note_to_employee {
    type: string
    description: "Note that is visible to both worker and client about the amendment"
    sql: ${TABLE}.note_to_employee ;;
  }

  dimension_group: effective_date {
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
    sql: ${TABLE}.effective_date ;;
    description: "Amendment effective date - date when amendment will be effective at"
  }

  dimension_group: start_date {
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
    sql: ${TABLE}.start_date ;;
    description: "Employee start date"
  }

  dimension_group: end_date {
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
    sql: ${TABLE}.end_date ;;
    description: "Employee end date"
  }

  dimension_group: void_deadline {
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
    sql: ${TABLE}.void_deadline ;;
    description: "Date when EOR amendment will become void if not signed"
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    description: ""
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp when records was last updated."
  }

  dimension_group: amendment_activated_timestamp {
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
    sql: ${TABLE}.amendment_activated_timestamp ;;
    description: "Time when amendment flow was activated"
  }

  dimension_group: amendment_submitted_by_client_timestamp {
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
    sql: ${TABLE}.amendment_submitted_by_client_timestamp ;;
    description: "Time when amendment was submitted by the client"
  }

  dimension_group: amendment_sow_sent_to_client_first_timestamp {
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
    sql: ${TABLE}.amendment_sow_sent_to_client_first_timestamp ;;
    description: "Time when the first version of the amendment SOW was sent to the client"
  }

  dimension_group: amendment_sow_sent_to_client_last_timestamp {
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
    sql: ${TABLE}.amendment_sow_sent_to_client_last_timestamp ;;
    description: "Time when the last version of the amendment SOW was sent to the client"
  }

  dimension_group: amendment_sow_signed_by_client_timestamp {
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
    sql: ${TABLE}.amendment_sow_signed_by_client_timestamp ;;
    description: "Time when the amendment SOW was signed by the client"
  }

  dimension_group: amendment_ea_sent_to_employee_first_timestamp {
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
    sql: ${TABLE}.amendment_ea_sent_to_employee_first_timestamp ;;
    description: "Time when the first version of the amendment EA was sent to the employee"
  }

  dimension_group: amendment_ea_sent_to_employee_last_timestamp {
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
    sql: ${TABLE}.amendment_ea_sent_to_employee_last_timestamp ;;
    description: "Time when the last version of the amendment EA was sent to the employee"
  }

  dimension_group: amendment_ea_sent_signed_by_employee_timestamp {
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
    sql: ${TABLE}.amendment_ea_sent_signed_by_employee_timestamp ;;
    description: "Time when the signed amendment EA was sent by the employee"
  }

  dimension_group: amendment_rejected_by_deel_timestamp {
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
    sql: ${TABLE}.amendment_rejected_by_deel_timestamp ;;
    description: "Time when the amendment was rejected by Deel"
  }

  dimension_group: amendment_cancelled_by_client_timestamp {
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
    sql: ${TABLE}.amendment_cancelled_by_client_timestamp ;;
    description: "Time when the amendment was cancelled by the client"
  }

  dimension_group: amendment_ea_countersigned_by_deel_timestamp {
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
    sql: ${TABLE}.amendment_ea_countersigned_by_deel_timestamp ;;
    description: "Time when the amendment was countersigned by Deel"
  }

  dimension: machine_instance {
    type: string
    sql: ${TABLE}.machine_instance ;;
    description: "XState machine instance for this amendment"
  }

  dimension: legal_context {
    type: string
    sql: ${TABLE}.legal_context ;;
    description: "Additional details needed for legal input"
  }

  dimension: rejection_context {
    type: string
    sql: ${TABLE}.rejection_context ;;
    description: "Additional details containing rejection reason, etc."
  }

  dimension: current_statuses_admin_platform_names {
    type: string
    sql: ${TABLE}.current_statuses_admin_platform_names::text ;;
    description: "Names of all current statuses as seen on the Admin Platform"
  }

  dimension: amendment_items {
    type: string
    sql: ${TABLE}.amendment_items ;;
    description: "Human-readable item amended"
  }

  dimension: custom_amendment_type {
    type: string
    sql: ${TABLE}.custom_amendment_type ;;
    description: "For amendments with type = 'CUSTOM', indicates which field is changed (or 'Other' if not one of the defaults)"
  }

  dimension: rejection_reason {
    type: string
    sql: ${TABLE}.rejection_reason ;;
    description: "Reason submitted for rejection of the amendment."
  }

  dimension: custom_amendment_context {
    type: string
    sql: ${TABLE}.custom_amendment_context ;;
    description: "For amendments with type = 'CUSTOM', indicates the technical name of field changed or provides additional context"
  }

  dimension: custom_amendment_description {
    type: string
    sql: ${TABLE}.custom_amendment_description ;;
    description: "For amendments with type = 'CUSTOM', description of the amendment"
  }

  dimension: amendment_approval_invitee_id {
    type: number
    sql: ${TABLE}.amendment_approval_invitee_id ;;
    description: "Profile ID of the colleague in the client company who was invited to review the amendment"
  }

  dimension: amendment_approval_inviter_id {
    type: number
    sql: ${TABLE}.amendment_approval_inviter_id ;;
    description: "Profile ID of client POC who invited a colleague to review the amendment"
  }

  dimension_group: amendment_approval_invited_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.amendment_approval_invited_at ;;
    description: "Timestamp when amendment_approval_inviter invited the amendment_approval_invitee to review the amendment"
  }

  dimension: is_admin {
    type: yesno
    sql: ${TABLE}.is_admin ;;
    description: "Flag indicating if amendment was created via Admin (vs. created by the Client)"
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

#}

}
