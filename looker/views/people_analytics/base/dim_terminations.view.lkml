view: dim_terminations {
  sql_table_name: 
   -- if dev -- people_dev_analytics.dbt_employees.dim_terminations
   -- if prod -- people_analytics.dbt_employees.dim_terminations
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'MARLON_MORO' ;;
## Created date:08/20/24;;
## Updated date:08/20/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: termination_id {
    type: number
    sql: ${TABLE}.termination_id ;;
    description: "Termination id"
  }

  dimension: contract_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.contract_id ;;
    description: "Contract ID of contract being terminated. 
For EOR terminations, corresponds to contract where contract_type = 'eor'"
  }

  dimension: termination_reason_id {
    type: number
    sql: ${TABLE}.termination_reason_id ;;
    description: "Id of the termination reason. Doesn't exist for eor contracts."
  }

  dimension: termination_impact_id {
    type: number
    sql: ${TABLE}.termination_impact_id ;;
    description: ""
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Numerical ID of the organization"
  }

  dimension: ic_termination_initiated_by_profile_id {
    type: number
    sql: ${TABLE}.ic_termination_initiated_by_profile_id ;;
    description: "Profile ID of the user who started the termination"
  }

  dimension: ic_termination_letter_id {
    type: number
    sql: ${TABLE}.ic_termination_letter_id ;;
    description: "id for the termination letter"
  }

  dimension: ic_termination_letter_file_id {
    type: number
    sql: ${TABLE}.ic_termination_letter_file_id ;;
    description: "File ID for the termination letter"
  }

  dimension: hris_termination_responsibility_assignee {
    type: number
    sql: ${TABLE}.hris_termination_responsibility_assignee ;;
    description: "The report will be assigned to this person"
  }

  dimension: hris_termination_executed_by {
    type: number
    sql: ${TABLE}.hris_termination_executed_by ;;
    description: "Who filled the request"
  }

  dimension: hris_termination_agent_profile_id {
    type: number
    sql: ${TABLE}.hris_termination_agent_profile_id ;;
    description: "Ref to a GP agent responsible for the termination point"
  }

  dimension: hris_termination_icp_profile_id {
    type: number
    sql: ${TABLE}.hris_termination_icp_profile_id ;;
    description: "FK to profile table for PRM"
  }

  dimension: contract_type_main {
    type: string
    sql: ${TABLE}.contract_type_main ;;
    description: "Corresponds to contract_type_main on Contracts table ('ic' or 'eor')"
  }

  dimension: termination_reason {
    type: string
    sql: ${TABLE}.termination_reason ;;
    description: "Technical name indicating termination reason"
  }

  dimension: termination_impact {
    type: string
    sql: ${TABLE}.termination_impact ;;
    description: "Impact of termination, primary values are regrettable / non-regrettable"
  }

  dimension: termination_type {
    type: string
    sql: ${TABLE}.termination_type ;;
    description: "Type of the termination"
  }

  dimension: termination_description {
    type: string
    sql: ${TABLE}.termination_description ;;
    description: "Human-readable termination description"
  }

  dimension: ic_termination_frequency {
    type: string
    sql: ${TABLE}.ic_termination_frequency ;;
    description: "frequency of termination reason (COMMON, MOST_COMMON, LESS_COMMON)"
  }

  dimension: ic_termination_initiated_by_side {
    type: string
    sql: ${TABLE}.ic_termination_initiated_by_side ;;
    description: "CONTRACTOR | CLIENT - side who initiate termination"
  }

  dimension: ic_termination_cancel_signature_reason {
    type: string
    sql: ${TABLE}.ic_termination_cancel_signature_reason ;;
    description: "reason for cancelling the signature of the termination letter"
  }

  dimension: ic_termination_signature_requirement_type {
    type: string
    sql: ${TABLE}.ic_termination_signature_requirement_type ;;
    description: "what type of signature is required from this termination letter"
  }

  dimension: hris_termination_status {
    type: string
    sql: ${TABLE}.hris_termination_status ;;
    description: ""
  }

  dimension: hris_termination_additional_details {
    type: string
    sql: ${TABLE}.hris_termination_additional_details ;;
    description: "additional Textual information the admin can add regarding the termination"
  }

  dimension: hris_termination_state {
    type: string
    sql: ${TABLE}.hris_termination_state ;;
    description: "GP state of termination"
  }

  dimension: hris_termination_payroll_type {
    type: string
    sql: ${TABLE}.hris_termination_payroll_type ;;
    description: "payroll type of the termination"
  }

  dimension: hris_termination_severance_state {
    type: string
    sql: ${TABLE}.hris_termination_severance_state ;;
    description: ""
  }

  dimension: hris_termination_severance_type {
    type: string
    sql: ${TABLE}.hris_termination_severance_type ;;
    description: ""
  }

  dimension: hris_termination_severance_time_unit {
    type: string
    sql: ${TABLE}.hris_termination_severance_time_unit ;;
    description: ""
  }

  dimension: hris_termination_severance_currency {
    type: string
    sql: ${TABLE}.hris_termination_severance_currency ;;
    description: ""
  }

  dimension: hris_eligible_for_rehire_reason {
    type: string
    sql: ${TABLE}.hris_eligible_for_rehire_reason ;;
    description: ""
  }

  dimension: hris_termination_severance_amount {
    type: string
    sql: ${TABLE}.hris_termination_severance_amount ;;
    description: ""
  }

  dimension: hris_termination_confirmed_vacation_days_used {
    type: string
    sql: ${TABLE}.hris_termination_confirmed_vacation_days_used ;;
    description: "Number of vacation days used out of defined yearly policy"
  }

  dimension: hris_termination_total_processing_minutes {
    type: number
    sql: ${TABLE}.hris_termination_total_processing_minutes ;;
    description: "Total processing time in minutes for that termination"
  }

  dimension: hris_termination_minutes_to_submit_termination_request {
    type: number
    sql: ${TABLE}.hris_termination_minutes_to_submit_termination_request ;;
    description: ""
  }

  dimension: is_termination_executed {
    type: yesno
    sql: ${TABLE}.is_termination_executed ;;
    description: "Flag indicating if termination has been executed"
  }

  dimension: is_termination_addressable {
    type: yesno
    sql: ${TABLE}.is_termination_addressable ;;
    description: "True if the termination is addressable"
  }

  dimension: ic_is_termination_letter_signed {
    type: yesno
    sql: ${TABLE}.ic_is_termination_letter_signed ;;
    description: "If the termination letter has been signed by both parties or does not need a signature"
  }

  dimension: hris_termination_is_voluntary {
    type: yesno
    sql: ${TABLE}.hris_termination_is_voluntary ;;
    description: "Is the decision voluntary/involuntary"
  }

  dimension: hris_termination_confirmed_client_notification {
    type: yesno
    sql: ${TABLE}.hris_termination_confirmed_client_notification ;;
    description: "OPS confirmation that client has been notified of a change in the contract end date"
  }

  dimension: hris_termination_is_termination_marked_open {
    type: yesno
    sql: ${TABLE}.hris_termination_is_termination_marked_open ;;
    description: "Boolean"
  }

  dimension: hris_termination_is_vacation_days_confirmed_with_client {
    type: yesno
    sql: ${TABLE}.hris_termination_is_vacation_days_confirmed_with_client ;;
    description: "Boolean"
  }

  dimension: hris_termination_is_severance_confirmed_with_icp {
    type: yesno
    sql: ${TABLE}.hris_termination_is_severance_confirmed_with_icp ;;
    description: "Boolean"
  }

  dimension: hris_termination_is_end_date_confirmed_with_client {
    type: yesno
    sql: ${TABLE}.hris_termination_is_end_date_confirmed_with_client ;;
    description: "Boolean"
  }

  dimension: hris_is_eligible_for_rehire {
    type: yesno
    sql: ${TABLE}.hris_is_eligible_for_rehire ;;
    description: ""
  }

  dimension: termination_end_date {
    type: date
    sql: ${TABLE}.termination_end_date ;;
    description: ""
  }

  dimension: termination_desired_end_date {
    type: date
    sql: ${TABLE}.termination_desired_end_date ;;
    description: ""
  }

  dimension: hris_termination_last_date_of_work {
    type: date
    sql: ${TABLE}.hris_termination_last_date_of_work ;;
    description: "date of the last work day"
  }

  dimension_group: termination_created_at {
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
    sql: ${TABLE}.termination_created_at ;;
    description: "When termination flow was created (requested)"
  }

  dimension_group: termination_updated_at {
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
    sql: ${TABLE}.termination_updated_at ;;
    description: "When termination flow was updated"
  }

  dimension_group: ic_termination_letter_client_signed_at {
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
    sql: ${TABLE}.ic_termination_letter_client_signed_at ;;
    description: "timestamp for the client signing the termination letter"
  }

  dimension_group: ic_termination_letter_worker_signed_at {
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
    sql: ${TABLE}.ic_termination_letter_worker_signed_at ;;
    description: ""
  }

  dimension_group: ic_termination_letter_signed_at {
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
    sql: ${TABLE}.ic_termination_letter_signed_at ;;
    description: ""
  }

  dimension_group: ic_termination_letter_created_at {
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
    sql: ${TABLE}.ic_termination_letter_created_at ;;
    description: ""
  }

  dimension_group: hris_termination_client_confirmed_at {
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
    sql: ${TABLE}.hris_termination_client_confirmed_at ;;
    description: "Datetime when client confirmed contract termination. Action = 'CLIENT_CONFIRMED'"
  }

  dimension_group: hris_termination_prm_confirmed_at {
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
    sql: ${TABLE}.hris_termination_prm_confirmed_at ;;
    description: ""
  }

  measure: count {
    type: count
  }

  measure: count_distinct_contracts {
    type: count_distinct
    sql: ${contract_id} ;;
  }

#}

}
