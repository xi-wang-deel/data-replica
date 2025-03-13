view: eor_employment_verification_letter_requests {
  sql_table_name:
   -- if dev -- dev_analytics.eor.eor_employment_verification_letter_requests
   -- if prod -- analytics.eor.eor_employment_verification_letter_requests
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:11/05/24;;
## Updated date:11/05/24;;
## Description:'This view contains the EOR employment verification letter requests.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: employment_verification_letter_request_id {
    type: string
    sql: ${TABLE}.employment_verification_letter_request_id ;;
    description: "Unique Identifier of verification letter request"
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}.eor_contract_id ;;
    description: "EOR Contract ID who requested"
  }

  dimension: jira_ticket_id {
    type: number
    sql: ${TABLE}.jira_ticket_id ;;
    description: "verification letter request JIRA ticket ID"
  }

  dimension: letter_type_id {
    type: string
    sql: ${TABLE}.letter_type_id ;;
    description: "reference to custom EVL document type"
  }

  dimension: zendesk_ticket_id {
    type: number
    sql: ${TABLE}.zendesk_ticket_id ;;
    description: "Reference to the ticket id on ZenDesk"
  }

  dimension: parent_evl_request_id {
    type: string
    sql: ${TABLE}.parent_evl_request_id ;;
    description: "For change requests, reference to the original employment_verification_letter_request"
  }

  dimension: employee_document_id {
    type: string
    sql: ${TABLE}.employee_document_id ;;
    description: "reference to employee document that was uploaded for this request"
  }

  dimension: jira_ticket_key {
    type: string
    sql: ${TABLE}.jira_ticket_key ;;
    description: "Reference to the jira ticket key"
  }

  dimension: description {
    type: string
    sql: ${TABLE}.description ;;
    description: "description of the request or the reason for changes of a change request"
  }

  dimension: custom_letter_type_name {
    type: string
    sql: ${TABLE}.custom_letter_type_name ;;
    description: "custom document name"
  }

  dimension: custom_letter_type_country {
    type: string
    sql: ${TABLE}.custom_letter_type_country ;;
    description: "Key to countries table. If not null, this is a country specific document"
  }

  dimension: custom_letter_type_key {
    type: string
    sql: ${TABLE}.custom_letter_type_key ;;
    description: "unique upper snacked document key"
  }

  dimension: is_custom {
    type: yesno
    sql: ${TABLE}.is_custom ;;
    description: "Boolean indicating if verification letter request is a custom request"
  }

  dimension: include_qr_code {
    type: yesno
    sql: ${TABLE}.include_qr_code ;;
    description: "If the document should include a QR code"
  }

  dimension: is_downloaded {
    type: yesno
    sql: ${TABLE}.is_downloaded ;;
    description: "Boolean indicating if the EVL was downloaded from the template or requested as a custom document."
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
    description: "Timestamp when request was created"
  }

  dimension: requested_fields {
    type: string
    sql: ${TABLE}.requested_fields ;;
    description: "The keys of the requested fields"
  }

  dimension: supporting_files {
    type: string
    sql: ${TABLE}.supporting_files ;;
    description: "ids of the files in S3File"
  }

  dimension: template_document_name {
    type: string
    sql: ${TABLE}.template_document_name ;;
    description: "Name of the template document downloaded by the employee."
  }

#}

}
