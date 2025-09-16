view: fact_mobility_cases {
  sql_table_name:
   -- if dev -- dev_analytics.mobility.fact_mobility_cases
   -- if prod -- analytics.mobility.fact_mobility_cases
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:11/27/24;;
## Updated date:11/27/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [case_id,
      contract_oid,
      created_at_date,
      closed_at_date,
      is_onboarding,
      has_new_case,
      updated_by_id]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: case_id {
    type: string
    sql: ${TABLE}.case_id ;;
    link: {
      label: "Case Link"
      url: "https://admin.deel.network/mobility/case-management/cases/{{ value }}"
    }
    primary_key: yes
    description: "Unique ID for the record"
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: "Contract id, external key to the deel contract.oid"
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: ""
  }

  dimension: applicant_id {
    type: string
    sql: ${TABLE}.applicant_id ;;
    description: "Visa applicant id"
  }

  dimension: applicant_profile_id {
    type: string
    sql: ${TABLE}.applicant_profile_id ;;
    description: "Visa applicant profile id"
  }

  dimension: applicant_hris_profile_id {
    type: string
    sql: ${TABLE}.applicant_hris_profile_id ;;
    description: "Visa applicant hris profile id"
  }

  dimension: applicant_email {
    type: string
    hidden: yes
    sql: ${TABLE}.applicant_email;;
    description: "Visa applicant email"
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "Unique ID for the organization that is requesting the case"
  }

  dimension: updated_by_id {
    type: string
    sql: ${TABLE}.updated_by_id ;;
    description: "Id of the user who last updated the case"
  }

  dimension: created_by_id {
    type: string
    sql: ${TABLE}.created_by_id ;;
    description: ""
  }

  dimension: document_type_id {
    type: string
    sql: ${TABLE}.document_type_id ;;
    description: ""
  }

  dimension: draft_contract_oid {
    type: string
    sql: ${TABLE}.draft_contract_oid ;;
    description: ""
  }

  dimension: old_process_id {
    type: string
    sql: ${TABLE}.old_process_id ;;
    description: ""
  }

  dimension: current_process_id {
    type: string
    sql: ${TABLE}.current_process_id ;;
    description: ""
  }

  dimension: current_process_assignee_id {
    type: string
    sql: ${TABLE}.current_process_assignee_id ;;
    description: "Unique ID for the gm agent handling the current process"
  }

  dimension: group_id {
    type: string
    sql: ${TABLE}.group_id ;;
    description: "Id for the group of linked cases"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Current status of the case"
  }

  dimension: travel_purpose {
    type: string
    sql: ${TABLE}.travel_purpose ;;
    description: "The purpose of the travel associated with the case, such as business, leisure, or relocation."
  }

  dimension: travel_purpose_details {
    type: string
    sql: ${TABLE}.travel_purpose_details ;;
    description: "Additional details about the travel purpose, providing more context or specific information."
  }

  dimension: case_type_name {
    type: string
    sql: ${TABLE}.case_type_name ;;
    description: "Name of the case type"
  }

  dimension: current_process_assignee {
    type: string
    sql: ${TABLE}.current_process_assignee ;;
    description: "Name of gm agent handling the current process"
  }

  dimension: current_process_type_name {
    type: string
    sql: ${TABLE}.current_process_type_name;;
    description: "Name of the type of the current process"
  }

  dimension_group: current_process_last_status_change_at {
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
    sql: ${TABLE}.current_process_last_status_change_at ;;
    description: "Timestamp for current process last status change"
  }

  dimension: is_onboarding {
    type: yesno
    sql: ${TABLE}.is_onboarding ;;
    description: "If the case was created during onboarding"
  }

  dimension: is_eta_breached {
    type: yesno
    sql: ${TABLE}.is_eta_breached ;;
    description: "If the case has breached the expected completion date, whether it is closed or not"
  }

  dimension: is_vendor {
    type: yesno
    sql: ${TABLE}.is_vendor ;;
    description: "If the case is processed by an external vendor or internally"
  }

  dimension: is_vendor_portal_case {
    type: yesno
    sql: ${TABLE}.is_vendor_portal_case ;;
    description: "boolean for the case being managed by a registered vendor in the vendor portal"
  }

  dimension: is_fast_track {
    type: yesno
    sql: ${TABLE}.is_fast_track ;;
    description: "If the case is processed faster as part of an initiative"
  }

  dimension: vendor_name {
    type: string
    sql: ${TABLE}.vendor_name ;;
    description: "Name of the vendor processing the case"
  }

  dimension: closure_reason_type {
    type: string
    sql: ${TABLE}.closure_reason_type ;;
    description: "Reason for closing the case grouped by type"
  }

  dimension: closure_note {
    type: string
    sql: ${TABLE}.closure_note ;;
    description: "Detailed reason for closing the case"
  }

  dimension: origin {
    type: string
    sql: ${TABLE}.origin ;;
    description: ""
  }

  dimension: case_migration_status {
    type: string
    sql: ${TABLE}.case_migration_status ;;
    description: ""
  }

  dimension: is_for_client {
    type: yesno
    sql: ${TABLE}.is_for_client ;;
    description: ""
  }

  dimension: has_linked_cases {
    type: yesno
    sql: ${TABLE}.has_linked_cases ;;
    description: "Boolean for the case linked to other cases"
  }

  dimension: has_external_note {
    type: yesno
    sql: ${TABLE}.has_external_note ;;
    description: "Boolean for the case having an update note for the client"
  }

  dimension: is_converted {
    type: yesno
    sql: ${TABLE}.is_converted ;;
    description: "Boolean for the case having a paid invoice"
  }

  dimension: is_quote_approved {
    type: yesno
    sql: ${TABLE}.is_quote_approved ;;
    description: "Boolean for the case having an approved invoice"
  }

  dimension: is_completed_before_eta {
    type: yesno
    sql: ${TABLE}.is_completed_before_eta ;;
    description: "Was the case closed before the expected completion time"
  }

  dimension: has_worker_signup {
    type: yesno
    sql: ${TABLE}.has_worker_signup ;;
    description: "Has the worker the case was created for signed into Deel"
  }

  dimension: is_worker_signup_expected {
    type: yesno
    sql: ${TABLE}.is_worker_signup_expected ;;
    description: "Is the worker for the case expected to have signed up to Deel"
  }

  dimension: shown_to_applicant_after_closure {
    type: yesno
    sql: ${TABLE}.shown_to_applicant_after_closure ;;
    description: ""
  }

  dimension: applicant_type {
    type: string
    sql: ${TABLE}.applicant_type ;;
    description: ""
  }

  dimension: salesforce_url {
    type: string
    sql: ${TABLE}.salesforce_url ;;
    description: ""
  }

  dimension: has_new_case {
    type: yesno
    sql: ${TABLE}.has_new_case ;;
    description: "Was the case replaced by a new one at closure"
  }

  dimension: new_case_id {
    type: string
    sql: ${TABLE}.new_case_id ;;
    description: "Id of the new case created in replacement of current case"
  }

  dimension: new_case_type_name {
    type: string
    sql: ${TABLE}.new_case_type_name ;;
    description: "what type of case was created in replacement of this one"
  }

  dimension: has_previous_completed_case {
    type: yesno
    sql: ${TABLE}.has_previous_case ;;
    description: "Did the applicant have a completed case before the current one"
  }

  dimension: previous_completed_case_id {
    type: string
    sql: ${TABLE}.previous_completed_case_id ;;
    description: "Id of the previously case completed by the applicant"
  }

  dimension: previous_completed_case_type_name {
    type: string
    sql: ${TABLE}.previous_completed_case_type_name ;;
    description: "what type of case was completed by the applicant before the current one"
  }

  dimension: is_previous_completed_case_application {
    type: yesno
    sql: ${TABLE}.is_previous_completed_case_application ;;
    description: "Was the last completed case by the applicant a visa processing case"
  }

  dimension_group: previous_case_completed_at {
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
    sql: ${TABLE}.previous_case_completed_at ;;
    description: "Timestamp for previous case completed by the applicant completion date"
  }

  dimension: is_application_case {
    type: yesno
    sql: ${TABLE}.is_application_case ;;
    description: "Is the case created to process a visa"
  }

  dimension: is_completed {
    type: yesno
    sql: ${TABLE}.is_completed ;;
    description: "Is the case processed favourably"
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
    description: "Alpha 2 code for the country for which the case is requested"
    map_layer_name: countries
  }

  dimension: deel_region {
    type: string
    sql: ${TABLE}.deel_region ;;
    description: ""
  }

  dimension: sub_region {
    type: string
    sql: ${TABLE}.sub_region ;;
    description: "Sub-region the country is in, as defined by the RevOps team"
  }

  dimension_group: expected_completion {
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
    sql: ${TABLE}.expected_completion_date ;;
    description: "Date the case is expected to be completed at"
  }

  dimension_group: last_client_updated_at {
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
    sql: ${TABLE}.last_client_updated_at ;;
    description: "The last time the client received an update from the team"
  }

  dimension_group: last_external_note_created_at {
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
    sql: ${TABLE}.last_external_note_created_at ;;
    description: "The last time the client received an update from the team by means of an external note"
  }

  dimension: used_petition_ai {
    type: yesno
    sql: ${TABLE}.used_petition_ai ;;
    description: "Boolean flag to indicate whether the case is connected to any Petition AI records."
  }

  dimension: last_external_note {
    type: string
    sql: ${TABLE}.last_external_note ;;
    description: "Last note sent to the client for the case"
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
    description: "Timestamp for record creation"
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
    description: "Timestamp for record last updated time"
  }

  dimension_group: closed_at {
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
    sql: ${TABLE}.closed_at ;;
    description: "timestamp for record closure"
  }

  dimension_group: hidden_at {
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
    sql: ${TABLE}.hidden_at ;;
    description: ""
  }

  dimension_group: deleted_at {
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
    sql: ${TABLE}.deleted_at ;;
    description: ""
  }

  dimension_group: completed_at {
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
    sql: ${TABLE}.completed_at ;;
    description: "Timestamp for record favourable processing"
  }

  dimension_group: converted_at {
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
    sql: ${TABLE}.converted_at ;;
    description: "Timestamp for record conversion, first invoice paid at"
  }

  dimension_group: quote_approved_at {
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
    sql: ${TABLE}.quote_approved_at ;;
    description: "Timestamp for record first invoice approved at"
  }

  dimension: days_to_close {
    type: number
    sql: ${TABLE}.days_to_close ;;
    description: "how many days it took for our agents to close the case"
  }

  dimension: days_since_last_client_update {
    type: number
    sql: ${TABLE}.days_since_last_client_update ;;
    description: "how many days have passed since the client was last informed of a case change"
  }

  dimension: days_difference_to_expected_completion_date {
    type: number
    sql: ${TABLE}.days_difference_to_expected_completion_date ;;
    description: "Amount of days between processed date and expected completion date"
  }

  dimension: has_ae_agent {
    type: yesno
    sql: ${TABLE}.has_ae_agent ;;
    description: "Case has an AE agent attached"
    group_label: "Agent Attachment Data"
  }

  dimension: has_attorney_agent {
    type: yesno
    sql: ${TABLE}.has_attorney_agent ;;
    description: "Case has an Attorney agent attached"
    group_label: "Agent Attachment Data"
  }

  dimension: has_gsc_agent {
    type: yesno
    sql: ${TABLE}.has_gsc_agent ;;
    description: "Case has an GSC agent attached"
    group_label: "Agent Attachment Data"
  }

  dimension: has_print_and_ship_agent {
    type: yesno
    sql: ${TABLE}.has_print_and_ship_agent ;;
    description: "Case has a Print & Ship agent attached"
    group_label: "Agent Attachment Data"
  }

  dimension: has_csm_agent {
    type: yesno
    sql: ${TABLE}.has_csm_agent ;;
    description: "Case has an CSM agent attached"
    group_label: "Agent Attachment Data"
  }

  dimension: has_paralegal_agent {
    type: yesno
    sql: ${TABLE}.has_paralegal_agent ;;
    description: "Case has an Paralega agent attached"
    group_label: "Agent Attachment Data"
  }


  dimension: current_process_status {
    type: string
    sql: ${TABLE}.current_process_status ;;
    description: "Status of the current case process"
  }

  dimension: current_process_description {
    type: string
    sql: ${TABLE}.current_process_description ;;
    description: "Reason/purpose of the current process"
  }

  dimension: shipping_agent_name {
    type: string
    sql: ${TABLE}.shipping_agent_name ;;
    description: "The name of the agent that shipped the case in last place"
  }

  dimension: first_shipping_agent_name {
    type: string
    sql: ${TABLE}.first_shipping_agent_name ;;
    description: "The name of the agent that shipped the case in first place"
  }

  dimension: case_purposes {
    type: string
    sql: ${TABLE}.case_purposes ;;
    description: "The different purposes of the case processes"
  }

  dimension_group: shipped_at {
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
    sql: ${TABLE}.shipped_at ;;
    description: "The timestamp at which the case was moved to APPLICATION SHIPPED or APPLICATION SHIPPING status for the last time"
  }

  dimension_group: first_shipped_at {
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
    sql: ${TABLE}.first_shipped_at ;;
    description: "The timestamp at which the case was moved to APPLICATION SHIPPED or APPLICATION SHIPPING status for the first time"
  }

  dimension: applicant_name {
    type: string
    sql: ${TABLE}.applicant_name ;;
    description: "The name of the immigration applicant"
  }

  dimension: number_of_awaiting_documents_statuses {
    type: number
    sql: ${TABLE}.number_of_awaiting_documents_statuses ;;
    description: "The number of times a case was in the awaiting_documents status. Currently used for the EOR Right to work cases only"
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
