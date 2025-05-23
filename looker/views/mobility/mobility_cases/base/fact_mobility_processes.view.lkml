view: fact_mobility_processes {
  sql_table_name:
   -- if dev -- dev_analytics.mobility.fact_mobility_processes
   -- if prod -- analytics.mobility.fact_mobility_processes
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'FLORIS_EEKEN' ;;
## Created date:05/12/25;;
## Updated date:05/12/25;;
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

  dimension: process_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.process_id ;;
    description: "Unique ID for the record"
  }

  dimension: case_id {
    type: string
    sql: ${TABLE}.case_id ;;
    description: "Unique ID for the record"
  }

  dimension: agent_id {
    type: string
    sql: ${TABLE}.agent_id ;;
    description: "ID of the agent assigned to the case"
  }

  dimension: hrx_agent_id {
    type: string
    sql: ${TABLE}.hrx_agent_id ;;
    description: "Id of the HRX Agent supporting the process"
  }

  dimension: gm_agent_id {
    type: string
    sql: ${TABLE}.gm_agent_id ;;
    description: "Id of the GM Agent supporting the process"
  }

  dimension: csm_agent_id {
    type: string
    sql: ${TABLE}.csm_agent_id ;;
    description: "Id of the CSM Agent supporting the process"
  }

  dimension: agent {
    type: string
    sql: ${TABLE}.agent ;;
    description: "Agent assigned to the case"
  }

  dimension: hrx_agent {
    type: string
    sql: ${TABLE}.hrx_agent ;;
    description: "HRX Agent supporting the process"
  }

  dimension: gm_agent {
    type: string
    sql: ${TABLE}.gm_agent ;;
    description: "GM Agent supporting the process"
  }

  dimension: gm_agent_manager_name {
    type: string
    sql: ${TABLE}.gm_agent_manager_name ;;
    description: "Name of the Manager of the GM agent supporting the process"
  }

  dimension: agent_manager_name {
    type: string
    sql: ${TABLE}.agent_manager_name ;;
    description: "Name of the Manager of the agent supporting the process"
  }

  dimension: csm_agent {
    type: string
    sql: ${TABLE}.csm_agent ;;
    description: "CSM Agent supporting the process"
  }

  dimension: document_type_id {
    type: string
    sql: ${TABLE}.document_type_id ;;
    description: "ID of the document type associated with the process"
  }

  dimension: legal_entity_id {
    type: string
    sql: ${TABLE}.legal_entity_id ;;
    description: "ID of the legal entity associated with the process"
  }

  dimension_group: last_status_change_at {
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
    sql: ${TABLE}.last_status_change_at ;;
    description: "Timestamp for the record last updated status"
  }

  dimension: last_status_changed_by_id {
    type: string
    sql: ${TABLE}.last_status_changed_by_id ;;
    description: "id of the agent in charge of changing the last status of the process"
  }

  dimension: process_status_name {
    type: string
    sql: ${TABLE}.process_status_name ;;
    description: "Name of the process status"
  }

  dimension: process_status_kind {
    type: string
    sql: ${TABLE}.process_status_kind ;;
    description: "Process Status kind"
  }

  dimension: description {
    type: string
    sql: ${TABLE}.description ;;
    description: "Process Purpose/reason"
  }

  dimension: process_status_order {
    type: number
    sql: ${TABLE}.process_status_order ;;
    description: "Order of the process status"
  }

  dimension: is_closed {
    type: yesno
    sql: ${TABLE}.is_closed ;;
    description: "Boolean for the process being closed"
  }

  dimension: is_approved {
    type: yesno
    sql: ${TABLE}.is_approved ;;
    description: "Boolean indicating whether the process has been approved"
  }

  dimension: is_rejected {
    type: yesno
    sql: ${TABLE}.is_rejected ;;
    description: "Was the process rejected"
  }

  dimension: process_type_name {
    type: string
    sql: ${TABLE}.process_type_name ;;
    description: "Name of the process type"
  }

  dimension: rejection_reason {
    type: string
    sql: ${TABLE}.rejection_reason ;;
    description: "Reason for process rejection"
  }

  dimension: rejection_additional_details {
    type: string
    sql: ${TABLE}.rejection_additional_details ;;
    description: "Additional explanation as to why the process was rejected"
  }

  dimension: has_rfe {
    type: yesno
    sql: ${TABLE}.has_rfe ;;
    description: "Boolean for the case going through the RFE process"
  }

  dimension: is_completed_before_eta {
    type: yesno
    sql: ${TABLE}.is_completed_before_eta ;;
    description: "Boolean indicating whether the process was completed before the expected completion date"
  }

  dimension: purpose {
    type: string
    sql: ${TABLE}.purpose ;;
    description: "Purpose of the process"
  }

  dimension: minutes_in_in_review {
    type: number
    sql: ${TABLE}.minutes_in_in_review ;;
    description: "minutes the process spent in in review stage"
  }

  dimension: minutes_in_awaiting_documents {
    type: number
    sql: ${TABLE}.minutes_in_awaiting_documents ;;
    description: "minutes the process spent in awaiting documents stage"
  }

  dimension: minutes_in_awaiting_information {
    type: number
    sql: ${TABLE}.minutes_in_awaiting_information ;;
    description: "minutes the process spent in awaiting information stage"
  }

  dimension: minutes_in_new {
    type: number
    sql: ${TABLE}.minutes_in_new ;;
    description: "minutes the process spent in new stage"
  }

  dimension: minutes_in_eligible {
    type: number
    sql: ${TABLE}.minutes_in_eligible ;;
    description: "minutes the process spent in eligible stage"
  }

  dimension: minutes_in_application_preparation {
    type: number
    sql: ${TABLE}.minutes_in_application_preparation ;;
    description: "minutes the process spent in application preparation stage"
  }

  dimension: minutes_in_information_intake {
    type: number
    sql: ${TABLE}.minutes_in_information_intake ;;
    description: "Minutes the process spent in the information intake stage"
  }

  dimension: minutes_in_document_review {
    type: number
    sql: ${TABLE}.minutes_in_document_review ;;
    description: "minutes the process spent in document review stage"
  }

  dimension: minutes_in_with_authorities {
    type: number
    sql: ${TABLE}.minutes_in_with_authorities ;;
    description: "minutes the process spent in with authorities stage"
  }

  dimension: minutes_in_application_shipped {
    type: number
    sql: ${TABLE}.minutes_in_application_shipped ;;
    description: "Minutes the process spent in the application shipped stage"
  }

  dimension: minutes_in_intake_review {
    type: number
    sql: ${TABLE}.minutes_in_intake_review ;;
    description: "Minutes the process spent in the intake review stage"
  }

  dimension: minutes_in_local_procedures {
    type: number
    sql: ${TABLE}.minutes_in_local_procedures ;;
    description: "minutes the process spent in local procedures stage"
  }

  dimension: minutes_in_processing_request {
    type: number
    sql: ${TABLE}.Minutes the process spent in the processing request stage"
  }

  dimension: minutes_in_application_client_review {
    type: number
    sql: ${TABLE}.minutes_in_application_client_review ;;
    description: "Minutes the process spent in the application client review stage"
  }

  dimension: minutes_in_application_attorney_review {
    type: number
    sql: ${TABLE}.minutes_in_application_attorney_review ;;
    description: "Minutes the process spent in the application attorney review stage"
  }

  dimension: minutes_in_application_shipping {
    type: number
    sql: ${TABLE}.minutes_in_application_shipping ;;
    description: "Minutes the process spent in the application shipping stage"
  }

  dimension: minutes_in_final_attorney_review {
    type: number
    sql: ${TABLE}.minutes_in_final_attorney_review ;;
    description: "Minutes the process spent in the final attorney review stage"
  }

  dimension: minutes_in_case_strategy_client_review {
    type: number
    sql: ${TABLE}.minutes_in_case_strategy_client_review ;;
    description: "Minutes the process spent in the case strategy client review stage"
  }

  dimension: minutes_in_case_strategy_attorney_review {
    type: number
    sql: ${TABLE}.minutes_in_case_strategy_attorney_review ;;
    description: "Minutes the process spent in the case strategy attorney review stage"
  }

  dimension: minutes_in_case_strategy_drafting {
    type: number
    sql: ${TABLE}.minutes_in_case_strategy_drafting ;;
    description: "Minutes the process spent in the case strategy drafting stage"
  }

  dimension: minutes_in_case_assignment {
    type: number
    sql: ${TABLE}.minutes_in_case_assignment ;;
    description: "Minutes the process spent in the case assignment stage"
  }

  dimension: minutes_in_application_review {
    type: number
    sql: ${TABLE}.minutes_in_application_review ;;
    description: "Minutes the process spent in the application review stage"
  }

  dimension: expected_completion_date {
    type: date
    sql: ${TABLE}.expected_completion_date ;;
    description: "Expected date for the completion of the process"
  }


  dimension: rfe_deadline_date {
    type: date
    sql: ${TABLE}.rfe_deadline_date ;;
    description: "Date for the record RFE deadline"
  }

  dimension_group: first_case_strategy_at {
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
    sql: ${TABLE}.first_case_strategy_at ;;
    description: "Timestamp for the first time the process entered a case strategy status"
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
    description: "The timestamp when the process was marked as deleted"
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
    description: "The timestamp when the last external note was created for the process"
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

  dimension: minutes_in_progress {
    type: number
    sql: ${TABLE}.minutes_in_progress ;;
    description: "minutes that passed between the process open date and the current date or the closed date whichever is sooner"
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
